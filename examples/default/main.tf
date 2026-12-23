# Copyright IBM Corp. 2026
# SPDX-License-Identifier: MPL-2.0

module "tfe" {
  source = "../.."

  friendly_name_prefix               = var.friendly_name_prefix
  resource_group_id                  = var.resource_group_id
  resource_tags                      = var.resource_tags
  vpc_id                             = var.vpc_id
  tfe_subnet_ids                     = var.tfe_subnet_ids
  lb_subnet_ids                      = var.lb_subnet_ids
  vm_ssh_key_ids                     = var.vm_ssh_key_ids
  vm_volume_encryption_key_crn       = var.vm_volume_encryption_key_crn
  sm_tfe_license_crn                 = var.sm_tfe_license_crn
  sm_tfe_encryption_password_crn     = var.sm_tfe_encryption_password_crn
  sm_tfe_database_admin_password_crn = var.sm_tfe_database_admin_password_crn
  sm_tfe_database_user_password_crn  = var.sm_tfe_database_user_password_crn
  sm_tfe_redis_password_crn          = var.sm_tfe_redis_password_crn
  sm_tfe_tls_crn                     = var.sm_tfe_tls_crn
  sm_tfe_secret_group_id             = var.sm_tfe_secret_group_id
  cloud_logs_instance_crn            = var.cloud_logs_instance_crn
  cos_instance_crn                   = var.cos_instance_crn
  key_protect_instance_guid          = var.key_protect_instance_guid
  tfe_fqdn                           = var.tfe_fqdn
  tfe_security_group_id              = var.tfe_security_group_id
  lb_security_group_id               = var.lb_security_group_id
  cidr_allow_ingress_vm_ssh          = var.cidr_allow_ingress_vm_ssh
  sg_allow_ingress_vm_ssh            = var.sg_allow_ingress_vm_ssh
  cidr_allow_ingress_tfe_443         = var.cidr_allow_ingress_tfe_443
  sg_allow_ingress_tfe_443           = var.sg_allow_ingress_tfe_443
  dns_services_instance_guid         = var.dns_services_instance_guid
  dns_zone_id                        = var.dns_zone_id
  cis_instance_crn                   = var.cis_instance_crn
  cis_domain_id                      = var.cis_domain_id
}
