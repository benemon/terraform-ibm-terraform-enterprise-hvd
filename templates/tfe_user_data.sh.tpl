#!/usr/bin/env bash
set -Eeuo pipefail
trap 'log "ERROR" "Command failed at line $LINENO (exit $?)"' ERR

LOGFILE="/var/log/tfe-cloud-init.log"
MAINTENANCE_LOGFILE="/var/log/tfe-maintenance.log"
SYSTEMD_DIR="/etc/systemd/system"
TFE_CONFIG_DIR="/etc/tfe"
TFE_TLS_CERTS_DIR="$TFE_CONFIG_DIR/tls"
REQUIRED_PACKAGES="jq curl openssl"
IAM_TOKEN_REQUEST="/etc/tfe-iam-token-request"
SM_URL="https://${sm_instance_guid}.private.${sm_region}.secrets-manager.appdomain.cloud"
%{ if container_runtime == "docker" ~}
TFE_CONTAINER_LOGS='/var/lib/docker/containers/*/*-json.log'
%{ else ~}
TFE_CONTAINER_LOGS='/var/lib/containers/storage/overlay-containers/*/userdata/ctr.log'
%{ endif ~}

function log {
  local level="$1"
  local message="$2"
  local timestamp=$(date +"%Y-%m-%d %H:%M:%S")
  local log_entry="$timestamp [$level] - $message"

  echo "$log_entry" | tee -a "$LOGFILE"
}

function detect_os_distro {
  local OS_DISTRO_NAME=$(grep "^NAME=" /etc/os-release | cut -d"\"" -f2)
  local OS_DISTRO_DETECTED

  case "$OS_DISTRO_NAME" in
    "Ubuntu"*)
      OS_DISTRO_DETECTED="ubuntu"
      ;;
    "CentOS"*)
      OS_DISTRO_DETECTED="centos"
      ;;
    "Red Hat"*)
      local RHEL_VERSION_ID=$(grep "^VERSION_ID=" /etc/os-release | cut -d"\"" -f2 | cut -d"." -f1)
      if [[ "$RHEL_VERSION_ID" == "10" ]]; then
        OS_DISTRO_DETECTED="rhel10"
      else
        OS_DISTRO_DETECTED="rhel"
      fi
      ;;
    "Amazon Linux"*)
      OS_DISTRO_DETECTED="al2023"
      ;;
    *)
      log "ERROR" "'$OS_DISTRO_NAME' is not a supported Linux OS distro for this TFE module."
      exit_script 1
  esac

  echo "$OS_DISTRO_DETECTED"
}

function configure_sshd() {
  cat > /etc/ssh/sshd_config.d/00-key-only.conf <<EOF
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin prohibit-password
EOF
  chmod 0600 /etc/ssh/sshd_config.d/00-key-only.conf
  # Ubuntu 24.04 starts sshd on the first connection: until then the directory its check needs is absent.
  mkdir -p /run/sshd
  sshd -t
  systemctl reload-or-restart ssh 2>/dev/null || systemctl reload-or-restart sshd
}

function install_packages() {
  local OS_DISTRO="$1"

  if [[ "$OS_DISTRO" == "ubuntu" ]]; then
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -y
    apt-get install -y $REQUIRED_PACKAGES gnupg lsb-release postgresql-client
  elif [[ "$OS_DISTRO" == rhel* ]]; then
    dnf install -y $REQUIRED_PACKAGES postgresql
  else
    log "ERROR" "Unable to determine package manager"
    exit_script 2
  fi
}

function get_iam_token {
  (
    umask 077
    cat > "$IAM_TOKEN_REQUEST" <<EOF
header = "Content-Type: application/x-www-form-urlencoded"
data-urlencode = "grant_type=urn:ibm:params:oauth:grant-type:apikey"
data-urlencode = "apikey=${node_api_key}"
EOF
  )
  curl -sS --fail -X POST "https://iam.cloud.ibm.com/identity/token" --config "$IAM_TOKEN_REQUEST" | jq -r .access_token
}

# install_logs_agent installs the IBM Cloud Logs agent and sends this script's log and the TFE container's log.
# Files only: the agent's journal input is not supported by IBM and stops the agent on RHEL 10. It runs before
# anything that reads a secret, so that a failed start is visible outside the node.
function install_logs_agent() {
  local OS_DISTRO="$1"
  local bucket="https://logs-router-agent-install-packages.s3.us.cloud-object-storage.appdomain.cloud"
  local package work_dir

  if [[ "$OS_DISTRO" == "ubuntu" ]]; then
    package="logs-router-agent-ubuntu$(. /etc/os-release && echo "$VERSION_ID" | cut -d. -f1)-${cloud_logs_agent_version}.deb"
  else
    # IBM publishes no package for RHEL 10; the RHEL 9 package is used.
    package="logs-router-agent-${cloud_logs_agent_version}.rpm"
  fi

  work_dir=$(mktemp -d)
  curl -sSL --fail --output-dir "$work_dir" -O "$bucket/$package" -O "$bucket/$package.sha256"
  (cd "$work_dir" && sha256sum -c "$package.sha256")
  if [[ "$OS_DISTRO" == "ubuntu" ]]; then
    apt-get install -y "$work_dir/$package"
  else
    # IBM does not sign the package, and dnf on RHEL 9 refuses an unsigned one. Its checksum was verified above.
    rpm -i "$work_dir/$package"
  fi
  rm -rf "$work_dir"

  # The agent's health endpoint listens on every address by default.
  sed -i 's/^\(  HTTP_Listen  *\).*/\1127.0.0.1/' /etc/fluent-bit/fluent-bit.conf

  cat > /etc/fluent-bit/inputs.conf <<EOF
[INPUT]
  Name              tail
  Tag               host.*
  Path              $LOGFILE,$MAINTENANCE_LOGFILE,$TFE_CONTAINER_LOGS
  Path_Key          file
  DB                /var/lib/fluent-bit/fluent-bit.DB
  Buffer_Chunk_Size 32KB
  Buffer_Max_Size   256KB
  Skip_Long_Lines   On
  Refresh_Interval  10
  Read_from_Head    On
  storage.type      filesystem
  storage.pause_on_chunks_overlimit on
EOF

  cat > /etc/fluent-bit/outputs.conf <<EOF
[OUTPUT]
  Name                logger-icl-output-plugin
  Id                  icl-output-plugin
  Match               *
  Retry_Limit         False
  Target_Host         ${cloud_logs_ingress_host}
  Target_Port         3443
  Target_Path         /logs/v1/singles
  Authentication_Mode IAMAPIKey
  IAM_Environment     PrivateProduction
  Logging_Level       info
EOF

  # The agent takes its API key from the environment. It is the node's key, copied from the token request.
  (
    umask 077
    {
      echo "APPLICATION_NAME=${friendly_name_prefix}-tfe"
      echo "SUBSYSTEM_NAME=$(hostname -s)"
      sed -n 's/^data-urlencode = "apikey=\(.*\)"$/IAM_API_KEY=\1/p' "$IAM_TOKEN_REQUEST"
    } > /etc/fluent-bit/env.conf
  )

  systemctl daemon-reload
  systemctl enable fluent-bit
  systemctl restart fluent-bit
}

# The token request holds the node's API key; nothing needs it after the secrets are read.
function remove_iam_token_request {
  rm -f "$IAM_TOKEN_REQUEST"
}

function install_docker {
  local OS_DISTRO="$1"
  local OS_MAJOR_VERSION=$(grep "^VERSION_ID=" /etc/os-release | cut -d"\"" -f2 | cut -d"." -f1)

  if command -v docker > /dev/null; then
    log "INFO" "Detected 'docker' is already installed. Skipping."
  else
    log "INFO" "Installing Docker for $OS_DISTRO $OS_MAJOR_VERSION."
    if [[ "$OS_DISTRO" == "ubuntu" ]]; then
      # https://docs.docker.com/engine/install/ubuntu/
      curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
      echo \
      "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu \
      $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
      apt-get update -y
      DOCKER_VERSION="5:${docker_version}-1~ubuntu.$(lsb_release -r | awk '{print $2}')~$(lsb_release -cs)"
      apt-get install -y docker-ce="$${DOCKER_VERSION}" docker-ce-cli=$${DOCKER_VERSION} containerd.io docker-compose-plugin
    elif [[ "$OS_DISTRO" == "rhel10" ]]; then
      log "ERROR" "Docker is not officially supported on RHEL 10. Please use podman or provide a custom AMI with Docker pre-installed."
      exit_script 6
    elif [[ "$OS_DISTRO" == "rhel" || "$OS_DISTRO" == "centos" ]]; then
      # https://docs.docker.com/engine/install/rhel/ or https://docs.docker.com/engine/install/centos/
      log "Warning" "Docker is no longer supported on RHEL 8 and beyond. Installing Docker CE..."
      local DOCKER_VERSION="${docker_version}-1.el$OS_MAJOR_VERSION"
      yum install -y yum-utils
      yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
      yum install -y docker-ce-3:$DOCKER_VERSION docker-ce-cli-1:$DOCKER_VERSION containerd.io docker-compose-plugin
    elif [[ "$OS_DISTRO" == "al2023" ]]; then
      yum install -y docker containerd
      mkdir -p /usr/local/lib/docker/cli-plugins
      curl -sL https://github.com/docker/compose/releases/latest/download/docker-compose-linux-"$(uname -m)" -o /usr/local/lib/docker/cli-plugins/docker-compose
      chown root:root /usr/local/lib/docker/cli-plugins/docker-compose
      chmod +x /usr/local/lib/docker/cli-plugins/docker-compose
    fi
    systemctl enable --now docker.service
  fi
}

function install_podman {
  local OS_DISTRO="$1"
  local OS_MAJOR_VERSION="$2"

  if command -v podman > /dev/null && [[ -S /var/run/docker.sock ]]; then
    log "INFO" "Detected 'podman' is already installed and docker.sock exists. Skipping."
  else
    if [[ "$OS_DISTRO" == rhel* || "$OS_DISTRO" == "centos" ]]; then
      log "INFO" "Installing Podman for RHEL $OS_MAJOR_VERSION."
      dnf update -y
      if [[ "$OS_MAJOR_VERSION" == "9" || "$OS_MAJOR_VERSION" == "10" ]]; then
        dnf install -y container-tools
      elif [[ "$OS_MAJOR_VERSION" == "8" ]]; then
        dnf module install -y container-tools
        dnf install -y podman-docker
      else
        log "ERROR" "Podman install for RHEL $OS_MAJOR_VERSION is currently not supported."
        exit_script 3
      fi
    else
      log "ERROR" "Podman install for $OS_DISTRO $OS_MAJOR_VERSION is currently not supported."
      exit_script 3
    fi
    systemctl enable --now podman.socket
  fi
}

function retrieve_secret_from_sm {
  local SECRET_ID="$1"
  local FIELD="$2"

  curl -sS --fail -H "Accept: application/json" --config - "$SM_URL/api/v2/secrets/$SECRET_ID" <<EOF | jq -j --arg field "$FIELD" '.[$field] // empty'
header = "Authorization: Bearer $IAM_TOKEN"
EOF
}

function retrieve_license_from_sm {
  local SECRET_ID="$1"

  if [[ -z "$SECRET_ID" ]]; then
    log "ERROR" "Secret ID cannot be empty. Exiting."
    exit_script 4
  fi
  log "INFO" "Retrieving value of secret '$SECRET_ID' from Secrets Manager."
  TFE_LICENSE=$(retrieve_secret_from_sm "$SECRET_ID" "payload")
}

function retrieve_certs_from_sm {
  local SECRET_ID="$1"
  local FIELD="$2"
  local DESTINATION_PATH="$3"

  if [[ -z "$SECRET_ID" ]]; then
    log "ERROR" "Secret ID cannot be empty. Exiting."
    exit_script 5
  fi
  log "INFO" "Retrieving '$FIELD' of secret '$SECRET_ID' from Secrets Manager."
  retrieve_secret_from_sm "$SECRET_ID" "$FIELD" > "$DESTINATION_PATH"
  # The container runs TFE as a user of its own in group root; nothing else on the node is in that group.
  chmod 0640 "$DESTINATION_PATH"
}

# Databases for PostgreSQL puts extensions in a schema of its own, and TFE's start-up check refuses a database
# where they are not installed already.
function create_database_extensions {
  if ! PGPASSWORD="$TFE_DATABASE_PASSWORD" psql "host=${tfe_database_hostname} port=${tfe_database_port} dbname=${tfe_database_name} user=${tfe_database_user} sslmode=verify-full sslrootcert=$TFE_TLS_CERTS_DIR/database-ca.pem" -v ON_ERROR_STOP=1 > "$TFE_CONFIG_DIR/database-extensions.log" 2>&1 <<'SQL'
begin;
select pg_advisory_xact_lock(hashtext('tfe required extensions'));
create extension if not exists hstore;
create extension if not exists "uuid-ossp";
create extension if not exists citext;
commit;
SQL
  then
    log "ERROR" "Could not connect to the TFE database as '${tfe_database_user}' or create its extensions: $(grep -m1 -iE 'error|fatal' "$TFE_CONFIG_DIR/database-extensions.log" | cut -c1-200)"
    exit_script 7
  fi
}

function install_tls_refresh {
  cat > /usr/local/sbin/tfe-tls-refresh <<'SCRIPT'
#!/bin/bash
set -euo pipefail
umask 077
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# The node's API key, which the log agent also uses.
. /etc/fluent-bit/env.conf
token=$(curl -sS --fail -X POST "https://iam.cloud.ibm.com/identity/token" --config - <<CURL | jq -r .access_token
header = "Content-Type: application/x-www-form-urlencoded"
data-urlencode = "grant_type=urn:ibm:params:oauth:grant-type:apikey"
data-urlencode = "apikey=$IAM_API_KEY"
CURL
)
curl -sS --fail -H "Accept: application/json" --config - "https://${sm_instance_guid}.private.${sm_region}.secrets-manager.appdomain.cloud/api/v2/secrets/${sm_secret_ids.tls}" > "$work/secret.json" <<CURL
header = "Authorization: Bearer $token"
CURL
jq -j '.certificate' "$work/secret.json" > "$work/cert.pem"
jq -j '.private_key' "$work/secret.json" > "$work/key.pem"

if cmp -s "$work/cert.pem" /etc/tfe/tls/cert.pem; then
  exit 0
fi
openssl x509 -in "$work/cert.pem" -noout -checkend 86400
# A certificate that does not belong to the key would be served to no one's benefit; it is not installed.
[[ "$(openssl x509 -in "$work/cert.pem" -noout -pubkey | openssl sha256)" == "$(openssl pkey -in "$work/key.pem" -pubout | openssl sha256)" ]]
install -m 0640 "$work/key.pem" /etc/tfe/tls/key.pem
install -m 0640 "$work/cert.pem" /etc/tfe/tls/cert.pem
# TFE reads its certificate when it starts.
%{ if container_runtime == "docker" ~}
docker compose --file /etc/tfe/docker-compose.yaml restart
%{ else ~}
systemctl restart tfe.service
%{ endif ~}
echo "TFE TLS certificate replaced."
SCRIPT
  chmod 0700 /usr/local/sbin/tfe-tls-refresh

  cat > "$SYSTEMD_DIR/tfe-tls-refresh.service" <<EOF
[Unit]
Description=Fetch the TFE TLS certificate from Secrets Manager and restart TFE when it has changed

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/tfe-tls-refresh
StandardOutput=append:$MAINTENANCE_LOGFILE
StandardError=append:$MAINTENANCE_LOGFILE
EOF
  cat > "$SYSTEMD_DIR/tfe-tls-refresh.timer" <<EOF
[Unit]
Description=Daily check for a renewed TFE TLS certificate

[Timer]
OnCalendar=daily
RandomizedDelaySec=6h
Persistent=true

[Install]
WantedBy=timers.target
EOF
  systemctl daemon-reload
  systemctl enable --now tfe-tls-refresh.timer
}

function generate_tfe_docker_compose_file {
  local TFE_SETTINGS_PATH="$1"

  cat > "$TFE_SETTINGS_PATH" << EOF
---
name: tfe
services:
  tfe:
    image: ${tfe_image_repository_url}/${tfe_image_name}:${tfe_image_tag}
    restart: unless-stopped
    stop_grace_period: 30s
    environment:
      # Application settings
      TFE_HOSTNAME: ${tfe_hostname}
      TFE_LICENSE: $TFE_LICENSE
      TFE_LICENSE_PATH: ""
      TFE_OPERATIONAL_MODE: ${tfe_operational_mode}
      TFE_ENCRYPTION_PASSWORD: $TFE_ENCRYPTION_PASSWORD
      TFE_CAPACITY_CONCURRENCY: ${tfe_capacity_concurrency}
      TFE_CAPACITY_CPU: ${tfe_capacity_cpu}
      TFE_CAPACITY_MEMORY: ${tfe_capacity_memory}
      TFE_LICENSE_REPORTING_OPT_OUT: ${tfe_license_reporting_opt_out}
      TFE_USAGE_REPORTING_OPT_OUT: ${tfe_usage_reporting_opt_out}
      TFE_RUN_PIPELINE_DRIVER: ${tfe_run_pipeline_driver}
      TFE_RUN_PIPELINE_IMAGE: ${tfe_run_pipeline_image}
      TFE_BACKUP_RESTORE_TOKEN: ${tfe_backup_restore_token}
      TFE_HTTP_PORT: ${tfe_http_port}
      TFE_HTTPS_PORT: ${tfe_https_port}

      # Database settings
      TFE_DATABASE_HOST: ${tfe_database_host}
      TFE_DATABASE_NAME: ${tfe_database_name}
      TFE_DATABASE_USER: ${tfe_database_user}
      TFE_DATABASE_PASSWORD: $TFE_DATABASE_PASSWORD
      TFE_DATABASE_PARAMETERS: ${tfe_database_parameters}

      # Object storage settings
      TFE_OBJECT_STORAGE_TYPE: ${tfe_object_storage_type}
      TFE_OBJECT_STORAGE_S3_BUCKET: ${tfe_object_storage_s3_bucket}
      TFE_OBJECT_STORAGE_S3_REGION: ${tfe_object_storage_s3_region}
      TFE_OBJECT_STORAGE_S3_ENDPOINT: ${tfe_object_storage_s3_endpoint}
      TFE_OBJECT_STORAGE_S3_USE_INSTANCE_PROFILE: "false"
      TFE_OBJECT_STORAGE_S3_ACCESS_KEY_ID: $TFE_OBJECT_STORAGE_S3_ACCESS_KEY_ID
      TFE_OBJECT_STORAGE_S3_SECRET_ACCESS_KEY: $TFE_OBJECT_STORAGE_S3_SECRET_ACCESS_KEY

%{ if tfe_operational_mode == "active-active" ~}
      # Vault settings
      TFE_VAULT_CLUSTER_ADDRESS: https://$VM_PRIVATE_IP:8201

      # Redis settings.
      TFE_REDIS_HOST: ${tfe_redis_host}
      TFE_REDIS_USE_TLS: ${tfe_redis_use_tls}
      TFE_REDIS_USE_AUTH: ${tfe_redis_use_auth}
      TFE_REDIS_USER: ${tfe_redis_user}
      TFE_REDIS_PASSWORD: $TFE_REDIS_PASSWORD
%{ endif ~}

      # TLS settings
      TFE_TLS_CERT_FILE: ${tfe_tls_cert_file}
      TFE_TLS_KEY_FILE: ${tfe_tls_key_file}
      TFE_HOSTNAME_SECONDARY: ""
      TFE_OIDC_HOSTNAME_CHOICE: ""
      TFE_VCS_HOSTNAME_CHOICE: ""
      TFE_RUN_TASK_HOSTNAME_CHOICE: ""
      TFE_TLS_CA_BUNDLE_FILE: ${tfe_tls_ca_bundle_file}
      TFE_TLS_CIPHERS: ${tfe_tls_ciphers}
      TFE_TLS_ENFORCE: ${tfe_tls_enforce}
      TFE_TLS_VERSION: ${tfe_tls_version}

      # Docker driver settings
      TFE_DISK_CACHE_PATH: /var/cache/tfe-task-worker
      TFE_DISK_CACHE_VOLUME_NAME: terraform-enterprise-cache
      TFE_RUN_PIPELINE_DOCKER_NETWORK: ${tfe_run_pipeline_docker_network}
%{ if tfe_hairpin_addressing ~}
      # Prevent loopback with Layer 4 load balancer with hairpinning TFE agent traffic
      TFE_RUN_PIPELINE_DOCKER_EXTRA_HOSTS: ${tfe_hostname}:$VM_PRIVATE_IP
%{ endif ~}

      # Initial admin creation token settings
      TFE_IACT_TOKEN: ${tfe_iact_token}
      TFE_IACT_SUBNETS: ${tfe_iact_subnets}
      TFE_IACT_TRUSTED_PROXIES: ${tfe_iact_trusted_proxies}
      TFE_IACT_TIME_LIMIT: ${tfe_iact_time_limit}

      TFE_IPV6_ENABLED: ${tfe_ipv6_enabled}
      TFE_ADMIN_HTTPS_PORT: ${tfe_admin_https_port}
%{ if tfe_admin_console_disabled ~}
      # Admin Console settings
      TFE_ADMIN_CONSOLE_DISABLED: "true"
%{ endif ~}
%{ if tfe_hairpin_addressing ~}
    extra_hosts:
      - ${tfe_hostname}:$VM_PRIVATE_IP
%{ endif ~}
    cap_add:
      - IPC_LOCK
    read_only: true
    tmpfs:
      - /tmp:mode=01777
      - /var/run
      - /var/log/terraform-enterprise
    ports:
      - 80:${tfe_http_port}
      - 443:${tfe_https_port}
      - ${tfe_admin_https_port}:${tfe_admin_https_port}

%{ if tfe_operational_mode == "active-active" ~}
      - 8201:8201
%{ endif ~}

    volumes:
      - type: bind
        source: /var/run/docker.sock
        target: /var/run/docker.sock
      - type: bind
        source: $TFE_TLS_CERTS_DIR
        target: /etc/ssl/private/terraform-enterprise
      - type: volume
        source: terraform-enterprise-cache
        target: /var/cache/tfe-task-worker/terraform
volumes:
  terraform-enterprise-cache:
    name: terraform-enterprise-cache
EOF
}

function generate_tfe_podman_manifest {
  local TFE_SETTINGS_PATH="$1"

  cat > $TFE_SETTINGS_PATH << EOF
---
apiVersion: "v1"
kind: "Pod"
metadata:
  labels:
    app: "tfe"
  name: "tfe"
spec:
%{ if tfe_hairpin_addressing ~}
  hostAliases:
    - ip: $VM_PRIVATE_IP
      hostnames:
        - "${tfe_hostname}"
%{ endif ~}
  containers:
  - env:
    # Application settings
    - name: "TFE_HOSTNAME"
      value: ${tfe_hostname}
    - name: "TFE_OIDC_HOSTNAME_CHOICE"
      value: 
    - name: "TFE_VCS_HOSTNAME_CHOICE"
      value: 
    - name: "TFE_RUN_TASK_HOSTNAME_CHOICE"
      value: 
    - name: "TFE_LICENSE"
      value: $TFE_LICENSE
    - name: "TFE_LICENSE_PATH"
      value: ""
    - name: "TFE_OPERATIONAL_MODE"
      value: ${tfe_operational_mode}
    - name: "TFE_ENCRYPTION_PASSWORD"
      value: $TFE_ENCRYPTION_PASSWORD
    - name: "TFE_CAPACITY_CONCURRENCY"
      value: ${tfe_capacity_concurrency}
    - name: "TFE_CAPACITY_CPU"
      value: ${tfe_capacity_cpu}
    - name: "TFE_CAPACITY_MEMORY"
      value: ${tfe_capacity_memory}
    - name: "TFE_LICENSE_REPORTING_OPT_OUT"
      value: ${tfe_license_reporting_opt_out}
    - name: "TFE_USAGE_REPORTING_OPT_OUT"
      value: ${tfe_usage_reporting_opt_out}
    - name: "TFE_RUN_PIPELINE_DRIVER"
      value: ${tfe_run_pipeline_driver}
    - name: "TFE_RUN_PIPELINE_IMAGE"
      value: ${tfe_run_pipeline_image}
    - name: "TFE_BACKUP_RESTORE_TOKEN"
      value: ${tfe_backup_restore_token}
    - name: "TFE_HTTP_PORT"
      value: ${tfe_http_port}
    - name: "TFE_HTTPS_PORT"
      value: ${tfe_https_port}

    # Database settings
    - name: "TFE_DATABASE_HOST"
      value: ${tfe_database_host}
    - name: "TFE_DATABASE_NAME"
      value: ${tfe_database_name}
    - name: "TFE_DATABASE_PARAMETERS"
      value: ${tfe_database_parameters}
    - name: "TFE_DATABASE_PASSWORD"
      value: $TFE_DATABASE_PASSWORD
    - name: "TFE_DATABASE_USER"
      value: ${tfe_database_user}

    # Object storage settings
    - name: "TFE_OBJECT_STORAGE_TYPE"
      value: ${tfe_object_storage_type}
    - name: "TFE_OBJECT_STORAGE_S3_BUCKET"
      value: ${tfe_object_storage_s3_bucket}
    - name: "TFE_OBJECT_STORAGE_S3_REGION"
      value: ${tfe_object_storage_s3_region}
    - name: "TFE_OBJECT_STORAGE_S3_ENDPOINT"
      value: ${tfe_object_storage_s3_endpoint}
    - name: "TFE_OBJECT_STORAGE_S3_USE_INSTANCE_PROFILE"
      value: "false"
    - name: "TFE_OBJECT_STORAGE_S3_ACCESS_KEY_ID"
      value: $TFE_OBJECT_STORAGE_S3_ACCESS_KEY_ID
    - name: "TFE_OBJECT_STORAGE_S3_SECRET_ACCESS_KEY"
      value: $TFE_OBJECT_STORAGE_S3_SECRET_ACCESS_KEY

%{ if tfe_operational_mode == "active-active" ~}
    # Redis settings
    - name: "TFE_REDIS_HOST"
      value: ${tfe_redis_host}
    - name: "TFE_REDIS_PASSWORD"
      value: $TFE_REDIS_PASSWORD
    - name: "TFE_REDIS_USE_AUTH"
      value: ${tfe_redis_use_auth}
    - name: "TFE_REDIS_USER"
      value: ${tfe_redis_user}
    - name: "TFE_REDIS_USE_TLS"
      value: ${tfe_redis_use_tls}

    # Vault cluster settings
    - name: "TFE_VAULT_CLUSTER_ADDRESS"
      value: https://$VM_PRIVATE_IP:8201
%{ endif ~}

    # TLS settings
    - name: "TFE_TLS_CERT_FILE"
      value: ${tfe_tls_cert_file}
    - name: "TFE_TLS_KEY_FILE"
      value: ${tfe_tls_key_file}
    - name: "TFE_TLS_CA_BUNDLE_FILE"
      value: ${tfe_tls_ca_bundle_file}
    - name: "TFE_TLS_CIPHERS"
      value: ${tfe_tls_ciphers}
    - name: "TFE_TLS_ENFORCE"
      value: ${tfe_tls_enforce}
    - name: "TFE_TLS_VERSION"
      value: ${tfe_tls_version}

    # Docker driver settings
%{ if tfe_hairpin_addressing ~}
      # Prevent loopback with Layer 4 load balancer with hairpinning TFE agent traffic
    - name: "TFE_RUN_PIPELINE_DOCKER_EXTRA_HOSTS"
      value: ${tfe_hostname}:$VM_PRIVATE_IP
%{ endif ~}
    - name: "TFE_RUN_PIPELINE_DOCKER_NETWORK"
      value: ${tfe_run_pipeline_docker_network}
    - name: "TFE_DISK_CACHE_PATH"
      value: /var/cache/tfe-task-worker
    - name: "TFE_DISK_CACHE_VOLUME_NAME"
      value: terraform-enterprise-cache

    # Initial admin creation token settings
    - name: "TFE_IACT_TOKEN"
      value: ${tfe_iact_token}
    - name: "TFE_IACT_SUBNETS"
      value: ${tfe_iact_subnets}
    - name: "TFE_IACT_TRUSTED_PROXIES"
      value: ${tfe_iact_trusted_proxies}
    - name: "TFE_IACT_TIME_LIMIT"
      value: ${tfe_iact_time_limit}

    - name: "TFE_IPV6_ENABLED"
      value: ${tfe_ipv6_enabled}
    - name: "TFE_ADMIN_HTTPS_PORT"
      value: ${tfe_admin_https_port}
%{ if tfe_admin_console_disabled ~}
    - name: "TFE_ADMIN_CONSOLE_DISABLED"
      value: "true"
%{ endif ~}
    image: ${tfe_image_repository_url}/${tfe_image_name}:${tfe_image_tag}
    name: "terraform-enterprise"
    ports:
    - containerPort: ${tfe_http_port}
      hostPort: 80
    - containerPort: ${tfe_https_port}
      hostPort: 443
    - containerPort: ${tfe_admin_https_port}
      hostPort: ${tfe_admin_https_port}
%{ if tfe_operational_mode == "active-active" ~}
    - containerPort: 8201
      hostPort: 8201
%{ endif ~}
    securityContext:
      capabilities:
        add:
        - "CAP_IPC_LOCK"
        - "CAP_AUDIT_WRITE"
      readOnlyRootFilesystem: true
      seLinuxOptions:
        type: "spc_t"
    volumeMounts:
    - mountPath: "/etc/ssl/private/terraform-enterprise"
      name: "certs"
    - mountPath: "/var/log/terraform-enterprise"
      name: "log"
    - mountPath: "/run"
      name: "run"
    - mountPath: "/tmp"
      name: "tmp"
    - mountPath: "/run/docker.sock"
      name: "docker-sock"
    - mountPath: "/var/cache/tfe-task-worker/terraform"
      name: "terraform-enterprise-cache"
  restartPolicy: "Never"
  volumes:
  - hostPath:
      path: "$TFE_TLS_CERTS_DIR"
      type: "Directory"
    name: "certs"
  - emptyDir:
      medium: "Memory"
    name: "log"
  - emptyDir:
      medium: "Memory"
    name: "run"
  - emptyDir:
      medium: "Memory"
    name: "tmp"
  - hostPath:
      path: "/var/run/docker.sock"
      type: "File"
    name: "docker-sock"
  - name: "terraform-enterprise-cache"
    persistentVolumeClaim:
      claimName: "terraform-enterprise-cache"
EOF
}

function generate_tfe_podman_quadlet {
  cat > $TFE_CONFIG_DIR/tfe.kube << EOF
[Unit]
Description=Terraform Enterprise Kubernetes deployment.

[Install]
WantedBy=default.target

[Service]
Restart=always

[Kube]
Yaml=tfe-pod.yaml
LogDriver=k8s-file
EOF
}

function pull_tfe_app_image {
  local TFE_CONTAINER_RUNTIME="$1"

  log "INFO" "Detected TFE container image registry URL is '${tfe_image_repository_url}'."
  log "INFO" "Detected TFE container image name is '${tfe_image_name}'."

  # Authenticate to container registry
  if [[ "${tfe_image_repository_url}" == "images.releases.hashicorp.com" ]]; then
    log "INFO" "Detected default TFE container registry was specified. Using TFE license to authenticate to TFE container registry."
    echo "$TFE_LICENSE" | $TFE_CONTAINER_RUNTIME login ${tfe_image_repository_url} --username terraform --password-stdin
  else
    log "INFO" "Detected '${tfe_image_repository_url}' container registry was specified. Pulling without registry authentication."
  fi

  # Download TFE application container image
  log "INFO" "Pulling TFE application container image '${tfe_image_repository_url}/${tfe_image_name}:${tfe_image_tag}' down locally."
  $TFE_CONTAINER_RUNTIME pull ${tfe_image_repository_url}/${tfe_image_name}:${tfe_image_tag}
}

# Terraform Enterprise starts a run's container from an image already on the node. A node that cannot fetch
# the image stops here, out of the load balancer, instead of failing the runs it is given.
function pull_run_pipeline_image {
  local TFE_CONTAINER_RUNTIME="$1"

  if [[ -n "${tfe_run_pipeline_image}" ]]; then
    log "INFO" "Pulling the run image '${tfe_run_pipeline_image}'."
    $TFE_CONTAINER_RUNTIME pull ${tfe_run_pipeline_image}
  fi
}

function exit_script {
  if [[ "$1" == 0 ]]; then
    log "INFO" "tfe_user_data script finished successfully!"
  else
    log "ERROR" "tfe_user_data script finished with error code $1."
  fi

  exit "$1"
}

function main {
  log "INFO" "Beginning TFE user_data script."
  log "INFO" "Determining Linux operating system distro..."
  OS_DISTRO=$(detect_os_distro)
  log "INFO" "Detected Linux OS distro is '$OS_DISTRO'."
  OS_MAJOR_VERSION=$(grep "^VERSION_ID=" /etc/os-release | cut -d"\"" -f2 | cut -d"." -f1)
  log "INFO" "Detected OS major version is '$OS_MAJOR_VERSION'."

  # The instance's reserved address. The metadata service is off.
  VM_PRIVATE_IP="${vm_private_ip}"
  log "INFO" "Instance private IP address is '$VM_PRIVATE_IP'."

  log "INFO" "Creating TFE directories..."
  mkdir -p $TFE_CONFIG_DIR $TFE_TLS_CERTS_DIR
  chmod 0750 $TFE_TLS_CERTS_DIR

  log "INFO" "Configuring sshd for key-only authentication..."
  configure_sshd

  log "INFO" "Installing software dependencies..."
  install_packages "$OS_DISTRO"
  IAM_TOKEN=$(get_iam_token)
  log "INFO" "Installing IBM Cloud Logs agent..."
  install_logs_agent "$OS_DISTRO"
  if [[ "${container_runtime}" == "podman" ]]; then
    install_podman "$OS_DISTRO" "$OS_MAJOR_VERSION"
  else
    install_docker "$OS_DISTRO" "$OS_MAJOR_VERSION"
  fi

  log "INFO" "Retrieving TFE license file..."
  retrieve_license_from_sm "${sm_secret_ids.license}"

  log "INFO" "Retrieving TFE TLS certificate..."
  retrieve_certs_from_sm "${sm_secret_ids.tls}" "certificate" "$TFE_TLS_CERTS_DIR/cert.pem"
  log "INFO" "Retrieving TFE TLS private key..."
  retrieve_certs_from_sm "${sm_secret_ids.tls}" "private_key" "$TFE_TLS_CERTS_DIR/key.pem"
  log "INFO" "Retrieving TFE TLS CA bundle..."
  retrieve_certs_from_sm "${sm_secret_ids.tls}" "intermediate" "$TFE_TLS_CERTS_DIR/bundle.pem"
  # TFE verifies the database and Redis against this bundle too.
  echo "${tfe_database_ca_base64}" | base64 -d > "$TFE_TLS_CERTS_DIR/database-ca.pem"
  printf '\n' >> "$TFE_TLS_CERTS_DIR/bundle.pem"
  cat "$TFE_TLS_CERTS_DIR/database-ca.pem" >> "$TFE_TLS_CERTS_DIR/bundle.pem"
%{ if tfe_operational_mode == "active-active" ~}
  printf '\n' >> "$TFE_TLS_CERTS_DIR/bundle.pem"
  echo "${tfe_redis_ca_base64}" | base64 -d >> "$TFE_TLS_CERTS_DIR/bundle.pem"
%{ endif ~}
  chmod 0640 "$TFE_TLS_CERTS_DIR/database-ca.pem"

  log "INFO" "Retrieving 'TFE_ENCRYPTION_PASSWORD' secret from Secrets Manager..."
  TFE_ENCRYPTION_PASSWORD=$(retrieve_secret_from_sm "${sm_secret_ids.encryption_password}" "payload")
  log "INFO" "Retrieving 'TFE_DATABASE_PASSWORD' secret from Secrets Manager..."
  TFE_DATABASE_PASSWORD=$(retrieve_secret_from_sm "${sm_secret_ids.database_user_password}" "payload")
%{ if tfe_operational_mode == "active-active" ~}
  log "INFO" "Retrieving 'TFE_REDIS_PASSWORD' secret from Secrets Manager..."
  TFE_REDIS_PASSWORD=$(retrieve_secret_from_sm "${sm_secret_ids.redis_password}" "payload")
%{ endif ~}
  log "INFO" "Retrieving object storage HMAC credentials from Secrets Manager..."
  TFE_OBJECT_STORAGE_S3_ACCESS_KEY_ID=$(retrieve_secret_from_sm "${sm_secret_ids.hmac}" "payload" | jq -r .access_key_id)
  TFE_OBJECT_STORAGE_S3_SECRET_ACCESS_KEY=$(retrieve_secret_from_sm "${sm_secret_ids.hmac}" "payload" | jq -r .secret_access_key)
  remove_iam_token_request

  log "INFO" "Creating the PostgreSQL extensions TFE requires..."
  create_database_extensions

  log "INFO" "Preparing to download TFE application container image..."
  pull_tfe_app_image "${container_runtime}"
  pull_run_pipeline_image "${container_runtime}"

  if [[ "${container_runtime}" == "podman" ]]; then
    TFE_SETTINGS_PATH="$TFE_CONFIG_DIR/tfe-pod.yaml"
    log "INFO" "Generating '$TFE_SETTINGS_PATH' Kubernetes pod manifest for TFE on Podman."
    (umask 077 && generate_tfe_podman_manifest "$TFE_SETTINGS_PATH")
    log "INFO" "Configuring systemd service using Quadlet to manage TFE Podman containers."
    generate_tfe_podman_quadlet
    (umask 077 && cp "$TFE_SETTINGS_PATH" "/etc/containers/systemd")
    cp "$TFE_CONFIG_DIR/tfe.kube" "/etc/containers/systemd"
    log "INFO" "Starting 'tfe' service (Podman containers)."
    systemctl daemon-reload
    systemctl start tfe.service
  else
    TFE_SETTINGS_PATH="$TFE_CONFIG_DIR/docker-compose.yaml"
    log "INFO" "Generating '$TFE_SETTINGS_PATH' file for TFE on Docker."
    (umask 077 && generate_tfe_docker_compose_file "$TFE_SETTINGS_PATH")
    log "INFO" "Starting TFE application using Docker Compose."
    if command -v docker-compose > /dev/null; then
      docker-compose --file $TFE_SETTINGS_PATH up --detach
    else
      docker compose --file $TFE_SETTINGS_PATH up --detach
    fi
  fi

  log "INFO" "Installing the TLS certificate refresh timer."
  install_tls_refresh

  log "INFO" "Sleeping for a minute while TFE initializes."
  sleep 60

  log "INFO" "Polling TFE health check endpoint until the app becomes ready..."
  if [[ "${tfe_image_tag}" == v[0-9][0-9][0-9][0-9][0-9][0-9]-* ]]; then
    log "INFO" "Detected TFE image tag '${tfe_image_tag}' follows calver versioning (vYYYYMM-N). Using '/_health_check' endpoint for health checks."
    HEALTH_CHECK_PATH="/_health_check"
  elif [[ "${tfe_image_tag}" == 1.* ]]; then
    log "INFO" "Detected TFE image tag '${tfe_image_tag}' appears to follow semantic versioning but less than 2.0. Using '/_health_check' endpoint for health checks."
    HEALTH_CHECK_PATH="/_health_check"
  else
    log "INFO" "Using '/api/v1/health/readiness' endpoint for health checks. '${tfe_image_tag}' does not appear to follow calver versioning."
    HEALTH_CHECK_PATH="/api/v1/health/readiness"
  fi

  # The first start of a new deployment creates the database schema: up to twelve minutes on the account.
  local attempt
  for attempt in $(seq 1 240); do
    if curl -ksfS --connect-timeout 5 "https://$VM_PRIVATE_IP$HEALTH_CHECK_PATH" > /dev/null 2>&1; then
      exit_script 0
    fi
    sleep 5
  done
  log "ERROR" "TFE did not become ready within 20 minutes."
  exit_script 8
}

main
