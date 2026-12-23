# Copyright IBM Corp. 2026
# SPDX-License-Identifier: MPL-2.0

resource "ibm_is_security_group" "tfe" {
  count = var.tfe_security_group_id == null ? 1 : 0

  name           = "${var.friendly_name_prefix}-tfe"
  vpc            = var.vpc_id
  resource_group = var.resource_group_id
  tags           = var.resource_tags
}

resource "ibm_is_security_group" "lb" {
  count = var.lb_security_group_id == null ? 1 : 0

  name           = "${var.friendly_name_prefix}-tfe-lb"
  vpc            = var.vpc_id
  resource_group = var.resource_group_id
  tags           = var.resource_tags
}

resource "ibm_is_security_group_rule" "lb_ingress_443_cidr" {
  count = length(var.cidr_allow_ingress_tfe_443)

  group     = local.lb_security_group_id
  direction = "inbound"
  remote    = var.cidr_allow_ingress_tfe_443[count.index]
  tcp {
    port_min = 443
    port_max = 443
  }
}

resource "ibm_is_security_group_rule" "lb_ingress_443_sg" {
  count = length(var.sg_allow_ingress_tfe_443)

  group     = local.lb_security_group_id
  direction = "inbound"
  remote    = var.sg_allow_ingress_tfe_443[count.index]
  tcp {
    port_min = 443
    port_max = 443
  }
}

resource "ibm_is_security_group_rule" "lb_egress_all" {
  group     = local.lb_security_group_id
  direction = "outbound"
  remote    = "0.0.0.0/0"
}

resource "ibm_is_security_group_rule" "tfe_ingress_lb" {
  group     = local.tfe_security_group_id
  direction = "inbound"
  remote    = local.lb_security_group_id
  tcp {
    port_min = 443
    port_max = 443
  }
}

resource "ibm_is_security_group_rule" "tfe_ingress_cluster" {
  count = var.tfe_operational_mode == "active-active" ? 1 : 0

  group     = local.tfe_security_group_id
  direction = "inbound"
  remote    = local.tfe_security_group_id
  tcp {
    port_min = 8201
    port_max = 8201
  }
}

resource "ibm_is_security_group_rule" "tfe_ingress_ssh_cidr" {
  count = length(var.cidr_allow_ingress_vm_ssh)

  group     = local.tfe_security_group_id
  direction = "inbound"
  remote    = var.cidr_allow_ingress_vm_ssh[count.index]
  tcp {
    port_min = 22
    port_max = 22
  }
}

resource "ibm_is_security_group_rule" "tfe_ingress_ssh_sg" {
  count = length(var.sg_allow_ingress_vm_ssh)

  group     = local.tfe_security_group_id
  direction = "inbound"
  remote    = var.sg_allow_ingress_vm_ssh[count.index]
  tcp {
    port_min = 22
    port_max = 22
  }
}

resource "ibm_is_security_group_rule" "tfe_egress_all" {
  group     = local.tfe_security_group_id
  direction = "outbound"
  remote    = "0.0.0.0/0"
}
