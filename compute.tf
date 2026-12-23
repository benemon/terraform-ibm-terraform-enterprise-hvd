# Copyright IBM Corp. 2026
# SPDX-License-Identifier: MPL-2.0

locals {
  user_data_args = {
    friendly_name_prefix     = var.friendly_name_prefix
    node_api_key             = ibm_iam_service_api_key.node.apikey
    sm_region                = local.sm_region
    sm_instance_guid         = local.sm_instance_guid
    sm_secret_ids            = local.sm_secret_ids
    cloud_logs_ingress_host  = local.cloud_logs_ingress_host
    cloud_logs_agent_version = var.cloud_logs_agent_version
    os_distro                = var.vm_os_distro
    container_runtime        = var.container_runtime
    image_tag                = var.tfe_image_tag
    operational_mode         = var.tfe_operational_mode
    hostname                 = var.tfe_fqdn
    database_host            = data.ibm_database_connection.tfe.postgres[0].hosts[0].hostname
    database_port            = data.ibm_database_connection.tfe.postgres[0].hosts[0].port
    database_name            = data.ibm_database_connection.tfe.postgres[0].database
    database_user            = var.tfe_database_user
    tfe_database_parameters  = var.tfe_database_parameters
    database_ca_base64       = data.ibm_database_connection.tfe.postgres[0].certificate[0].certificate_base64
    redis_host               = var.tfe_operational_mode == "active-active" ? data.ibm_database_connection.redis[0].rediss[0].hosts[0].hostname : ""
    redis_port               = var.tfe_operational_mode == "active-active" ? data.ibm_database_connection.redis[0].rediss[0].hosts[0].port : 0
    redis_ca_base64          = var.tfe_operational_mode == "active-active" ? data.ibm_database_connection.redis[0].rediss[0].certificate[0].certificate_base64 : ""
    cos_bucket               = ibm_cos_bucket.tfe.bucket_name
    cos_region               = local.region
    cos_endpoint             = "https://s3.direct.${local.region}.cloud-object-storage.appdomain.cloud"
  }
  user_data_rendered = [
    for address in ibm_is_subnet_reserved_ip.tfe[*].address :
    templatefile("${path.module}/templates/tfe_custom_data.sh.tpl", merge(local.user_data_args, { node_address = address }))
  ]
}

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
