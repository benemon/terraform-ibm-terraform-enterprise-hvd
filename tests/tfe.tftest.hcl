# Copyright IBM Corp. 2026
# SPDX-License-Identifier: MPL-2.0

mock_provider "ibm" {
  mock_resource "ibm_iam_service_api_key" {
    defaults = { apikey = "mock-node-api-key" }
  }
  mock_resource "ibm_is_lb" {
    defaults = { hostname = "mock-eu-gb.lb.appdomain.cloud" }
  }
  mock_resource "ibm_is_security_group" {
    defaults = { id = "r018-mock-security-group" }
  }
  mock_resource "ibm_is_subnet_reserved_ip" {
    defaults = { address = "10.0.1.10", reserved_ip = "r006-mock-reserved-ip" }
  }
  mock_resource "ibm_is_instance" {
    defaults = { id = "r006-mock-instance" }
  }
  mock_resource "ibm_database" {
    defaults = { id = "crn:v1:bluemix:public:databases-for-postgresql:eu-gb:a/0123456789abcdef0123456789abcdef:12345678-0000-0000-0000-000000000001::" }
  }
  mock_resource "ibm_kms_key" {
    defaults = { key_id = "mock-key-id", crn = "mock-key-crn" }
  }
  mock_resource "ibm_cos_bucket" {
    defaults = { bucket_name = "mock-tfe-bucket", kms_key_crn = "mock-unconfigured-key" }
  }
  mock_resource "ibm_resource_key" {
    defaults = { credentials = { "cos_hmac_keys.access_key_id" = "mock-hmac-access", "cos_hmac_keys.secret_access_key" = "mock-hmac-secret" } }
  }
  mock_resource "ibm_sm_arbitrary_secret" {
    defaults = {
      secret_id = "eeeeeeee-0000-0000-0000-000000000001"
      crn       = "crn:v1:bluemix:public:secrets-manager:eu-gb:a/0123456789abcdef0123456789abcdef:11111111-2222-3333-4444-555555555555:secret:eeeeeeee-0000-0000-0000-000000000001"
    }
  }
  mock_data "ibm_is_vpc" {
    defaults = { cse_source_addresses = [{ address = "10.16.0.1", zone_name = "eu-gb-1" }, { address = "10.16.0.2", zone_name = "eu-gb-2" }] }
  }
  mock_data "ibm_is_subnet" {
    defaults = { zone = "eu-gb-1", ipv4_cidr_block = "10.0.1.0/24" }
  }
  mock_data "ibm_sm_arbitrary_secret" {
    defaults = { payload = "MockDatabasePassword01" }
  }
  mock_data "ibm_database_connection" {
    defaults = {
      postgres = [{ database = "ibmclouddb", hosts = [{ hostname = "mock-db.private.databases.appdomain.cloud", port = 31000 }], certificate = [{ certificate_base64 = "bW9jay1jYQ==" }] }]
      redis    = [{ hosts = [{ hostname = "mock-redis.private.databases.appdomain.cloud", port = 32000 }], certificate = [{ certificate_base64 = "bW9jay1yZWRpcy1jYQ==" }] }]
    }
  }
}

variables {
  friendly_name_prefix               = "test-tfe"
  resource_group_id                  = "r006-resource-group"
  vpc_id                             = "r006-vpc"
  tfe_subnet_ids                     = ["r006-subnet-node"]
  lb_subnet_ids                      = ["r006-subnet-lb"]
  vm_image_id                        = "mock-image-id"
  sm_tfe_license_crn                 = "crn:v1:bluemix:public:secrets-manager:eu-gb:a/0123456789abcdef0123456789abcdef:11111111-2222-3333-4444-555555555555:secret:aaaaaaaa-0000-0000-0000-000000000001"
  sm_tfe_encryption_password_crn     = "crn:v1:bluemix:public:secrets-manager:eu-gb:a/0123456789abcdef0123456789abcdef:11111111-2222-3333-4444-555555555555:secret:aaaaaaaa-0000-0000-0000-000000000002"
  sm_tfe_database_admin_password_crn = "crn:v1:bluemix:public:secrets-manager:eu-gb:a/0123456789abcdef0123456789abcdef:11111111-2222-3333-4444-555555555555:secret:aaaaaaaa-0000-0000-0000-000000000003"
  sm_tfe_database_user_password_crn  = "crn:v1:bluemix:public:secrets-manager:eu-gb:a/0123456789abcdef0123456789abcdef:11111111-2222-3333-4444-555555555555:secret:aaaaaaaa-0000-0000-0000-000000000004"
  sm_tfe_redis_password_crn          = "crn:v1:bluemix:public:secrets-manager:eu-gb:a/0123456789abcdef0123456789abcdef:11111111-2222-3333-4444-555555555555:secret:aaaaaaaa-0000-0000-0000-000000000005"
  sm_tfe_tls_crn                     = "crn:v1:bluemix:public:secrets-manager:eu-gb:a/0123456789abcdef0123456789abcdef:11111111-2222-3333-4444-555555555555:secret:aaaaaaaa-0000-0000-0000-000000000006"
  sm_tfe_secret_group_id             = "ffffffff-0000-0000-0000-000000000001"
  cloud_logs_instance_crn            = "crn:v1:bluemix:public:logs:eu-gb:a/0123456789abcdef0123456789abcdef:22222222-2222-3333-4444-555555555555::"
  cos_instance_crn                   = "crn:v1:bluemix:public:cloud-object-storage:global:a/0123456789abcdef0123456789abcdef:33333333-2222-3333-4444-555555555555::"
  key_protect_instance_guid          = "44444444-2222-3333-4444-555555555555"
  tfe_fqdn                           = "tfe.example.com"
}

override_data {
  target = data.ibm_database_connection.tfe
  values = {
    postgres = [{ database = "ibmclouddb", hosts = [{ hostname = "mock-db.private.databases.appdomain.cloud", port = 31000 }], certificate = [{ certificate_base64 = "bW9jay1jYQ==" }] }]
  }
}

override_data {
  target = data.ibm_database_connection.redis
  values = {
    rediss = [{ hosts = [{ hostname = "mock-redis.private.databases.appdomain.cloud", port = 32000 }], certificate = [{ certificate_base64 = "bW9jay1yZWRpcy1jYQ==" }] }]
  }
}





run "security_groups_are_created_when_not_given" {
  command = apply
  variables { vm_image_id = "mock-image-id" }
  assert {
    condition     = length(ibm_is_security_group.tfe) == 1 && length(ibm_is_security_group.lb) == 1
    error_message = "The module creates both groups when their IDs are null."
  }
}

run "public_dns_record" {
  command = apply
  variables {
    create_tfe_public_dns_record  = true
    cis_instance_crn              = "crn:v1:bluemix:public:internet-svcs:global:a/0123456789abcdef0123456789abcdef:55555555-2222-3333-4444-555555555555::"
    cis_domain_id                 = "66666666-2222-3333-4444-555555555555"
    tfe_public_dns_record_proxied = true
  }
  assert {
    condition     = ibm_cis_dns_record.tfe[0].type == "CNAME" && ibm_cis_dns_record.tfe[0].name == "tfe.example.com" && ibm_cis_dns_record.tfe[0].content == "mock-eu-gb.lb.appdomain.cloud" && ibm_cis_dns_record.tfe[0].proxied
    error_message = "The public CIS record points to the load balancer and uses the requested proxy setting."
  }
}

run "active_active_configuration" {
  command = apply
  variables { vm_image_id = "mock-image-id" }
  assert {
    condition     = length(ibm_database.redis) == 1 && length(ibm_is_security_group_rule.tfe_ingress_cluster) == 1
    error_message = "Active-active mode creates Redis and opens the node cluster port."
  }
  assert {
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : strcontains(script, "    - name: \"TFE_REDIS_USER\"\n      value: admin\n") && strcontains(script, "    - name: \"TFE_REDIS_USE_TLS\"\n      value: true\n") && strcontains(script, "    - name: \"TFE_VAULT_CLUSTER_ADDRESS\"")])
    error_message = "IBM's Redis needs its user name and TLS, and the nodes their cluster address."
  }
  assert {
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : strcontains(script, "    - name: \"TFE_DATABASE_HOST\"\n      value: mock-db.private.databases.appdomain.cloud:31000\n") && strcontains(script, "      value: \"false\"\n    - name: \"TFE_OBJECT_STORAGE_S3_ACCESS_KEY_ID\"\n      value: $TFE_OBJECT_STORAGE_S3_ACCESS_KEY_ID\n") && strcontains(script, "      value: https://s3.direct.eu-gb.cloud-object-storage.appdomain.cloud\n") && strcontains(script, "image: images.releases.hashicorp.com/hashicorp/terraform-enterprise:2.1.2\n")])
    error_message = "The database host carries its port, object storage uses HMAC keys on the direct endpoint, and the image is the pinned one."
  }
  assert {
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : strcontains(script, "create extension if not exists hstore;") && strcontains(script, "create extension if not exists \"uuid-ossp\";") && strcontains(script, "create extension if not exists citext;") && strcontains(script, "pg_advisory_xact_lock") && strcontains(script, "sslmode=verify-full sslrootcert=$TFE_TLS_CERTS_DIR/database-ca.pem") && strcontains(script, "Could not connect to the TFE database as 'tfeuser'")])
    error_message = "The startup script creates the PostgreSQL extensions under TLS verification and names a failure to connect."
  }
  assert {
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : strcontains(script, "openssl pkey -in \"$work/key.pem\" -pubout | openssl sha256)\" ]]\ninstall -m 0640") && strcontains(script, "\nsystemctl restart tfe.service\n")])
    error_message = "The certificate refresh checks the certificate against the key before installing either, then restarts TFE."
  }
  assert {
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : length(regexall("mock-node-api-key", script)) == 1 && !strcontains(script, "MockDatabasePassword01") && !strcontains(script, "MockRedisPassword0001") && !strcontains(script, "mock-hmac-secret") && !strcontains(script, "--password $TFE_LICENSE")])
    error_message = "Only the node API key is embedded in user data, and the license is not passed on a command line."
  }
}

run "external_mode_omits_redis_and_cluster_port" {
  command = apply
  variables {
    vm_image_id          = "mock-image-id"
    tfe_operational_mode = "external"
  }
  assert {
    condition     = length(ibm_database.redis) == 0 && length(ibm_is_security_group_rule.tfe_ingress_cluster) == 0 && alltrue([for script in nonsensitive(local.user_data_rendered) : !strcontains(script, "TFE_REDIS_HOST") && !strcontains(script, "hostPort: 8201") && !strcontains(script, "TFE_VAULT_CLUSTER_ADDRESS")])
    error_message = "External mode does not create Redis or open the TFE cluster port."
  }
}

run "given_security_groups_are_used" {
  command = apply
  variables {
    vm_image_id                = "mock-image-id"
    tfe_security_group_id      = "r018-given-tfe"
    lb_security_group_id       = "r018-given-lb"
    cidr_allow_ingress_tfe_443 = ["10.0.9.0/24"]
    sg_allow_ingress_vm_ssh    = ["r018-bastion"]
  }
  assert {
    condition     = length(ibm_is_security_group.tfe) == 0 && length(ibm_is_security_group.lb) == 0 && ibm_is_lb.tfe.security_groups == toset(["r018-given-lb"]) && ibm_is_security_group_rule.tfe_ingress_lb.group == "r018-given-tfe"
    error_message = "Given groups are attached to nodes, load balancer and rules without creating replacements."
  }
  assert {
    condition     = ibm_is_security_group_rule.lb_ingress_443_cidr[0].remote == "10.0.9.0/24" && ibm_is_security_group_rule.tfe_ingress_ssh_sg[0].remote == "r018-bastion"
    error_message = "HTTPS and SSH ingress use the configured source ranges and groups."
  }
}



run "object_storage_is_bucket_scoped" {
  command = apply
  variables { vm_image_id = "mock-image-id" }
  assert {
    condition     = ibm_cos_bucket.tfe.kms_key_crn == ibm_kms_key.tfe_cos.crn && ibm_iam_service_policy.cos_writer.resources[0].resource_type == "bucket" && ibm_iam_service_policy.cos_writer.resources[0].resource == ibm_cos_bucket.tfe.bucket_name && ibm_iam_service_policy.cos_writer.resources[0].resource_instance_id == "33333333-2222-3333-4444-555555555555" && ibm_iam_service_policy.cos_writer.roles == tolist(["Writer"]) && ibm_resource_key.cos_writer.role == "NONE"
    error_message = "TFE's HMAC identity has Writer access scoped to the encrypted bucket."
  }
  assert {
    condition     = ibm_sm_arbitrary_secret.cos_hmac_key.secret_group_id == "ffffffff-0000-0000-0000-000000000001" && strcontains(nonsensitive(ibm_sm_arbitrary_secret.cos_hmac_key.payload), "mock-hmac-access")
    error_message = "The bucket HMAC credentials are stored in the TFE Secrets Manager group."
  }
}

run "private_dns_record" {
  command = apply
  variables {
    vm_image_id                = "mock-image-id"
    create_tfe_dns_record      = true
    dns_services_instance_guid = "12345678-0000-0000-0000-000000000001"
    dns_zone_id                = "example.com:12345678-0000-0000-0000-000000000002"
  }
  assert {
    condition     = ibm_dns_resource_record.tfe[0].type == "CNAME" && ibm_dns_resource_record.tfe[0].name == "tfe.example.com" && ibm_dns_resource_record.tfe[0].rdata == "mock-eu-gb.lb.appdomain.cloud"
    error_message = "The private record aliases the TFE name to the load balancer."
  }
}

run "invalid_runtime_distribution_is_rejected" {
  command = plan
  variables {
    vm_os_distro      = "ubuntu"
    container_runtime = "podman"
  }
  expect_failures = [var.container_runtime]
}

run "multiple_external_nodes_are_rejected" {
  command = plan
  variables {
    instance_count       = 2
    tfe_operational_mode = "external"
  }
  expect_failures = [var.instance_count]
}

run "short_database_user_is_rejected" {
  command = plan
  variables { tfe_database_user = "abc" }
  expect_failures = [var.tfe_database_user]
}

run "friendly_name_prefix_length_is_checked" {
  command = plan
  variables { friendly_name_prefix = "this-prefix-is-too-long" }
  expect_failures = [var.friendly_name_prefix]
}

run "resource_tag_values_must_be_lowercase" {
  command = plan
  variables { resource_tags = ["Production"] }
  expect_failures = [var.resource_tags]
}

run "tfe_subnet_list_must_not_be_empty" {
  command = plan
  variables { tfe_subnet_ids = [] }
  expect_failures = [var.tfe_subnet_ids]
}

run "lb_subnet_list_must_not_be_empty" {
  command = plan
  variables { lb_subnet_ids = [] }
  expect_failures = [var.lb_subnet_ids]
}

run "license_crn_must_be_a_secret_manager_secret" {
  command = plan
  variables { sm_tfe_license_crn = "not-a-secret-crn" }
  expect_failures = [var.sm_tfe_license_crn]
}

run "encryption_password_secret_must_share_the_license_instance" {
  command = plan
  variables { sm_tfe_encryption_password_crn = "crn:v1:bluemix:public:secrets-manager:eu-gb:a/0123456789abcdef0123456789abcdef:99999999-2222-3333-4444-555555555555:secret:aaaaaaaa-0000-0000-0000-000000000007" }
  expect_failures = [var.sm_tfe_encryption_password_crn]
}

run "database_admin_password_secret_must_share_the_license_instance" {
  command = plan
  variables { sm_tfe_database_admin_password_crn = "crn:v1:bluemix:public:secrets-manager:eu-gb:a/0123456789abcdef0123456789abcdef:99999999-2222-3333-4444-555555555555:secret:aaaaaaaa-0000-0000-0000-000000000007" }
  expect_failures = [var.sm_tfe_database_admin_password_crn]
}

run "database_user_password_secret_must_share_the_license_instance" {
  command = plan
  variables { sm_tfe_database_user_password_crn = "crn:v1:bluemix:public:secrets-manager:eu-gb:a/0123456789abcdef0123456789abcdef:99999999-2222-3333-4444-555555555555:secret:aaaaaaaa-0000-0000-0000-000000000007" }
  expect_failures = [var.sm_tfe_database_user_password_crn]
}

run "redis_password_secret_must_share_the_license_instance" {
  command = plan
  variables { sm_tfe_redis_password_crn = "crn:v1:bluemix:public:secrets-manager:eu-gb:a/0123456789abcdef0123456789abcdef:99999999-2222-3333-4444-555555555555:secret:aaaaaaaa-0000-0000-0000-000000000007" }
  expect_failures = [var.sm_tfe_redis_password_crn]
}

run "tls_secret_must_share_the_license_instance" {
  command = plan
  variables { sm_tfe_tls_crn = "crn:v1:bluemix:public:secrets-manager:eu-gb:a/0123456789abcdef0123456789abcdef:99999999-2222-3333-4444-555555555555:secret:aaaaaaaa-0000-0000-0000-000000000007" }
  expect_failures = [var.sm_tfe_tls_crn]
}

run "cloud_logs_crn_must_be_a_logs_instance" {
  command = plan
  variables { cloud_logs_instance_crn = "not-a-logs-crn" }
  expect_failures = [var.cloud_logs_instance_crn]
}

run "private_dns_requires_a_dns_services_instance" {
  command = plan
  variables {
    create_tfe_dns_record = true
    dns_zone_id           = "example.com:12345678-0000-0000-0000-000000000002"
  }
  expect_failures = [var.dns_services_instance_guid]
}

run "private_dns_requires_a_zone" {
  command = plan
  variables {
    create_tfe_dns_record      = true
    dns_services_instance_guid = "12345678-0000-0000-0000-000000000001"
  }
  expect_failures = [var.dns_zone_id]
}

run "public_dns_requires_cis_instance_and_domain" {
  command = plan
  variables { create_tfe_public_dns_record = true }
  expect_failures = [var.create_tfe_public_dns_record]
}

run "proxied_dns_requires_public_record" {
  command = plan
  variables { tfe_public_dns_record_proxied = true }
  expect_failures = [var.tfe_public_dns_record_proxied]
}

run "operational_mode_must_be_supported" {
  command = plan
  variables { tfe_operational_mode = "single-node" }
  expect_failures = [var.tfe_operational_mode]
}

run "operating_system_must_be_supported" {
  command = plan
  variables { vm_os_distro = "windows" }
  expect_failures = [var.vm_os_distro]
}

run "container_runtime_must_be_supported" {
  command = plan
  variables { container_runtime = "containerd" }
  expect_failures = [var.container_runtime]
}

run "podman_startup_script" {
  command = apply
  variables { vm_image_id = "mock-image-id" }
  assert {
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : startswith(script, "#!/usr/bin/env bash\n") && strcontains(script, "\n    systemctl start tfe.service\n") && !strcontains(script, "systemctl enable --now tfe.service") && strcontains(script, "[Kube]\nYaml=tfe-pod.yaml\nLogDriver=k8s-file\n")])
    error_message = "The script starts with its interpreter; a Quadlet unit is started, not enabled, and logs to a file."
  }
  assert {
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : strcontains(script, "chmod 0750 $TFE_TLS_CERTS_DIR\n") && length(regexall("chmod 0640 \"\\$DESTINATION_PATH\"", script)) == 1])
    error_message = "The container's user, in group root, must be able to read the certificate files."
  }
  assert {
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : strcontains(script, "    - mountPath: \"/run\"\n      name: \"run\"\n    - mountPath: \"/tmp\"\n      name: \"tmp\"")])
    error_message = "TFE needs /run and /tmp writable on its read-only root filesystem."
  }
  assert {
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : strcontains(script, "  Path              $LOGFILE,$MAINTENANCE_LOGFILE,$TFE_CONTAINER_LOGS\n") && strcontains(script, "TFE_CONTAINER_LOGS='/var/lib/containers/storage/overlay-containers/*/userdata/ctr.log'") && strcontains(script, "\n  remove_iam_token_request\n")])
    error_message = "The Cloud Logs agent reads the startup log and the container's log file, and the token request is removed."
  }
  assert {
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : strcontains(script, "for attempt in $(seq 1 240); do") && strcontains(script, "HEALTH_CHECK_PATH=\"/api/v1/health/readiness\"")])
    error_message = "The readiness wait covers a first start that creates the database schema."
  }
}

run "docker_startup_script" {
  command = apply
  variables {
    vm_image_id          = "mock-image-id"
    vm_os_distro         = "ubuntu"
    container_runtime    = "docker"
    tfe_operational_mode = "external"
  }
  assert {
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : strcontains(script, "mkdir -p /run/sshd\n  sshd -t\n") && strcontains(script, "TFE_CONTAINER_LOGS='/var/lib/docker/containers/*/*-json.log'") && strcontains(script, "\ndocker compose --file /etc/tfe/docker-compose.yaml restart\n") && strcontains(script, "DOCKER_VERSION=\"5:28.0.1-1~ubuntu.")])
    error_message = "The Docker path checks sshd after creating its directory, reads Docker's log files, restarts through Compose and installs the pinned Docker version."
  }
}

run "admin_console_is_off_by_default" {
  command = apply
  variables { vm_image_id = "mock-image-id" }
  assert {
    condition     = length(ibm_is_lb_listener.admin_console) == 0 && length(ibm_is_security_group_rule.tfe_ingress_admin_console_lb) == 0 && alltrue([for script in nonsensitive(local.user_data_rendered) : strcontains(script, "    - name: \"TFE_ADMIN_CONSOLE_DISABLED\"\n      value: \"true\"")])
    error_message = "The admin console is disabled and nothing listens for it unless it is asked for."
  }
}

run "admin_console_listener" {
  command = apply
  variables {
    vm_image_id                          = "mock-image-id"
    tfe_admin_console_disabled           = false
    cidr_allow_ingress_tfe_admin_console = ["10.0.0.0/8"]
  }
  assert {
    condition     = ibm_is_lb_listener.admin_console[0].port == 9443 && ibm_is_security_group_rule.lb_ingress_admin_console_cidr[0].remote == "10.0.0.0/8" && length(ibm_is_lb_pool_member.admin_console) == 1 && output.tfe_admin_console_url_pattern == "https://tfe.example.com:9443"
    error_message = "With the admin console enabled the load balancer listens on its port for the given ranges only."
  }
}

run "admin_console_needs_ranges" {
  command = plan
  variables {
    vm_image_id                = "mock-image-id"
    tfe_admin_console_disabled = false
  }
  expect_failures = [var.cidr_allow_ingress_tfe_admin_console]
}

run "load_balancer_reaches_the_tfe_instances_only" {
  command = apply
  variables { vm_image_id = "mock-image-id" }
  assert {
    condition     = ibm_is_security_group_rule.lb_egress_tfe.direction == "outbound" && ibm_is_security_group_rule.lb_egress_tfe.remote == local.tfe_security_group_id && ibm_is_security_group_rule.lb_egress_tfe.tcp[0].port_min == 443 && ibm_is_security_group_rule.lb_egress_tfe.tcp[0].port_max == 443 && length(ibm_is_security_group_rule.lb_egress_admin_console) == 0
    error_message = "The load balancer's only outbound rule is 443 to the TFE instances."
  }
}

run "external_mode_needs_no_redis_secret" {
  command = apply
  variables {
    vm_image_id               = "mock-image-id"
    tfe_operational_mode      = "external"
    sm_tfe_redis_password_crn = null
  }
  assert {
    condition     = length(ibm_database.redis) == 0 && length(data.ibm_sm_arbitrary_secret.redis_password) == 0
    error_message = "External mode reads no Redis secret."
  }
}

run "active_active_needs_the_redis_secret" {
  command = plan
  variables {
    vm_image_id               = "mock-image-id"
    sm_tfe_redis_password_crn = null
  }
  expect_failures = [var.sm_tfe_redis_password_crn]
}

run "user_data_holds_one_credential_whatever_the_inputs" {
  command = apply
  variables {
    vm_image_id                          = "mock-image-id"
    tfe_iact_subnets                     = "10.0.0.0/8"
    tfe_admin_console_disabled           = false
    cidr_allow_ingress_tfe_admin_console = ["10.0.0.0/8"]
  }
  assert {
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : length(regexall("mock-node-api-key", script)) == 1 && strcontains(script, "    - name: \"TFE_IACT_TOKEN\"\n      value: \n")])
    error_message = "No input puts a second credential in user data: the admin creation token is left for TFE to generate."
  }
}

run "timer_output_reaches_the_log_agent" {
  command = apply
  variables { vm_image_id = "mock-image-id" }
  assert {
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : length(regexall("\\nExecStart=/usr/local/sbin/tfe-tls-refresh\\nStandardOutput=append:\\$MAINTENANCE_LOGFILE\\nStandardError=append:\\$MAINTENANCE_LOGFILE\\n", script)) == 1 && length(regexall("\\n  Path +\\$LOGFILE,\\$MAINTENANCE_LOGFILE,", script)) == 1])
    error_message = "The timer's service writes to a file, and the log agent reads it: it does not read the journal."
  }
}


run "stock_run_image_by_default" {
  command = apply
  variables { vm_image_id = "mock-image-id" }
  assert {
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : strcontains(script, "TFE_RUN_PIPELINE_IMAGE: \n") && strcontains(script, "if [[ -n \"\" ]]; then")])
    error_message = "Without a run image the nodes use the stock one and pull nothing."
  }
}

run "run_image_is_pulled_at_start" {
  command = apply
  variables {
    vm_image_id            = "mock-image-id"
    tfe_run_pipeline_image = "registry.example.com:5050/images/tfe-agent:0123456789ab"
  }
  assert {
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : strcontains(script, "TFE_RUN_PIPELINE_IMAGE: registry.example.com:5050/images/tfe-agent:0123456789ab\n") && strcontains(script, "$TFE_CONTAINER_RUNTIME pull registry.example.com:5050/images/tfe-agent:0123456789ab\n") && length(regexall("\n  pull_tfe_app_image [^\n]*\n  pull_run_pipeline_image ", script)) == 1 && !strcontains(script, "login registry.example.com")])
    error_message = "Each node pulls the run image, without signing in, before Terraform Enterprise starts."
  }
}

run "database_connection_limit" {
  command = apply
  variables {
    vm_image_id              = "mock-image-id"
    database_max_connections = 315
  }
  assert {
    condition     = jsondecode(ibm_database.tfe.configuration) == { max_connections = 315 }
    error_message = "The connection limit given is set on the PostgreSQL deployment."
  }
}

run "database_connection_limit_is_the_service_default_unless_given" {
  command = apply
  variables { vm_image_id = "mock-image-id" }
  assert {
    condition     = ibm_database.tfe.configuration == null
    error_message = "Without a limit the deployment's configuration is left to the service."
  }
}
