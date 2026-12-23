# Terraform Enterprise HVD on IBM Cloud VPC

Terraform module that deploys Terraform Enterprise on IBM Cloud VPC instances and uses IBM Cloud managed services for PostgreSQL, Redis, object storage, secrets, logs, key management and DNS.

## Prerequisites

The [terraform-ibm-prereqs](https://github.com/IBM/terraform-ibm-prereqs) module supplies the VPC, subnets, service instances, security groups, secret group, generated secrets and `tfe.auto.tfvars`. Run the generated vars file from this module's root directory.

## Usage

```hcl
module "tfe" {
  source = "./terraform-ibm-terraform-enterprise-hvd"
}
```

See [examples/default](examples/default) for a complete configuration. Review [deployment customizations](docs/deployment-customizations.md), [certificate rotation](docs/certificate-rotation.md), [version upgrades](docs/version-upgrades.md) and [first admin user](docs/first-admin-user.md).

## Inputs

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9 |
| <a name="requirement_ibm"></a> [ibm](#requirement\_ibm) | >= 2.12.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_ibm"></a> [ibm](#provider\_ibm) | >= 2.12.0 |

## Resources

| Name | Type |
| ---- | ---- |
| [ibm_cis_dns_record.tfe](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/cis_dns_record) | resource |
| [ibm_cos_bucket.tfe](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/cos_bucket) | resource |
| [ibm_database.redis](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/database) | resource |
| [ibm_database.tfe](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/database) | resource |
| [ibm_dns_resource_record.tfe](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/dns_resource_record) | resource |
| [ibm_iam_service_api_key.node](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/iam_service_api_key) | resource |
| [ibm_iam_service_id.cos_writer](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/iam_service_id) | resource |
| [ibm_iam_service_id.node](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/iam_service_id) | resource |
| [ibm_iam_service_policy.cos_writer](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/iam_service_policy) | resource |
| [ibm_iam_service_policy.node_logs](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/iam_service_policy) | resource |
| [ibm_iam_service_policy.node_secrets](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/iam_service_policy) | resource |
| [ibm_is_instance.tfe](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_instance) | resource |
| [ibm_is_lb.tfe](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_lb) | resource |
| [ibm_is_lb_listener.tfe](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_lb_listener) | resource |
| [ibm_is_lb_pool.tfe](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_lb_pool) | resource |
| [ibm_is_lb_pool_member.tfe](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_lb_pool_member) | resource |
| [ibm_is_security_group.lb](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_security_group) | resource |
| [ibm_is_security_group.tfe](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_security_group) | resource |
| [ibm_is_security_group_rule.lb_egress_all](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_security_group_rule) | resource |
| [ibm_is_security_group_rule.lb_ingress_443_cidr](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_security_group_rule) | resource |
| [ibm_is_security_group_rule.lb_ingress_443_sg](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_security_group_rule) | resource |
| [ibm_is_security_group_rule.tfe_egress_all](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_security_group_rule) | resource |
| [ibm_is_security_group_rule.tfe_ingress_cluster](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_security_group_rule) | resource |
| [ibm_is_security_group_rule.tfe_ingress_lb](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_security_group_rule) | resource |
| [ibm_is_security_group_rule.tfe_ingress_ssh_cidr](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_security_group_rule) | resource |
| [ibm_is_security_group_rule.tfe_ingress_ssh_sg](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_security_group_rule) | resource |
| [ibm_is_subnet_reserved_ip.tfe](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_subnet_reserved_ip) | resource |
| [ibm_kms_key.tfe_cos](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/kms_key) | resource |
| [ibm_resource_key.cos_writer](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/resource_key) | resource |
| [ibm_sm_arbitrary_secret.cos_hmac_key](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/sm_arbitrary_secret) | resource |
| [ibm_database_connection.redis](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/data-sources/database_connection) | data source |
| [ibm_database_connection.tfe](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/data-sources/database_connection) | data source |
| [ibm_is_images.stock](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/data-sources/is_images) | data source |
| [ibm_is_subnet.tfe](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/data-sources/is_subnet) | data source |
| [ibm_is_vpc.this](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/data-sources/is_vpc) | data source |
| [ibm_sm_arbitrary_secret.database_admin_password](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/data-sources/sm_arbitrary_secret) | data source |
| [ibm_sm_arbitrary_secret.database_user_password](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/data-sources/sm_arbitrary_secret) | data source |
| [ibm_sm_arbitrary_secret.redis_password](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/data-sources/sm_arbitrary_secret) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_cloud_logs_instance_crn"></a> [cloud\_logs\_instance\_crn](#input\_cloud\_logs\_instance\_crn) | CRN of the IBM Cloud Logs instance for TFE node logs. | `string` | n/a | yes |
| <a name="input_cos_instance_crn"></a> [cos\_instance\_crn](#input\_cos\_instance\_crn) | CRN of the shared Cloud Object Storage instance. | `string` | n/a | yes |
| <a name="input_friendly_name_prefix"></a> [friendly\_name\_prefix](#input\_friendly\_name\_prefix) | Friendly name prefix used for IBM Cloud resources. | `string` | n/a | yes |
| <a name="input_key_protect_instance_guid"></a> [key\_protect\_instance\_guid](#input\_key\_protect\_instance\_guid) | GUID of the Key Protect instance for the TFE bucket key. | `string` | n/a | yes |
| <a name="input_lb_subnet_ids"></a> [lb\_subnet\_ids](#input\_lb\_subnet\_ids) | Subnet IDs for the load balancer. | `list(string)` | n/a | yes |
| <a name="input_resource_group_id"></a> [resource\_group\_id](#input\_resource\_group\_id) | ID of the resource group to create resources in. | `string` | n/a | yes |
| <a name="input_sm_tfe_database_admin_password_crn"></a> [sm\_tfe\_database\_admin\_password\_crn](#input\_sm\_tfe\_database\_admin\_password\_crn) | CRN of the Secrets Manager secret holding the PostgreSQL admin password. | `string` | n/a | yes |
| <a name="input_sm_tfe_database_user_password_crn"></a> [sm\_tfe\_database\_user\_password\_crn](#input\_sm\_tfe\_database\_user\_password\_crn) | CRN of the Secrets Manager secret holding the TFE database user's password. | `string` | n/a | yes |
| <a name="input_sm_tfe_encryption_password_crn"></a> [sm\_tfe\_encryption\_password\_crn](#input\_sm\_tfe\_encryption\_password\_crn) | CRN of the Secrets Manager secret holding the TFE encryption password. | `string` | n/a | yes |
| <a name="input_sm_tfe_license_crn"></a> [sm\_tfe\_license\_crn](#input\_sm\_tfe\_license\_crn) | CRN of the Secrets Manager secret holding the TFE license. | `string` | n/a | yes |
| <a name="input_sm_tfe_redis_password_crn"></a> [sm\_tfe\_redis\_password\_crn](#input\_sm\_tfe\_redis\_password\_crn) | CRN of the Secrets Manager secret holding the Redis admin password. | `string` | n/a | yes |
| <a name="input_sm_tfe_secret_group_id"></a> [sm\_tfe\_secret\_group\_id](#input\_sm\_tfe\_secret\_group\_id) | ID of the Secrets Manager group holding TFE secrets. | `string` | n/a | yes |
| <a name="input_sm_tfe_tls_crn"></a> [sm\_tfe\_tls\_crn](#input\_sm\_tfe\_tls\_crn) | CRN of the Secrets Manager certificate secret for TFE TLS. | `string` | n/a | yes |
| <a name="input_tfe_fqdn"></a> [tfe\_fqdn](#input\_tfe\_fqdn) | Fully qualified domain name clients use for TFE. | `string` | n/a | yes |
| <a name="input_tfe_subnet_ids"></a> [tfe\_subnet\_ids](#input\_tfe\_subnet\_ids) | Subnet IDs for TFE nodes. | `list(string)` | n/a | yes |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | ID of the VPC for TFE nodes and the load balancer. | `string` | n/a | yes |
| <a name="input_cidr_allow_ingress_tfe_443"></a> [cidr\_allow\_ingress\_tfe\_443](#input\_cidr\_allow\_ingress\_tfe\_443) | CIDR ranges allowed to reach the load balancer on port 443. | `list(string)` | `[]` | no |
| <a name="input_cidr_allow_ingress_vm_ssh"></a> [cidr\_allow\_ingress\_vm\_ssh](#input\_cidr\_allow\_ingress\_vm\_ssh) | CIDR ranges allowed to SSH to TFE nodes. | `list(string)` | `[]` | no |
| <a name="input_cis_domain_id"></a> [cis\_domain\_id](#input\_cis\_domain\_id) | ID of the Cloud Internet Services domain for the public TFE record. | `string` | `null` | no |
| <a name="input_cis_instance_crn"></a> [cis\_instance\_crn](#input\_cis\_instance\_crn) | CRN of the Cloud Internet Services instance for the public TFE record. | `string` | `null` | no |
| <a name="input_cloud_logs_agent_version"></a> [cloud\_logs\_agent\_version](#input\_cloud\_logs\_agent\_version) | Version of the IBM Cloud Logs agent to install. | `string` | `"1.9.2"` | no |
| <a name="input_container_runtime"></a> [container\_runtime](#input\_container\_runtime) | Container runtime for TFE nodes. | `string` | `"podman"` | no |
| <a name="input_cos_bucket_force_delete"></a> [cos\_bucket\_force\_delete](#input\_cos\_bucket\_force\_delete) | Whether to delete the TFE bucket and key when they contain objects or remain in use. | `bool` | `false` | no |
| <a name="input_create_tfe_dns_record"></a> [create\_tfe\_dns\_record](#input\_create\_tfe\_dns\_record) | Whether to create a private DNS Services record for TFE. | `bool` | `false` | no |
| <a name="input_create_tfe_public_dns_record"></a> [create\_tfe\_public\_dns\_record](#input\_create\_tfe\_public\_dns\_record) | Whether to create a Cloud Internet Services record for TFE. | `bool` | `false` | no |
| <a name="input_database_host_flavor"></a> [database\_host\_flavor](#input\_database\_host\_flavor) | Host flavor of the PostgreSQL deployment members. | `string` | `"multitenant"` | no |
| <a name="input_database_plan"></a> [database\_plan](#input\_database\_plan) | Plan of the PostgreSQL deployment. | `string` | `"standard"` | no |
| <a name="input_dns_services_instance_guid"></a> [dns\_services\_instance\_guid](#input\_dns\_services\_instance\_guid) | GUID of the DNS Services instance for the private TFE record. | `string` | `null` | no |
| <a name="input_dns_zone_id"></a> [dns\_zone\_id](#input\_dns\_zone\_id) | ID of the private DNS zone for the TFE record. | `string` | `null` | no |
| <a name="input_instance_count"></a> [instance\_count](#input\_instance\_count) | Number of TFE nodes to create. | `number` | `1` | no |
| <a name="input_lb_is_internal"></a> [lb\_is\_internal](#input\_lb\_is\_internal) | Whether the load balancer is private. | `bool` | `true` | no |
| <a name="input_lb_security_group_id"></a> [lb\_security\_group\_id](#input\_lb\_security\_group\_id) | ID of an existing security group for the load balancer. | `string` | `null` | no |
| <a name="input_redis_host_flavor"></a> [redis\_host\_flavor](#input\_redis\_host\_flavor) | Host flavor of the Redis deployment members. | `string` | `"multitenant"` | no |
| <a name="input_redis_plan"></a> [redis\_plan](#input\_redis\_plan) | Plan of the Redis deployment. | `string` | `"standard"` | no |
| <a name="input_resource_tags"></a> [resource\_tags](#input\_resource\_tags) | List of lowercase tags to assign to IBM Cloud resources. | `list(string)` | `[]` | no |
| <a name="input_sg_allow_ingress_tfe_443"></a> [sg\_allow\_ingress\_tfe\_443](#input\_sg\_allow\_ingress\_tfe\_443) | Security group IDs allowed to reach the load balancer on port 443. | `list(string)` | `[]` | no |
| <a name="input_sg_allow_ingress_vm_ssh"></a> [sg\_allow\_ingress\_vm\_ssh](#input\_sg\_allow\_ingress\_vm\_ssh) | Security group IDs allowed to SSH to TFE nodes. | `list(string)` | `[]` | no |
| <a name="input_tfe_database_parameters"></a> [tfe\_database\_parameters](#input\_tfe\_database\_parameters) | PostgreSQL connection parameters passed to TFE. | `string` | `"sslmode=require"` | no |
| <a name="input_tfe_database_user"></a> [tfe\_database\_user](#input\_tfe\_database\_user) | Database user TFE connects as. | `string` | `"tfeuser"` | no |
| <a name="input_tfe_database_version"></a> [tfe\_database\_version](#input\_tfe\_database\_version) | Major version of the PostgreSQL deployment. | `string` | `"17"` | no |
| <a name="input_tfe_image_tag"></a> [tfe\_image\_tag](#input\_tfe\_image\_tag) | Terraform Enterprise container image tag. | `string` | `"2.1.2"` | no |
| <a name="input_tfe_operational_mode"></a> [tfe\_operational\_mode](#input\_tfe\_operational\_mode) | TFE operational mode. | `string` | `"active-active"` | no |
| <a name="input_tfe_public_dns_record_proxied"></a> [tfe\_public\_dns\_record\_proxied](#input\_tfe\_public\_dns\_record\_proxied) | Whether Cloud Internet Services proxies the public TFE record. | `bool` | `false` | no |
| <a name="input_tfe_redis_version"></a> [tfe\_redis\_version](#input\_tfe\_redis\_version) | Version of the Redis deployment. | `string` | `"8.2"` | no |
| <a name="input_tfe_security_group_id"></a> [tfe\_security\_group\_id](#input\_tfe\_security\_group\_id) | ID of an existing security group for TFE nodes. | `string` | `null` | no |
| <a name="input_vm_boot_volume_profile"></a> [vm\_boot\_volume\_profile](#input\_vm\_boot\_volume\_profile) | Profile for the TFE node boot volume. | `string` | `"general-purpose"` | no |
| <a name="input_vm_boot_volume_size"></a> [vm\_boot\_volume\_size](#input\_vm\_boot\_volume\_size) | Size in GB of the TFE node boot volume. | `number` | `150` | no |
| <a name="input_vm_image_id"></a> [vm\_image\_id](#input\_vm\_image\_id) | Image ID to use instead of the stock image lookup. | `string` | `null` | no |
| <a name="input_vm_os_distro"></a> [vm\_os\_distro](#input\_vm\_os\_distro) | Operating system distribution of TFE nodes. | `string` | `"rhel"` | no |
| <a name="input_vm_profile"></a> [vm\_profile](#input\_vm\_profile) | IBM Cloud instance profile for TFE nodes. | `string` | `"bx2-8x32"` | no |
| <a name="input_vm_ssh_key_ids"></a> [vm\_ssh\_key\_ids](#input\_vm\_ssh\_key\_ids) | SSH key IDs for TFE nodes. | `list(string)` | `[]` | no |
| <a name="input_vm_volume_encryption_key_crn"></a> [vm\_volume\_encryption\_key\_crn](#input\_vm\_volume\_encryption\_key\_crn) | CRN of the Key Protect key for TFE node boot volumes. | `string` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_lb_dns_name"></a> [lb\_dns\_name](#output\_lb\_dns\_name) | DNS name of the TFE load balancer. |
| <a name="output_tfe_create_initial_admin_user_url"></a> [tfe\_create\_initial\_admin\_user\_url](#output\_tfe\_create\_initial\_admin\_user\_url) | URL to create the initial TFE admin user. |
| <a name="output_tfe_database_host"></a> [tfe\_database\_host](#output\_tfe\_database\_host) | Private PostgreSQL endpoint TFE connects to. |
| <a name="output_tfe_object_storage_bucket_name"></a> [tfe\_object\_storage\_bucket\_name](#output\_tfe\_object\_storage\_bucket\_name) | Name of the TFE Cloud Object Storage bucket. |
| <a name="output_tfe_security_group_id"></a> [tfe\_security\_group\_id](#output\_tfe\_security\_group\_id) | ID of the TFE nodes' security group. |
| <a name="output_tfe_url"></a> [tfe\_url](#output\_tfe\_url) | URL of the TFE application. |
<!-- END_TF_DOCS -->
