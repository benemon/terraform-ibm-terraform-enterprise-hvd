# Copyright IBM Corp. 2026
# SPDX-License-Identifier: MPL-2.0

#------------------------------------------------------------------------------
# Load balancer
#------------------------------------------------------------------------------
resource "ibm_is_lb" "tfe" {
  name            = "${var.friendly_name_prefix}-tfe"
  type            = var.lb_is_internal ? "private" : "public"
  subnets         = var.lb_subnet_ids
  security_groups = [local.lb_security_group_id]
  resource_group  = var.resource_group_id
  tags            = var.resource_tags
}

resource "ibm_is_lb_pool" "tfe" {
  lb                  = ibm_is_lb.tfe.id
  name                = "${var.friendly_name_prefix}-tfe"
  protocol            = "tcp"
  algorithm           = "round_robin"
  health_delay        = 5
  health_retries      = 2
  health_timeout      = 3
  health_type         = "https"
  health_monitor_url  = "/api/v1/health/readiness"
  health_monitor_port = 443
}

resource "ibm_is_lb_listener" "tfe" {
  lb           = ibm_is_lb.tfe.id
  port         = 443
  protocol     = "tcp"
  default_pool = ibm_is_lb_pool.tfe.pool_id
}

resource "ibm_is_lb_pool_member" "tfe" {
  count = var.instance_count

  lb             = ibm_is_lb.tfe.id
  pool           = ibm_is_lb_pool.tfe.pool_id
  port           = 443
  target_address = ibm_is_subnet_reserved_ip.tfe[count.index].address
  timeouts {
    create = "60m"
    delete = "60m"
  }
}

#------------------------------------------------------------------------------
# Admin Console
#------------------------------------------------------------------------------
resource "ibm_is_lb_pool" "admin_console" {
  count = var.tfe_admin_console_disabled ? 0 : 1

  lb                  = ibm_is_lb.tfe.id
  name                = "${var.friendly_name_prefix}-tfe-${var.tfe_admin_https_port}"
  protocol            = "tcp"
  algorithm           = "round_robin"
  health_delay        = 5
  health_retries      = 2
  health_timeout      = 3
  health_type         = "tcp"
  health_monitor_port = var.tfe_admin_https_port
}

resource "ibm_is_lb_listener" "admin_console" {
  count = var.tfe_admin_console_disabled ? 0 : 1

  lb           = ibm_is_lb.tfe.id
  port         = var.tfe_admin_https_port
  protocol     = "tcp"
  default_pool = ibm_is_lb_pool.admin_console[0].pool_id
}

resource "ibm_is_lb_pool_member" "admin_console" {
  count = var.tfe_admin_console_disabled ? 0 : var.instance_count

  lb             = ibm_is_lb.tfe.id
  pool           = ibm_is_lb_pool.admin_console[0].pool_id
  port           = var.tfe_admin_https_port
  target_address = ibm_is_subnet_reserved_ip.tfe[count.index].address

  timeouts {
    create = "60m"
    delete = "60m"
  }
}
