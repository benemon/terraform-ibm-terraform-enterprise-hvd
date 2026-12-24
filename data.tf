# Copyright IBM Corp. 2026
# SPDX-License-Identifier: MPL-2.0

data "ibm_is_vpc" "this" {
  identifier = var.vpc_id
}

data "ibm_is_subnet" "tfe" {
  count = length(var.tfe_subnet_ids)

  identifier = var.tfe_subnet_ids[count.index]
}

data "ibm_is_images" "stock" {
  count = var.vm_image_id == null ? 1 : 0

  visibility = "public"
  status     = "available"
}

locals {
  # eu-gb-1 is a zone of the region eu-gb.
  region = regex("^(.+)-[0-9]+$", data.ibm_is_subnet.tfe[0].zone)[0]

  # The base image of each distribution, e.g. red-10-amd64, not the SAP or AI variants. TFE is supported on
  # Ubuntu up to 24.04.
  vm_image_os_pattern = var.vm_os_distro == "rhel" ? "^red-[0-9]+-amd64$" : "^ubuntu-24-04-amd64$"
  # Stock image names end in version and build numbers, e.g. ibm-redhat-10-2-minimal-amd64-4. The numbers are
  # zero-padded so that the newest image of the newest release sorts last.
  stock_images = var.vm_image_id == null ? {
    for image in data.ibm_is_images.stock[0].images :
    join("-", [for number in regexall("[0-9]+", image.name) : format("%05d", tonumber(number))]) => image.id
    if can(regex(local.vm_image_os_pattern, image.os))
  } : {}
  vm_image_id = var.vm_image_id != null ? var.vm_image_id : local.stock_images[reverse(sort(keys(local.stock_images)))[0]]

  # crn:v1:bluemix:public:secrets-manager:<region>:a/<account>:<instance guid>:secret:<secret id>
  sm_license       = split(":", var.sm_tfe_license_crn)
  sm_region        = local.sm_license[5]
  sm_instance_guid = local.sm_license[7]
  sm_secret_ids = {
    license                 = local.sm_license[9]
    encryption_password     = split(":", var.sm_tfe_encryption_password_crn)[9]
    database_admin_password = split(":", var.sm_tfe_database_admin_password_crn)[9]
    database_user_password  = split(":", var.sm_tfe_database_user_password_crn)[9]
    redis_password          = var.sm_tfe_redis_password_crn == null ? "" : split(":", var.sm_tfe_redis_password_crn)[9]
    tls                     = split(":", var.sm_tfe_tls_crn)[9]
    hmac                    = ibm_sm_arbitrary_secret.cos_hmac_key.secret_id
  }

  # crn:v1:bluemix:public:logs:<region>:a/<account>:<instance guid>::
  cloud_logs               = split(":", var.cloud_logs_instance_crn)
  cloud_logs_instance_guid = local.cloud_logs[7]
  # The private ingestion endpoint, reached from a VPC over the service endpoint network on port 3443.
  cloud_logs_ingress_host = "${local.cloud_logs_instance_guid}.ingress.private.${local.cloud_logs[5]}.logs.cloud.ibm.com"
}

data "ibm_sm_arbitrary_secret" "database_admin_password" {
  region      = local.sm_region
  instance_id = local.sm_instance_guid
  secret_id   = local.sm_secret_ids.database_admin_password
}

data "ibm_sm_arbitrary_secret" "database_user_password" {
  region      = local.sm_region
  instance_id = local.sm_instance_guid
  secret_id   = local.sm_secret_ids.database_user_password
}

data "ibm_sm_arbitrary_secret" "redis_password" {
  count = var.tfe_operational_mode == "active-active" ? 1 : 0

  region      = local.sm_region
  instance_id = local.sm_instance_guid
  secret_id   = local.sm_secret_ids.redis_password
}

data "ibm_database_connection" "tfe" {
  deployment_id = ibm_database.tfe.id
  endpoint_type = "private"
  user_id       = "admin"
  user_type     = "database"
}

data "ibm_database_connection" "redis" {
  count = var.tfe_operational_mode == "active-active" ? 1 : 0

  deployment_id = ibm_database.redis[0].id
  endpoint_type = "private"
  user_id       = "admin"
  user_type     = "database"
}
