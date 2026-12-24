# Deployment customizations

## DNS and load balancer

Set `tfe_fqdn` to the name clients use. Create a private DNS Services record with `create_tfe_dns_record`, or a public Cloud Internet Services record with `create_tfe_public_dns_record`. The record points to the load balancer. Use a private load balancer for VPC access; set `lb_is_internal = false` for public access. For a proxied CIS record, allow only the CIS edge address ranges in `cidr_allow_ingress_tfe_443` and use a certificate trusted by the edge.

The module uses supplied security group IDs when present. Otherwise it creates the `tfe` and `tfe-lb` groups. It adds ingress for HTTPS, SSH and, in active-active mode, the TFE cluster port. SSH accepts keys only.

## Operating modes

`active-active` creates a private Redis deployment and opens TCP 8201 between TFE nodes. `external` uses one node and creates no Redis deployment.

## Logs

Every instance sends its startup log, `/var/log/tfe-cloud-init.log`, and the TFE container's log to the IBM Cloud Logs instance. The container's log is the file its runtime writes: Docker's `json-file` log, or Podman's `k8s-file` log. The agent is installed before anything that reads a secret, so a failed start is visible without logging in to the instance.

## Destroying

`terraform destroy` refuses a bucket that holds objects, and TFE writes state there from its first run. Set `cos_bucket_force_delete` to `true` and apply before destroying a deployment whose data is no longer wanted.

## Replacing the instances' API key

Each instance is given its API key when it is created and keeps it. After replacing the key (`ibm_iam_service_api_key.node`), replace each instance in turn.
