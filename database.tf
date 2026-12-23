# Copyright IBM Corp. 2026
# SPDX-License-Identifier: MPL-2.0

resource "ibm_database" "tfe" {
  name              = "${var.friendly_name_prefix}-tfe-postgresql"
  service           = "databases-for-postgresql"
  plan              = var.database_plan
  location          = local.region
  version           = var.tfe_database_version
  resource_group_id = var.resource_group_id
  service_endpoints = "private"
  adminpassword     = data.ibm_sm_arbitrary_secret.database_admin_password.payload

  group {
    group_id = "member"
    host_flavor {
      id = var.database_host_flavor
    }
  }

  users {
    name     = var.tfe_database_user
    password = data.ibm_sm_arbitrary_secret.database_user_password.payload
  }

  dynamic "allowlist" {
    for_each = data.ibm_is_vpc.this.cse_source_addresses
    content {
      address     = "${allowlist.value.address}/32"
      description = "${var.friendly_name_prefix} VPC ${allowlist.value.zone_name}"
    }
  }

  tags = var.resource_tags
  timeouts {
    create = "90m"
    update = "60m"
  }
}
