# Copyright IBM Corp. 2026
# SPDX-License-Identifier: MPL-2.0

locals {
  tfe_security_group_id = var.tfe_security_group_id != null ? var.tfe_security_group_id : ibm_is_security_group.tfe[0].id
  lb_security_group_id  = var.lb_security_group_id != null ? var.lb_security_group_id : ibm_is_security_group.lb[0].id
}
