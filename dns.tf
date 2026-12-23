# Copyright IBM Corp. 2026
# SPDX-License-Identifier: MPL-2.0

resource "ibm_dns_resource_record" "tfe" {
  count = var.create_tfe_dns_record ? 1 : 0

  instance_id = var.dns_services_instance_guid
  zone_id     = var.dns_zone_id
  type        = "CNAME"
  name        = var.tfe_fqdn
  rdata       = ibm_is_lb.tfe.hostname
  ttl         = 60
}

resource "ibm_cis_dns_record" "tfe" {
  count = var.create_tfe_public_dns_record ? 1 : 0

  cis_id    = var.cis_instance_crn
  domain_id = var.cis_domain_id
  type      = "CNAME"
  name      = var.tfe_fqdn
  content   = ibm_is_lb.tfe.hostname
  ttl       = var.tfe_public_dns_record_proxied ? 1 : 60
  proxied   = var.tfe_public_dns_record_proxied
}
