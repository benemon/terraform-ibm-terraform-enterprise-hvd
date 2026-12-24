# Copyright IBM Corp. 2026
# SPDX-License-Identifier: MPL-2.0

output "tfe_url" {
  description = "URL of the TFE application."
  value       = "https://${var.tfe_fqdn}"
}

output "tfe_create_initial_admin_user_url" {
  description = "URL to create the initial TFE admin user."
  value       = "https://${var.tfe_fqdn}/admin/account/new?token=<IACT_TOKEN>"
}

output "tfe_security_group_id" {
  description = "ID of the TFE nodes' security group."
  value       = local.tfe_security_group_id
}

output "lb_dns_name" {
  description = "DNS name of the TFE load balancer."
  value       = ibm_is_lb.tfe.hostname
}

output "tfe_database_host" {
  description = "Private PostgreSQL endpoint TFE connects to."
  value       = "${data.ibm_database_connection.tfe.postgres[0].hosts[0].hostname}:${data.ibm_database_connection.tfe.postgres[0].hosts[0].port}"
}

output "tfe_object_storage_bucket_name" {
  description = "Name of the TFE Cloud Object Storage bucket."
  value       = ibm_cos_bucket.tfe.bucket_name
}

output "tfe_admin_console_url_pattern" {
  value       = !var.tfe_admin_console_disabled ? "https://${var.tfe_fqdn}:${var.tfe_admin_https_port}" : null
  description = "URL pattern to access the TFE Admin Console. Only applicable if `tfe_admin_console_disabled` is set to false."
}
