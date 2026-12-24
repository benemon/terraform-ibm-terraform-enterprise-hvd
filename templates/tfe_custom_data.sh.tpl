#! /bin/bash
# Copyright IBM Corp. 2026
# SPDX-License-Identifier: MPL-2.0

set -Eeuo pipefail
umask 077
LOGFILE=/var/log/tfe-cloud-init.log
TFE_DIR=/etc/tfe
TLS_DIR=$TFE_DIR/tls
TFE_IMAGE=images.releases.hashicorp.com/hashicorp/terraform-enterprise:${image_tag}
%{ if container_runtime == "docker" ~}
CONTAINER_LOG_GLOB='/var/lib/docker/containers/*/*-json.log'
%{ else ~}
CONTAINER_LOG_GLOB='/var/lib/containers/storage/overlay-containers/*/userdata/ctr.log'
%{ endif ~}
SM_URL="https://${sm_instance_guid}.private.${sm_region}.secrets-manager.appdomain.cloud"
log() { printf '%s [%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$1" "$2" | tee -a "$LOGFILE"; }
# What TFE needs stays in its settings file; the copies made on the way are removed whether or not the start succeeds.
remove_secret_copies() {
  rm -f "$TFE_DIR/iam-token" "$TFE_DIR/license.hclic" "$TFE_DIR/encryption-password" "$TFE_DIR/database-user-password" "$TFE_DIR/redis-password" "$TFE_DIR"/cos-*
}

fail() {
  remove_secret_copies
  log ERROR "TFE startup failed at line $1."
  exit 1
}
trap 'fail $LINENO' ERR

configure_sshd() {
  mkdir -p /etc/ssh/sshd_config.d
  cat > /etc/ssh/sshd_config.d/00-key-only.conf <<'SSH'
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin prohibit-password
SSH
  chmod 0600 /etc/ssh/sshd_config.d/00-key-only.conf
  # Ubuntu 24.04 starts sshd on the first connection: until then the directory its check needs is absent.
  mkdir -p /run/sshd
  sshd -t
  systemctl reload-or-restart ssh 2>/dev/null || systemctl reload-or-restart sshd
}

install_packages() {
  if [[ "${os_distro}" == ubuntu ]]; then
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -y && apt-get install -y ca-certificates curl jq openssl
  else
    dnf install -y ca-certificates curl jq openssl
  fi
}

install_database_packages() {
  if [[ "${os_distro}" == ubuntu ]]; then apt-get install -y postgresql-client; else dnf install -y postgresql; fi
}

request_token() {
  local api_key token
  api_key=$(cat "$TFE_DIR/iam-api-key")
  token=$(curl -sS --fail -X POST https://iam.cloud.ibm.com/identity/token --config - <<CURL | jq -er '.access_token'
header = "Content-Type: application/x-www-form-urlencoded"
data-urlencode = "grant_type=urn:ibm:params:oauth:grant-type:apikey"
data-urlencode = "apikey=$api_key"
CURL
)
  printf '%s' "$token" > "$TFE_DIR/iam-token"
  chmod 0600 "$TFE_DIR/iam-token"
}

install_logs_agent() {
  local package bucket work
  bucket=https://logs-router-agent-install-packages.s3.us.cloud-object-storage.appdomain.cloud
  if [[ "${os_distro}" == ubuntu ]]; then
    package="logs-router-agent-ubuntu$(. /etc/os-release && cut -d. -f1 <<< "$VERSION_ID")-${cloud_logs_agent_version}.deb"
  else
    package="logs-router-agent-${cloud_logs_agent_version}.rpm"
  fi
  work=$(mktemp -d)
  curl -sSL --fail --output-dir "$work" -O "$bucket/$package" -O "$bucket/$package.sha256"
  (cd "$work" && sha256sum -c "$package.sha256")
  if [[ "${os_distro}" == ubuntu ]]; then apt-get install -y "$work/$package"; else rpm -i "$work/$package"; fi
  rm -rf "$work"
  sed -i 's/^\(  HTTP_Listen  *\).*/\1127.0.0.1/' /etc/fluent-bit/fluent-bit.conf
  cat > /etc/fluent-bit/inputs.conf <<EOF_INPUTS
[INPUT]
  Name              tail
  Tag               tfe.*
  Path              $LOGFILE,$CONTAINER_LOG_GLOB
  Path_Key          file
  DB                /var/lib/fluent-bit/fluent-bit.DB
  Buffer_Chunk_Size 32KB
  Buffer_Max_Size   256KB
  Skip_Long_Lines   On
  Refresh_Interval  10
  Read_from_Head    On
  storage.type      filesystem
  storage.pause_on_chunks_overlimit on
EOF_INPUTS
  cat > /etc/fluent-bit/outputs.conf <<EOF_OUTPUTS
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
EOF_OUTPUTS
  {
    printf 'APPLICATION_NAME=%s-tfe\n' '${friendly_name_prefix}'
    printf 'SUBSYSTEM_NAME=%s\n' "$(hostname -s)"
    printf 'IAM_API_KEY=%s\n' "$(cat "$TFE_DIR/iam-api-key")"
  } > /etc/fluent-bit/env.conf
  chmod 0600 /etc/fluent-bit/env.conf
  systemctl daemon-reload
  systemctl enable fluent-bit
  systemctl restart fluent-bit
}

retrieve_secret() {
  local secret_id="$1" field="$2" destination="$3"
  curl -sS --fail -H 'Accept: application/json' --config - "$SM_URL/api/v2/secrets/$secret_id" <<CURL | jq -er --arg field "$field" '.[$field]' > "$destination"
header = "Authorization: Bearer $(cat "$TFE_DIR/iam-token")"
CURL
  chmod 0600 "$destination"
}

retrieve_secrets() {
  retrieve_secret '${sm_secret_ids.license}' payload "$TFE_DIR/license.hclic"
  retrieve_secret '${sm_secret_ids.encryption_password}' payload "$TFE_DIR/encryption-password"
  retrieve_secret '${sm_secret_ids.database_user_password}' payload "$TFE_DIR/database-user-password"
%{ if operational_mode == "active-active" ~}
  retrieve_secret '${sm_secret_ids.redis_password}' payload "$TFE_DIR/redis-password"
%{ endif ~}
  retrieve_secret '${sm_secret_ids.tls}' certificate "$TLS_DIR/cert.pem"
  retrieve_secret '${sm_secret_ids.tls}' private_key "$TLS_DIR/key.pem"
  curl -sS --fail -H 'Accept: application/json' --config - "$SM_URL/api/v2/secrets/${sm_secret_ids.tls}" <<CURL | jq -r '.intermediate // empty' > "$TLS_DIR/chain.pem"
header = "Authorization: Bearer $(cat "$TFE_DIR/iam-token")"
CURL
  printf '%s' '${database_ca_base64}' | base64 -d > "$TLS_DIR/database-ca.pem"
%{ if operational_mode == "active-active" ~}
  printf '%s' '${redis_ca_base64}' | base64 -d > "$TLS_DIR/redis-ca.pem"
  cat "$TLS_DIR/chain.pem" "$TLS_DIR/database-ca.pem" "$TLS_DIR/redis-ca.pem" > "$TLS_DIR/bundle.pem"
%{ else ~}
  cat "$TLS_DIR/chain.pem" "$TLS_DIR/database-ca.pem" > "$TLS_DIR/bundle.pem"
%{ endif ~}
  # The container runs TFE as a user of its own in group root; nothing else on the node is in that group.
  chmod 0750 "$TLS_DIR"
  chmod 0640 "$TLS_DIR"/*.pem
  retrieve_secret '${sm_secret_ids.hmac}' payload "$TFE_DIR/cos-hmac.json"
  jq -er '.access_key_id' "$TFE_DIR/cos-hmac.json" > "$TFE_DIR/cos-access-key-id"
  jq -er '.secret_access_key' "$TFE_DIR/cos-hmac.json" > "$TFE_DIR/cos-secret-access-key"
  chmod 0600 "$TFE_DIR"/cos-*
}

install_container_runtime() {
  if [[ "${container_runtime}" == docker ]]; then
    install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
    chmod a+r /etc/apt/keyrings/docker.asc
    . /etc/os-release
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $VERSION_CODENAME stable" > /etc/apt/sources.list.d/docker.list
    apt-get update -y && apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    systemctl enable --now docker
  else
    dnf install -y container-tools podman-docker
    systemctl enable --now podman.socket
  fi
}

yaml_quote() { jq -Rn --arg value "$1" '$value'; }

write_database_extensions() {
  local password
  password=$(cat "$TFE_DIR/database-user-password")
  # Databases for PostgreSQL puts extensions in its own schema, and TFE's start-up check refuses a database
  # where they are not installed already.
  if ! PGPASSWORD="$password" psql "host=${database_host} port=${database_port} dbname=${database_name} user=${database_user} sslmode=verify-full sslrootcert=$TLS_DIR/database-ca.pem" -v ON_ERROR_STOP=1 > "$TFE_DIR/extensions.log" 2>&1 <<'SQL'
begin;
select pg_advisory_xact_lock(hashtext('tfe required extensions'));
create extension if not exists hstore;
create extension if not exists "uuid-ossp";
create extension if not exists citext;
commit;
SQL
  then
    log ERROR "Could not connect to the TFE database as '${database_user}' or create its extensions: $(grep -m1 -iE 'error|fatal' "$TFE_DIR/extensions.log" | cut -c1-200)"
    return 1
  fi
}

write_config() {
  local env_file="$TFE_DIR/tfe.env"
  {
    printf 'TFE_HOSTNAME=%s\n' '${hostname}'
    printf 'TFE_LICENSE=%s\n' "$(tr -d '\n' < "$TFE_DIR/license.hclic")"
    printf 'TFE_OPERATIONAL_MODE=%s\nTFE_ENCRYPTION_PASSWORD=%s\n' '${operational_mode}' "$(cat "$TFE_DIR/encryption-password")"
    printf 'TFE_CAPACITY_CONCURRENCY=10\nTFE_RUN_PIPELINE_DRIVER=docker\nTFE_HTTP_PORT=8080\nTFE_HTTPS_PORT=8443\n'
    printf 'TFE_DATABASE_HOST=%s:%s\nTFE_DATABASE_NAME=%s\nTFE_DATABASE_USER=%s\n' '${database_host}' '${database_port}' '${database_name}' '${database_user}'
    printf 'TFE_DATABASE_PASSWORD=%s\nTFE_DATABASE_PARAMETERS=%s\n' "$(cat "$TFE_DIR/database-user-password")" '${tfe_database_parameters}'
    printf 'TFE_OBJECT_STORAGE_TYPE=s3\nTFE_OBJECT_STORAGE_S3_BUCKET=%s\nTFE_OBJECT_STORAGE_S3_REGION=%s\n' '${cos_bucket}' '${cos_region}'
    printf 'TFE_OBJECT_STORAGE_S3_ENDPOINT=%s\nTFE_OBJECT_STORAGE_S3_USE_INSTANCE_PROFILE=false\n' '${cos_endpoint}'
    printf 'TFE_OBJECT_STORAGE_S3_ACCESS_KEY_ID=%s\n' "$(cat "$TFE_DIR/cos-access-key-id")"
    printf 'TFE_OBJECT_STORAGE_S3_SECRET_ACCESS_KEY=%s\n' "$(cat "$TFE_DIR/cos-secret-access-key")"
    printf 'TFE_TLS_CERT_FILE=/etc/ssl/private/terraform-enterprise/cert.pem\nTFE_TLS_KEY_FILE=/etc/ssl/private/terraform-enterprise/key.pem\nTFE_TLS_CA_BUNDLE_FILE=/etc/ssl/private/terraform-enterprise/bundle.pem\n'
    printf 'TFE_RUN_PIPELINE_DOCKER_EXTRA_HOSTS=%s:%s\n' '${hostname}' '${node_address}'
    printf 'TFE_DISK_CACHE_PATH=/var/cache/tfe-task-worker\nTFE_DISK_CACHE_VOLUME_NAME=terraform-enterprise-cache\n'
%{ if operational_mode == "active-active" ~}
    printf 'TFE_REDIS_HOST=%s:%s\nTFE_REDIS_USER=admin\n' '${redis_host}' '${redis_port}'
    printf 'TFE_REDIS_PASSWORD=%s\nTFE_REDIS_USE_AUTH=true\nTFE_REDIS_USE_TLS=true\n' "$(cat "$TFE_DIR/redis-password")"
    printf 'TFE_VAULT_CLUSTER_ADDRESS=https://%s:8201\n' '${node_address}'
%{ endif ~}
  } > "$env_file"
  chmod 0600 "$env_file"
%{ if container_runtime == "docker" ~}
  cat > "$TFE_DIR/compose.yaml" <<EOF
---
name: tfe
services:
  tfe:
    image: $TFE_IMAGE
    restart: unless-stopped
    stop_grace_period: 30s
    env_file:
      - $env_file
    extra_hosts:
      - ${hostname}:${node_address}
    cap_add:
      - IPC_LOCK
    read_only: true
    tmpfs:
      - /tmp:mode=01777
      - /var/run
      - /var/log/terraform-enterprise
    ports:
      - 80:8080
      - 443:8443
%{ if operational_mode == "active-active" ~}
      - 8201:8201
%{ endif ~}
    volumes:
      - type: bind
        source: /var/run/docker.sock
        target: /var/run/docker.sock
      - type: bind
        source: $TLS_DIR
        target: /etc/ssl/private/terraform-enterprise
      - type: volume
        source: terraform-enterprise-cache
        target: /var/cache/tfe-task-worker/terraform
    logging:
      driver: json-file
      options:
        max-size: 50m
        max-file: "5"
volumes:
  terraform-enterprise-cache:
    name: terraform-enterprise-cache
EOF
  chmod 0600 "$TFE_DIR/compose.yaml"
  cat > /etc/systemd/system/tfe.service <<'UNIT'
[Unit]
Description=Terraform Enterprise
After=docker.service
Requires=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/bin/docker compose -f /etc/tfe/compose.yaml up -d
ExecStop=/usr/bin/docker compose -f /etc/tfe/compose.yaml down

[Install]
WantedBy=multi-user.target
UNIT
%{ else ~}
  mkdir -p /etc/containers/systemd
  {
    cat <<EOF
---
apiVersion: "v1"
kind: "Pod"
metadata:
  labels:
    app: "tfe"
  name: "tfe"
spec:
  hostAliases:
    - ip: ${node_address}
      hostnames:
        - "${hostname}"
  containers:
  - env:
EOF
    while read -r setting; do
      printf '    - name: %s\n      value: %s\n' "$(yaml_quote "$${setting%%=*}")" "$(yaml_quote "$${setting#*=}")"
    done < "$env_file"
    cat <<EOF
    image: $TFE_IMAGE
    name: "terraform-enterprise"
    ports:
    - containerPort: 8080
      hostPort: 80
    - containerPort: 8443
      hostPort: 443
%{ if operational_mode == "active-active" ~}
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
      path: "$TLS_DIR"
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
  } > /etc/containers/systemd/tfe-pod.yaml
  chmod 0600 /etc/containers/systemd/tfe-pod.yaml
  # The log file is what the Cloud Logs agent reads; journald is the Quadlet default.
  cat > /etc/containers/systemd/tfe.kube <<'UNIT'
[Unit]
Description=Terraform Enterprise Kubernetes deployment.

[Install]
WantedBy=default.target

[Service]
Restart=always

[Kube]
Yaml=tfe-pod.yaml
LogDriver=k8s-file
UNIT
%{ endif ~}
}

install_tls_refresh() {
  cat > /usr/local/sbin/tfe-tls-refresh <<'SCRIPT'
#!/usr/bin/env bash
SM_URL="https://${sm_instance_guid}.private.${sm_region}.secrets-manager.appdomain.cloud"
TLS_DIR=/etc/tfe/tls
set -euo pipefail
umask 077
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
trap 'printf "%s [ERROR] TFE certificate refresh failed at line %s.\n" "$(date "+%Y-%m-%d %H:%M:%S")" "$LINENO" >> /var/log/tfe-cloud-init.log' ERR
api_key=$(cat /etc/tfe/iam-api-key)
curl -sS --fail -X POST https://iam.cloud.ibm.com/identity/token --config - <<CURL | jq -er '.access_token' > "$work/token"
header = "Content-Type: application/x-www-form-urlencoded"
data-urlencode = "grant_type=urn:ibm:params:oauth:grant-type:apikey"
data-urlencode = "apikey=$api_key"
CURL
curl -sS --fail -H 'Accept: application/json' --config - "$SM_URL/api/v2/secrets/${sm_secret_ids.tls}" > "$work/secret.json" <<CURL
header = "Authorization: Bearer $(cat "$work/token")"
CURL
jq -er '.certificate' "$work/secret.json" > "$work/cert.pem"
jq -er '.private_key' "$work/secret.json" > "$work/key.pem"
jq -r '.intermediate // empty' "$work/secret.json" > "$work/chain.pem"
[[ "$(openssl x509 -in "$work/cert.pem" -noout -pubkey | openssl sha256)" == "$(openssl pkey -in "$work/key.pem" -pubout | openssl sha256)" ]]
if ! cmp -s "$work/cert.pem" "$TLS_DIR/cert.pem" || ! cmp -s "$work/key.pem" "$TLS_DIR/key.pem" || ! cmp -s "$work/chain.pem" "$TLS_DIR/chain.pem"; then
  install -m 0640 "$work/cert.pem" "$TLS_DIR/cert.pem"
  install -m 0640 "$work/key.pem" "$TLS_DIR/key.pem"
  install -m 0640 "$work/chain.pem" "$TLS_DIR/chain.pem"
%{ if operational_mode == "active-active" ~}
  cat "$TLS_DIR/chain.pem" "$TLS_DIR/database-ca.pem" "$TLS_DIR/redis-ca.pem" > "$TLS_DIR/bundle.pem"
%{ else ~}
  cat "$TLS_DIR/chain.pem" "$TLS_DIR/database-ca.pem" > "$TLS_DIR/bundle.pem"
%{ endif ~}
  systemctl restart tfe.service
fi
SCRIPT
  chmod 0700 /usr/local/sbin/tfe-tls-refresh
  cat > /etc/systemd/system/tfe-tls-refresh.service <<'UNIT'
[Unit]
Description=Refresh Terraform Enterprise TLS certificate
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/tfe-tls-refresh
UNIT
  cat > /etc/systemd/system/tfe-tls-refresh.timer <<'UNIT'
[Unit]
Description=Check Terraform Enterprise TLS certificate daily
[Timer]
OnCalendar=daily
RandomizedDelaySec=45m
Persistent=true
[Install]
WantedBy=timers.target
UNIT
  systemctl daemon-reload
  systemctl enable --now tfe-tls-refresh.timer
}

wait_for_health() {
  local attempt code
  for attempt in $(seq 1 240); do
    code=$(curl -ks --max-time 5 -o /dev/null -w '%%{http_code}' https://127.0.0.1/api/v1/health/readiness || true)
    if [[ "$code" == 200 ]]; then log INFO "TFE readiness check passed."; return 0; fi
    sleep 5
  done
  log ERROR "TFE did not report ready within 20 minutes: $(journalctl -u tfe.service --no-pager -n 400 | grep -oE 'startup check failed: check=[a-z-]+[^"]*' | sort -u | cut -c1-300 | tr '\n' ' ')"
  return 1
}

main() {
  mkdir -p "$TFE_DIR" "$TLS_DIR"
  touch "$LOGFILE" && chmod 0600 "$LOGFILE"
  printf '%s' '${node_api_key}' > "$TFE_DIR/iam-api-key"
  chmod 0600 "$TFE_DIR/iam-api-key"
  log INFO "Configuring key-only SSH."
  configure_sshd
  log INFO "Installing bootstrap packages."
  install_packages
  log INFO "Installing IBM Cloud Logs agent."
  install_logs_agent
  request_token
  install_database_packages
  log INFO "Installing the container runtime."
  install_container_runtime
  log INFO "Retrieving TFE secrets from Secrets Manager."
  retrieve_secrets
  log INFO "Preparing PostgreSQL extensions."
  write_database_extensions
  log INFO "Logging in and pulling the TFE image."
  if [[ "${container_runtime}" == docker ]]; then
    docker login images.releases.hashicorp.com --username terraform --password-stdin < "$TFE_DIR/license.hclic"
    docker pull "$TFE_IMAGE"
  else
    podman login images.releases.hashicorp.com --username terraform --password-stdin < "$TFE_DIR/license.hclic"
    podman pull "$TFE_IMAGE"
  fi
  write_config
  install_tls_refresh
  log INFO "Starting the TFE service."
  systemctl daemon-reload
%{ if container_runtime == "docker" ~}
  systemctl enable --now tfe.service
%{ else ~}
  # Quadlet generates the unit, enabled by its [Install] section; systemd refuses to enable a generated unit.
  systemctl start tfe.service
%{ endif ~}
  wait_for_health
  remove_secret_copies
  log INFO "TFE startup completed."
}
main "$@"
