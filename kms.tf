# Copyright IBM Corp. 2026
# SPDX-License-Identifier: MPL-2.0

# Root key the TFE bucket is encrypted with.
resource "ibm_kms_key" "tfe_cos" {
  instance_id  = var.key_protect_instance_guid
  key_name     = "${var.friendly_name_prefix}-tfe-cos"
  standard_key = false
  force_delete = var.cos_bucket_force_delete
}
