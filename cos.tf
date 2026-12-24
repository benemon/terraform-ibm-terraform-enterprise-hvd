# Copyright IBM Corp. 2026
# SPDX-License-Identifier: MPL-2.0



#------------------------------------------------------------------------------
# Object storage
#------------------------------------------------------------------------------
resource "ibm_cos_bucket" "tfe" {
  bucket_name          = "${var.friendly_name_prefix}-tfe-${substr(split(":", var.cos_instance_crn)[7], 0, 8)}"
  resource_instance_id = var.cos_instance_crn
  region_location      = local.region
  storage_class        = "standard"
  kms_key_crn          = ibm_kms_key.tfe_cos.crn
  force_delete         = var.cos_bucket_force_delete
}

resource "ibm_iam_service_id" "cos_writer" {
  name        = "${var.friendly_name_prefix}-tfe-cos-writer"
  description = "Identity TFE uses to write to its object storage bucket"
  tags        = var.resource_tags
}

resource "ibm_iam_service_policy" "cos_writer" {
  iam_id = ibm_iam_service_id.cos_writer.iam_id
  roles  = ["Writer"]

  resources {
    service              = "cloud-object-storage"
    resource_instance_id = split(":", var.cos_instance_crn)[7]
    resource_type        = "bucket"
    resource             = ibm_cos_bucket.tfe.bucket_name
  }
}

resource "ibm_resource_key" "cos_writer" {
  name                 = "${var.friendly_name_prefix}-tfe-cos-writer"
  resource_instance_id = var.cos_instance_crn
  # Any other role is granted on the whole instance; access comes from the bucket policy alone.
  role       = "NONE"
  depends_on = [ibm_iam_service_policy.cos_writer]

  parameters = {
    HMAC          = true
    serviceid_crn = ibm_iam_service_id.cos_writer.crn
  }
}

resource "ibm_sm_arbitrary_secret" "cos_hmac_key" {
  instance_id     = local.sm_instance_guid
  region          = local.sm_region
  secret_group_id = var.sm_tfe_secret_group_id
  name            = "${var.friendly_name_prefix}-tfe-cos-hmac"
  description     = "HMAC credentials TFE uses to access its Cloud Object Storage bucket, as JSON."
  payload = jsonencode({
    access_key_id     = ibm_resource_key.cos_writer.credentials["cos_hmac_keys.access_key_id"]
    secret_access_key = ibm_resource_key.cos_writer.credentials["cos_hmac_keys.secret_access_key"]
  })
}
