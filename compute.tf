# Copyright IBM Corp. 2026
# SPDX-License-Identifier: MPL-2.0

#------------------------------------------------------------------------------
# User data (cloud-init) script arguments
#------------------------------------------------------------------------------
locals {
  user_data_template = var.custom_tfe_startup_script_template != null ? "${path.cwd}/templates/${var.custom_tfe_startup_script_template}" : "${path.module}/templates/tfe_user_data.sh.tpl"

  user_data_args = {
    # Bootstrap
    friendly_name_prefix     = var.friendly_name_prefix
    node_api_key             = ibm_iam_service_api_key.node.apikey
    sm_region                = local.sm_region
    sm_instance_guid         = local.sm_instance_guid
    sm_secret_ids            = local.sm_secret_ids
    cloud_logs_ingress_host  = local.cloud_logs_ingress_host
    cloud_logs_agent_version = var.cloud_logs_agent_version
    tfe_image_repository_url = var.tfe_image_repository_url
    tfe_image_name           = var.tfe_image_name
    tfe_image_tag            = var.tfe_image_tag
    container_runtime        = var.container_runtime
    docker_version           = var.docker_version

    # https://developer.hashicorp.com/terraform/enterprise/deploy/reference/configuration
    # Application settings
    tfe_hostname                  = var.tfe_fqdn
    tfe_operational_mode          = var.tfe_operational_mode
    tfe_capacity_concurrency      = var.tfe_capacity_concurrency
    tfe_capacity_cpu              = var.tfe_capacity_cpu
    tfe_capacity_memory           = var.tfe_capacity_memory
    tfe_license_reporting_opt_out = var.tfe_license_reporting_opt_out
    tfe_usage_reporting_opt_out   = var.tfe_usage_reporting_opt_out
    tfe_run_pipeline_driver       = "docker"
    tfe_run_pipeline_image        = var.tfe_run_pipeline_image == null ? "" : var.tfe_run_pipeline_image
    tfe_backup_restore_token      = ""
    tfe_http_port                 = var.tfe_http_port
    tfe_https_port                = var.tfe_https_port

    # Database settings
    tfe_database_hostname   = data.ibm_database_connection.tfe.postgres[0].hosts[0].hostname
    tfe_database_port       = data.ibm_database_connection.tfe.postgres[0].hosts[0].port
    tfe_database_host       = "${data.ibm_database_connection.tfe.postgres[0].hosts[0].hostname}:${data.ibm_database_connection.tfe.postgres[0].hosts[0].port}"
    tfe_database_name       = data.ibm_database_connection.tfe.postgres[0].database
    tfe_database_user       = var.tfe_database_user
    tfe_database_parameters = var.tfe_database_parameters
    tfe_database_ca_base64  = data.ibm_database_connection.tfe.postgres[0].certificate[0].certificate_base64

    # Object storage settings
    tfe_object_storage_type        = "s3"
    tfe_object_storage_s3_bucket   = ibm_cos_bucket.tfe.bucket_name
    tfe_object_storage_s3_region   = local.region
    tfe_object_storage_s3_endpoint = "https://s3.direct.${local.region}.cloud-object-storage.appdomain.cloud"

    # Redis settings
    tfe_redis_host      = var.tfe_operational_mode == "active-active" ? "${data.ibm_database_connection.redis[0].rediss[0].hosts[0].hostname}:${data.ibm_database_connection.redis[0].rediss[0].hosts[0].port}" : ""
    tfe_redis_user      = "admin"
    tfe_redis_use_auth  = var.tfe_operational_mode == "active-active"
    tfe_redis_use_tls   = var.tfe_operational_mode == "active-active"
    tfe_redis_ca_base64 = var.tfe_operational_mode == "active-active" ? data.ibm_database_connection.redis[0].rediss[0].certificate[0].certificate_base64 : ""

    # TLS settings
    tfe_tls_cert_file      = "/etc/ssl/private/terraform-enterprise/cert.pem"
    tfe_tls_key_file       = "/etc/ssl/private/terraform-enterprise/key.pem"
    tfe_tls_ca_bundle_file = "/etc/ssl/private/terraform-enterprise/bundle.pem"
    tfe_tls_enforce        = var.tfe_tls_enforce
    tfe_tls_ciphers        = "" # Leave blank to use the default ciphers
    tfe_tls_version        = "" # Leave blank to use both TLS v1.2 and TLS v1.3

    # Docker driver settings
    tfe_run_pipeline_docker_network = var.tfe_run_pipeline_docker_network == null ? "" : var.tfe_run_pipeline_docker_network
    tfe_hairpin_addressing          = var.tfe_hairpin_addressing

    # Initial admin creation token settings
    tfe_iact_token           = "" # TFE generates one; a given one would be a second credential in user data
    tfe_iact_subnets         = var.tfe_iact_subnets == null ? "" : var.tfe_iact_subnets
    tfe_iact_time_limit      = var.tfe_iact_time_limit
    tfe_iact_trusted_proxies = var.tfe_iact_trusted_proxies == null ? "" : var.tfe_iact_trusted_proxies

    # Network settings
    tfe_ipv6_enabled = var.tfe_ipv6_enabled

    # Admin Console settings
    tfe_admin_https_port       = var.tfe_admin_https_port
    tfe_admin_console_disabled = var.tfe_admin_console_disabled
  }

  # Each instance is told its own reserved address: the metadata service is off.
  user_data_rendered = [
    for address in ibm_is_subnet_reserved_ip.tfe[*].address :
    templatefile(local.user_data_template, merge(local.user_data_args, { vm_private_ip = address }))
  ]
}

#------------------------------------------------------------------------------
# Instances
#------------------------------------------------------------------------------
resource "ibm_is_subnet_reserved_ip" "tfe" {
  count = var.instance_count

  subnet = var.tfe_subnet_ids[count.index % length(var.tfe_subnet_ids)]
  name   = "${var.friendly_name_prefix}-tfe-${count.index}"
}

resource "ibm_is_instance" "tfe" {
  count = var.instance_count

  name           = "${var.friendly_name_prefix}-tfe-${count.index}"
  image          = local.vm_image_id
  profile        = var.vm_profile
  vpc            = var.vpc_id
  zone           = data.ibm_is_subnet.tfe[count.index % length(var.tfe_subnet_ids)].zone
  keys           = var.vm_ssh_key_ids
  resource_group = var.resource_group_id
  tags           = var.resource_tags
  user_data      = local.user_data_rendered[count.index]

  boot_volume {
    encryption = var.vm_volume_encryption_key_crn
    profile    = var.vm_boot_volume_profile
    size       = var.vm_boot_volume_size
  }

  primary_network_interface {
    subnet          = var.tfe_subnet_ids[count.index % length(var.tfe_subnet_ids)]
    security_groups = [local.tfe_security_group_id]

    primary_ip {
      reserved_ip = ibm_is_subnet_reserved_ip.tfe[count.index].reserved_ip
    }
  }

  metadata_service {
    enabled = false
  }

  lifecycle {
    ignore_changes = [user_data, image]
  }

  depends_on = [
    ibm_iam_service_policy.node_secrets,
    ibm_iam_service_policy.node_logs,
    ibm_is_security_group_rule.tfe_egress_all,
  ]
}
