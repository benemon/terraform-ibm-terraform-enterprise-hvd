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
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : strcontains(script, "TFE_REDIS_USER=admin") && strcontains(script, "TFE_OBJECT_STORAGE_S3_USE_INSTANCE_PROFILE=false") && strcontains(script, "TFE_DATABASE_PARAMETERS=%s") && strcontains(script, "TFE_DATABASE_HOST=%s:%s") && strcontains(script, "sslmode=require") && strcontains(script, "s3.direct.eu-gb.cloud-object-storage.appdomain.cloud") && strcontains(script, "terraform-enterprise:2.1.2") && strcontains(script, "/api/v1/health/readiness") && strcontains(script, "Path              $LOGFILE,$CONTAINER_LOG_GLOB") && strcontains(script, "LogDriver=k8s-file") && startswith(script, "#! /bin/bash")])
    error_message = "The rendered startup script contains the IBM service settings and the readiness endpoint."
  }
  assert {
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : strcontains(script, "create extension if not exists hstore;") && strcontains(script, "create extension if not exists \"uuid-ossp\";") && strcontains(script, "create extension if not exists citext;") && strcontains(script, "pg_advisory_xact_lock") && strcontains(script, "sslmode=verify-full")])
    error_message = "The startup script installs PostgreSQL extensions under TLS verification."
  }
  assert {
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : strcontains(script, "TFE certificate refresh failed") && strcontains(script, "openssl pkey")])
    error_message = "The certificate refresh reports failure and verifies its public key against the private key."
  }

  assert {
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : length(regexall("mock-node-api-key", script)) == 1 && !strcontains(script, "MockDatabasePassword01") && !strcontains(script, "mock-hmac-secret")])
    error_message = "Only the node API key is embedded in user data; service passwords and HMAC keys are read by the node."
  }
}

run "external_mode_omits_redis_and_cluster_port" {
  command = apply
  variables {
    vm_image_id          = "mock-image-id"
    tfe_operational_mode = "external"
  }
  assert {
    condition     = length(ibm_database.redis) == 0 && length(ibm_is_security_group_rule.tfe_ingress_cluster) == 0 && alltrue([for script in nonsensitive(local.user_data_rendered) : !strcontains(script, "TFE_REDIS_USER") && !strcontains(script, "containerPort: 8201")])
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
    condition     = ibm_cos_bucket.tfe.kms_key_crn == ibm_kms_key.tfe_cos.crn && ibm_iam_service_policy.cos_writer.resources[0].resource_type == "bucket" && contains(ibm_iam_service_policy.cos_writer.roles, "Writer")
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
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : strcontains(script, "\n  systemctl start tfe.service\n") && !strcontains(script, "systemctl enable --now tfe.service")])
    error_message = "A Quadlet unit is generated: it is started, not enabled."
  }
  assert {
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : strcontains(script, "chmod 0750 \"$TLS_DIR\"\n  chmod 0640 \"$TLS_DIR\"/*.pem") && !strcontains(script, "chmod 0600 \"$TLS_DIR\"/*.pem")])
    error_message = "The container's user, in group root, must be able to read the certificate files."
  }
  assert {
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : strcontains(script, "    - mountPath: \"/run\"\n      name: \"run\"\n    - mountPath: \"/tmp\"\n      name: \"tmp\"")])
    error_message = "TFE needs /run and /tmp writable on its read-only root filesystem."
  }
  assert {
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : length(regexall("\n  remove_secret_copies\n", script)) == 2 && strcontains(script, "\"$TFE_DIR/license.hclic\" \"$TFE_DIR/encryption-password\"")])
    error_message = "Secret copies are removed after a successful start and after a failed one."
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
    condition     = alltrue([for script in nonsensitive(local.user_data_rendered) : strcontains(script, "\n  systemctl enable --now tfe.service\n") && strcontains(script, "mkdir -p /run/sshd\n  sshd -t\n") && strcontains(script, "CONTAINER_LOG_GLOB='/var/lib/docker/containers/*/*-json.log'") && strcontains(script, "docker compose -f /etc/tfe/compose.yaml up -d")])
    error_message = "The Docker path enables its unit, checks sshd after creating its directory, and reads Docker's log files."
  }
}
