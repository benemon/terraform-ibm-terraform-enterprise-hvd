# Copyright IBM Corp. 2026
# SPDX-License-Identifier: MPL-2.0

output "tfe_url" { value = module.tfe.tfe_url }
output "tfe_create_initial_admin_user_url" { value = module.tfe.tfe_create_initial_admin_user_url }
output "tfe_security_group_id" { value = module.tfe.tfe_security_group_id }
output "lb_dns_name" { value = module.tfe.lb_dns_name }
output "tfe_database_host" { value = module.tfe.tfe_database_host }
output "tfe_object_storage_bucket_name" { value = module.tfe.tfe_object_storage_bucket_name }
