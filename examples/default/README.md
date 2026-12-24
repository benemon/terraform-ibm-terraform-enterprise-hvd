# Default example

Run the prerequisites module first and use the generated `tfe.auto.tfvars` in this directory. The file carries the shared service IDs, TFE security group IDs, secret CRNs and secret group ID. Add `region` and the public or private DNS options if those were not included by your prerequisites configuration.

```shell
terraform init
terraform apply
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9 |
| <a name="requirement_ibm"></a> [ibm](#requirement\_ibm) | >= 2.12.0 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_tfe"></a> [tfe](#module\_tfe) | ../.. | n/a |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_cloud_logs_instance_crn"></a> [cloud\_logs\_instance\_crn](#input\_cloud\_logs\_instance\_crn) | CRN of the IBM Cloud Logs instance for TFE node logs. | `string` | n/a | yes |
| <a name="input_cos_instance_crn"></a> [cos\_instance\_crn](#input\_cos\_instance\_crn) | CRN of the shared Cloud Object Storage instance. | `string` | n/a | yes |
| <a name="input_friendly_name_prefix"></a> [friendly\_name\_prefix](#input\_friendly\_name\_prefix) | Friendly name prefix used for IBM Cloud resources. | `string` | n/a | yes |
| <a name="input_key_protect_instance_guid"></a> [key\_protect\_instance\_guid](#input\_key\_protect\_instance\_guid) | GUID of the Key Protect instance for the TFE bucket key. | `string` | n/a | yes |
| <a name="input_lb_subnet_ids"></a> [lb\_subnet\_ids](#input\_lb\_subnet\_ids) | Subnet IDs for the load balancer. | `list(string)` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | IBM Cloud region to deploy TFE in. | `string` | n/a | yes |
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
| <a name="input_cidr_allow_ingress_tfe_admin_console"></a> [cidr\_allow\_ingress\_tfe\_admin\_console](#input\_cidr\_allow\_ingress\_tfe\_admin\_console) | List of CIDR ranges to allow ingress traffic on the admin console port. Required when `tfe_admin_console_disabled` is `false`. | `list(string)` | `null` | no |
| <a name="input_cidr_allow_ingress_vm_ssh"></a> [cidr\_allow\_ingress\_vm\_ssh](#input\_cidr\_allow\_ingress\_vm\_ssh) | CIDR ranges allowed to SSH to TFE nodes. | `list(string)` | `[]` | no |
| <a name="input_cis_domain_id"></a> [cis\_domain\_id](#input\_cis\_domain\_id) | ID of the Cloud Internet Services domain for the public TFE record. | `string` | `null` | no |
| <a name="input_cis_instance_crn"></a> [cis\_instance\_crn](#input\_cis\_instance\_crn) | CRN of the Cloud Internet Services instance for the public TFE record. | `string` | `null` | no |
| <a name="input_cloud_logs_agent_version"></a> [cloud\_logs\_agent\_version](#input\_cloud\_logs\_agent\_version) | Version of the IBM Cloud Logs agent to install. | `string` | `"1.9.2"` | no |
| <a name="input_container_runtime"></a> [container\_runtime](#input\_container\_runtime) | Container runtime for TFE nodes. | `string` | `"podman"` | no |
| <a name="input_cos_bucket_force_delete"></a> [cos\_bucket\_force\_delete](#input\_cos\_bucket\_force\_delete) | Whether to delete the TFE bucket and key when they contain objects or remain in use. | `bool` | `false` | no |
| <a name="input_create_tfe_dns_record"></a> [create\_tfe\_dns\_record](#input\_create\_tfe\_dns\_record) | Whether to create a private DNS Services record for TFE. | `bool` | `false` | no |
| <a name="input_create_tfe_public_dns_record"></a> [create\_tfe\_public\_dns\_record](#input\_create\_tfe\_public\_dns\_record) | Whether to create a Cloud Internet Services record for TFE. | `bool` | `false` | no |
| <a name="input_custom_tfe_startup_script_template"></a> [custom\_tfe\_startup\_script\_template](#input\_custom\_tfe\_startup\_script\_template) | Filename of a custom TFE startup script template to use in place of of the built-in user\_data script. The file must exist within a directory named './templates' in your current working directory. | `string` | `null` | no |
| <a name="input_database_host_flavor"></a> [database\_host\_flavor](#input\_database\_host\_flavor) | Host flavor of the PostgreSQL deployment members. | `string` | `"multitenant"` | no |
| <a name="input_database_plan"></a> [database\_plan](#input\_database\_plan) | Plan of the PostgreSQL deployment. | `string` | `"standard"` | no |
| <a name="input_dns_services_instance_guid"></a> [dns\_services\_instance\_guid](#input\_dns\_services\_instance\_guid) | GUID of the DNS Services instance for the private TFE record. | `string` | `null` | no |
| <a name="input_dns_zone_id"></a> [dns\_zone\_id](#input\_dns\_zone\_id) | ID of the private DNS zone for the TFE record. | `string` | `null` | no |
| <a name="input_docker_version"></a> [docker\_version](#input\_docker\_version) | Version of Docker to install on TFE instances. Applies when `container_runtime` is `docker`. | `string` | `"28.0.1"` | no |
| <a name="input_instance_count"></a> [instance\_count](#input\_instance\_count) | Number of TFE nodes to create. | `number` | `1` | no |
| <a name="input_lb_is_internal"></a> [lb\_is\_internal](#input\_lb\_is\_internal) | Whether the load balancer is private. | `bool` | `true` | no |
| <a name="input_lb_security_group_id"></a> [lb\_security\_group\_id](#input\_lb\_security\_group\_id) | ID of an existing security group for the load balancer. | `string` | `null` | no |
| <a name="input_redis_host_flavor"></a> [redis\_host\_flavor](#input\_redis\_host\_flavor) | Host flavor of the Redis deployment members. | `string` | `"multitenant"` | no |
| <a name="input_redis_plan"></a> [redis\_plan](#input\_redis\_plan) | Plan of the Redis deployment. | `string` | `"standard"` | no |
| <a name="input_resource_tags"></a> [resource\_tags](#input\_resource\_tags) | List of lowercase tags to assign to IBM Cloud resources. | `list(string)` | `[]` | no |
| <a name="input_sg_allow_ingress_tfe_443"></a> [sg\_allow\_ingress\_tfe\_443](#input\_sg\_allow\_ingress\_tfe\_443) | Security group IDs allowed to reach the load balancer on port 443. | `list(string)` | `[]` | no |
| <a name="input_sg_allow_ingress_vm_ssh"></a> [sg\_allow\_ingress\_vm\_ssh](#input\_sg\_allow\_ingress\_vm\_ssh) | Security group IDs allowed to SSH to TFE nodes. | `list(string)` | `[]` | no |
| <a name="input_tfe_admin_console_disabled"></a> [tfe\_admin\_console\_disabled](#input\_tfe\_admin\_console\_disabled) | Boolean to disable the TFE Admin Console for advanced troubleshooting and diagnostics. When disabled, the admin console will not be accessible. | `bool` | `true` | no |
| <a name="input_tfe_admin_https_port"></a> [tfe\_admin\_https\_port](#input\_tfe\_admin\_https\_port) | Port the TFE application container listens on for [system (admin) API endpoints](https://developer.hashicorp.com/terraform/enterprise/api-docs#system-endpoints-overview) HTTPS traffic. This value is used for both the host and container port. | `number` | `9443` | no |
| <a name="input_tfe_capacity_concurrency"></a> [tfe\_capacity\_concurrency](#input\_tfe\_capacity\_concurrency) | Maximum number of concurrent Terraform runs to allow on a TFE node. | `number` | `10` | no |
| <a name="input_tfe_capacity_cpu"></a> [tfe\_capacity\_cpu](#input\_tfe\_capacity\_cpu) | Maximum number of CPU cores that a Terraform run is allowed to consume in TFE. Set to `0` for no limit. | `number` | `0` | no |
| <a name="input_tfe_capacity_memory"></a> [tfe\_capacity\_memory](#input\_tfe\_capacity\_memory) | Maximum amount of memory (in MiB) that a Terraform run is allowed to consume in TFE. | `number` | `2048` | no |
| <a name="input_tfe_database_parameters"></a> [tfe\_database\_parameters](#input\_tfe\_database\_parameters) | PostgreSQL connection parameters passed to TFE. | `string` | `"sslmode=require"` | no |
| <a name="input_tfe_database_user"></a> [tfe\_database\_user](#input\_tfe\_database\_user) | Database user TFE connects as. | `string` | `"tfeuser"` | no |
| <a name="input_tfe_database_version"></a> [tfe\_database\_version](#input\_tfe\_database\_version) | Major version of the PostgreSQL deployment. | `string` | `"17"` | no |
| <a name="input_tfe_hairpin_addressing"></a> [tfe\_hairpin\_addressing](#input\_tfe\_hairpin\_addressing) | Boolean to enable hairpin addressing for layer 4 load balancer with loopback prevention. Must be `true` when `lb_is_internal` is `true`. | `bool` | `true` | no |
| <a name="input_tfe_http_port"></a> [tfe\_http\_port](#input\_tfe\_http\_port) | Port the TFE application container listens on for HTTP traffic. This is not the host port. | `number` | `8080` | no |
| <a name="input_tfe_https_port"></a> [tfe\_https\_port](#input\_tfe\_https\_port) | Port the TFE application container listens on for HTTPS traffic. This is not the host port. | `number` | `8443` | no |
| <a name="input_tfe_iact_subnets"></a> [tfe\_iact\_subnets](#input\_tfe\_iact\_subnets) | Comma-separated list of subnets in CIDR notation (e.g., `10.0.0.0/8,192.168.0.0/24`) that are allowed to retrieve the TFE initial admin creation token (IACT) via the API or web browser. Leave as `null` to disable IACT retrieval via the API from external clients. | `string` | `null` | no |
| <a name="input_tfe_iact_time_limit"></a> [tfe\_iact\_time\_limit](#input\_tfe\_iact\_time\_limit) | Number of minutes that the TFE initial admin creation token (IACT) can be retrieved via the API after the application starts. | `number` | `60` | no |
| <a name="input_tfe_iact_token"></a> [tfe\_iact\_token](#input\_tfe\_iact\_token) | A pre-populated TFE initial admin creation token (IACT). Leave as `null` for the system to generate a random one. | `string` | `null` | no |
| <a name="input_tfe_iact_trusted_proxies"></a> [tfe\_iact\_trusted\_proxies](#input\_tfe\_iact\_trusted\_proxies) | Comma-separated list of proxy IP addresses that are allowed to retrieve the TFE initial admin creation token (IACT) via the API or web browser. Leave as `null` to disable IACT retrieval via the API from external clients through a proxy. | `string` | `null` | no |
| <a name="input_tfe_image_name"></a> [tfe\_image\_name](#input\_tfe\_image\_name) | Name of the TFE application container image. Override this only if you are hosting the image in a custom registry. | `string` | `"hashicorp/terraform-enterprise"` | no |
| <a name="input_tfe_image_repository_url"></a> [tfe\_image\_repository\_url](#input\_tfe\_image\_repository\_url) | Container registry hostname for the TFE application container image. Override this only if you are hosting the image in a custom registry. The registry must allow anonymous (unauthenticated) pulls. | `string` | `"images.releases.hashicorp.com"` | no |
| <a name="input_tfe_image_tag"></a> [tfe\_image\_tag](#input\_tfe\_image\_tag) | Tag for the TFE application container image, representing the specific version of Terraform Enterprise to install. | `string` | `"2.1.2"` | no |
| <a name="input_tfe_ipv6_enabled"></a> [tfe\_ipv6\_enabled](#input\_tfe\_ipv6\_enabled) | Boolean to enable TFE to listen on IPv6 and IPv4 addresses. When `false`, TFE listens on IPv4 addresses only. | `bool` | `false` | no |
| <a name="input_tfe_license_reporting_opt_out"></a> [tfe\_license\_reporting\_opt\_out](#input\_tfe\_license\_reporting\_opt\_out) | Boolean to opt out of reporting TFE licensing information to HashiCorp. | `bool` | `false` | no |
| <a name="input_tfe_operational_mode"></a> [tfe\_operational\_mode](#input\_tfe\_operational\_mode) | TFE operational mode. | `string` | `"active-active"` | no |
| <a name="input_tfe_public_dns_record_proxied"></a> [tfe\_public\_dns\_record\_proxied](#input\_tfe\_public\_dns\_record\_proxied) | Whether Cloud Internet Services proxies the public TFE record. | `bool` | `false` | no |
| <a name="input_tfe_redis_version"></a> [tfe\_redis\_version](#input\_tfe\_redis\_version) | Version of the Redis deployment. | `string` | `"8.2"` | no |
| <a name="input_tfe_run_pipeline_docker_network"></a> [tfe\_run\_pipeline\_docker\_network](#input\_tfe\_run\_pipeline\_docker\_network) | Docker network where the containers that execute Terraform runs will be created. The network must already exist, it will not be created automatically. Leave as `null` to use the default network created by TFE. | `string` | `null` | no |
| <a name="input_tfe_run_pipeline_image"></a> [tfe\_run\_pipeline\_image](#input\_tfe\_run\_pipeline\_image) | Fully qualified container image reference for the Terraform default agent container (e.g., 'internal-registry.example.com/tfe-agent:latest'). This is referred to as the [TFE\_RUN\_PIPELINE\_IMAGE](https://developer.hashicorp.com/terraform/enterprise/deploy/reference/configuration#tfe_run_pipeline_image) and is the image that is used to execute Terraform runs when execution mode is set to remote. The container registry hosting this image must allow anonymous (unauthenticated) pulls. | `string` | `null` | no |
| <a name="input_tfe_security_group_id"></a> [tfe\_security\_group\_id](#input\_tfe\_security\_group\_id) | ID of an existing security group for TFE nodes. | `string` | `null` | no |
| <a name="input_tfe_tls_enforce"></a> [tfe\_tls\_enforce](#input\_tfe\_tls\_enforce) | Boolean to enforce TLS. | `bool` | `false` | no |
| <a name="input_tfe_usage_reporting_opt_out"></a> [tfe\_usage\_reporting\_opt\_out](#input\_tfe\_usage\_reporting\_opt\_out) | Boolean to opt out of reporting TFE usage information to HashiCorp. | `bool` | `false` | no |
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
| <a name="output_lb_dns_name"></a> [lb\_dns\_name](#output\_lb\_dns\_name) | n/a |
| <a name="output_tfe_create_initial_admin_user_url"></a> [tfe\_create\_initial\_admin\_user\_url](#output\_tfe\_create\_initial\_admin\_user\_url) | n/a |
| <a name="output_tfe_database_host"></a> [tfe\_database\_host](#output\_tfe\_database\_host) | n/a |
| <a name="output_tfe_object_storage_bucket_name"></a> [tfe\_object\_storage\_bucket\_name](#output\_tfe\_object\_storage\_bucket\_name) | n/a |
| <a name="output_tfe_security_group_id"></a> [tfe\_security\_group\_id](#output\_tfe\_security\_group\_id) | n/a |
| <a name="output_tfe_url"></a> [tfe\_url](#output\_tfe\_url) | n/a |
<!-- END_TF_DOCS -->