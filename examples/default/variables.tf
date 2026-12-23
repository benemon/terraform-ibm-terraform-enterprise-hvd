# Copyright IBM Corp. 2026
# SPDX-License-Identifier: MPL-2.0

variable "region" { type = string }
variable "friendly_name_prefix" { type = string }
variable "resource_group_id" { type = string }
variable "resource_tags" {
  type    = list(string)
  default = []
}
variable "vpc_id" { type = string }
variable "tfe_subnet_ids" { type = list(string) }
variable "lb_subnet_ids" { type = list(string) }
variable "vm_ssh_key_ids" {
  type    = list(string)
  default = []
}
variable "vm_volume_encryption_key_crn" {
  type    = string
  default = null
}
variable "sm_tfe_license_crn" { type = string }
variable "sm_tfe_encryption_password_crn" { type = string }
variable "sm_tfe_database_admin_password_crn" { type = string }
variable "sm_tfe_database_user_password_crn" { type = string }
variable "sm_tfe_redis_password_crn" { type = string }
variable "sm_tfe_tls_crn" { type = string }
variable "sm_tfe_secret_group_id" { type = string }
variable "cloud_logs_instance_crn" { type = string }
variable "cos_instance_crn" { type = string }
variable "key_protect_instance_guid" { type = string }
variable "tfe_fqdn" { type = string }
variable "tfe_security_group_id" {
  type    = string
  default = null
}
variable "lb_security_group_id" {
  type    = string
  default = null
}
variable "cidr_allow_ingress_vm_ssh" {
  type    = list(string)
  default = []
}
variable "sg_allow_ingress_vm_ssh" {
  type    = list(string)
  default = []
}
variable "cidr_allow_ingress_tfe_443" {
  type    = list(string)
  default = []
}
variable "sg_allow_ingress_tfe_443" {
  type    = list(string)
  default = []
}
variable "dns_services_instance_guid" {
  type    = string
  default = null
}
variable "dns_zone_id" {
  type    = string
  default = null
}
variable "cis_instance_crn" {
  type    = string
  default = null
}
variable "cis_domain_id" {
  type    = string
  default = null
}
