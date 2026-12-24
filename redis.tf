# Copyright IBM Corp. 2026
# SPDX-License-Identifier: MPL-2.0

# TFE uses Redis only when more than one instance shares its work.
resource "ibm_database" "redis" {
  count = var.tfe_operational_mode == "active-active" ? 1 : 0

  name              = "${var.friendly_name_prefix}-tfe-redis"
  service           = "databases-for-redis"
  plan              = var.redis_plan
  location          = local.region
  version           = var.tfe_redis_version
  resource_group_id = var.resource_group_id
  service_endpoints = "private"
  adminpassword     = data.ibm_sm_arbitrary_secret.redis_password[0].payload

  group {
    group_id = "member"
    host_flavor {
      id = var.redis_host_flavor
    }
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
