# Deployment customizations

## DNS and load balancer

Set `tfe_fqdn` to the name clients use. Create a private DNS Services record with `create_tfe_dns_record`, or a public Cloud Internet Services record with `create_tfe_public_dns_record`. The record points to the load balancer. Use a private load balancer for VPC access; set `lb_is_internal = false` for public access. For a proxied CIS record, allow only the CIS edge address ranges in `cidr_allow_ingress_tfe_443` and use a certificate trusted by the edge.

The module uses supplied security group IDs when present. Otherwise it creates the `tfe` and `tfe-lb` groups. It adds ingress for HTTPS, SSH and, in active-active mode, the TFE cluster port. SSH accepts keys only.

## Operating modes

`active-active` creates a private Redis deployment and opens TCP 8201 between TFE nodes. `external` uses one node and creates no Redis deployment.

## Logs

Every node sends `/var/log/tfe-cloud-init.log` and `/var/log/terraform-enterprise/*.log` to the IBM Cloud Logs instance. The agent is installed during bootstrap before the TFE image is pulled.
