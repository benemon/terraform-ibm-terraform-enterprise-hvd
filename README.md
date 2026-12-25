# Terraform Enterprise HVD on IBM Cloud VPC

Terraform module aligned with HashiCorp Validated Designs (HVD) to deploy Terraform Enterprise (TFE) on IBM Cloud VPC virtual server instances, using Docker or Podman, with IBM Cloud's managed PostgreSQL, Redis and Object Storage.

## Prerequisites

* Terraform CLI `>= 1.9` installed on workstations
* `Git` CLI and Visual Studio Code editor installed on workstations are strongly recommended
* IBM Cloud account that TFE will be hosted in with permissions to provision these [resources](#resources) via Terraform CLI
* A VPC with subnets for the TFE instances and separate subnets for the load balancer, with outbound internet access for the instances
* A [Secrets Manager](https://cloud.ibm.com/docs/secrets-manager) instance with one secret group holding the TFE license, the TFE encryption password, the TLS certificate and private key as one certificate secret, the passwords of the database's `admin` user and of the user TFE connects as, and the Redis password
* A [Key Protect or Key Protect Dedicated](https://cloud.ibm.com/docs/key-protect) instance
* A [Cloud Object Storage](https://cloud.ibm.com/docs/cloud-object-storage) instance, authorized to use the Key Protect instance
* An [IBM Cloud Logs](https://cloud.ibm.com/docs/cloud-logs) instance, which the instances send their logs to
* (Optional) A [DNS Services](https://cloud.ibm.com/docs/dns-svcs) private zone or a [Cloud Internet Services](https://cloud.ibm.com/docs/cis) domain for the TFE name

The `terraform-ibm-prereqs` module creates all of these except the DNS Services zone.

## Supported operating systems

| Distribution | Container runtime | Architecture | Image source |
|--------------|-------------------|--------------|--------------|
| Red Hat Enterprise Linux 10 | Podman | amd64 | IBM stock image: the newest for `vm_os_distro = "rhel"`, or `vm_image_id` |
| Ubuntu 24.04 LTS | Docker | amd64 | IBM stock image: the newest 24.04 for `vm_os_distro = "ubuntu"`, or `vm_image_id` |

`container_runtime` must be `podman` on RHEL and `docker` on Ubuntu.

## Architecture

* `instance_count` TFE instances spread over `tfe_subnet_ids`. Each has a reserved address that it keeps when it is replaced. More than one instance requires `tfe_operational_mode = "active-active"`, the default.
* A Databases for PostgreSQL deployment on its private endpoint. Its allow-list admits this VPC only. TFE connects as `tfe_database_user`.
* In `active-active` mode, a Databases for Redis deployment on its private endpoint, with the same allow-list.
* A Cloud Object Storage bucket encrypted with a Key Protect root key this module creates. TFE reaches it with HMAC credentials that can write to that bucket and nothing else.
* One Application Load Balancer on `lb_subnet_ids` serves TFE on 443 with TCP passthrough. TLS ends on the instances.
* No instance has a public address. No port is open to anyone until an allow-list input names them.

## Identities

| Identity | Can read | Can use |
|----------|----------|---------|
| TFE instances | The secret group in `sm_tfe_secret_group_id` | Sender on the Cloud Logs instance |
| Object storage | | Writer on the TFE bucket |

The object storage identity's HMAC credentials are a Secrets Manager secret in the TFE secret group, which this module creates.

## Deployment

1. Deploy the prerequisites with the `terraform-ibm-prereqs` module. It writes `tfe.auto.tfvars`, which sets this module's inputs for everything it created.
1. Copy [`examples/default`](./examples/default) and that file into one directory, set the remaining inputs in `terraform.tfvars` from `terraform.tfvars.example`, and run `terraform init` and `terraform apply`.
1. Create the first admin user: see [First admin user](./docs/first-admin-user.md).

Each instance's startup script writes `/var/log/tfe-cloud-init.log`, which is also sent to Cloud Logs, and ends by waiting for TFE to report ready. The first instance of a new deployment takes several minutes from the start of TFE to ready, while TFE creates its database schema.

## Replacing an instance

Nothing replaces an instance that fails. The load balancer stops sending it traffic.

```shell
terraform apply -replace='module.tfe.ibm_is_instance.tfe[1]'
```

The new instance has the same name and address. A running instance keeps the startup script and the image it booted with: a change to the module's inputs, or a newer stock image, reaches an instance only when it is replaced. Replace one at a time.

## Docs

* [Deployment customizations](./docs/deployment-customizations.md)
* [Configuration settings](./docs/tfe-config-settings.md)
* [First admin user](./docs/first-admin-user.md)
* [Version upgrades](./docs/tfe-version-upgrades.md)
* [Certificate rotation](./docs/tfe-cert-rotation.md)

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
| [ibm_is_lb_listener.admin_console](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_lb_listener) | resource |
| [ibm_is_lb_listener.tfe](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_lb_listener) | resource |
| [ibm_is_lb_pool.admin_console](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_lb_pool) | resource |
| [ibm_is_lb_pool.tfe](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_lb_pool) | resource |
| [ibm_is_lb_pool_member.admin_console](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_lb_pool_member) | resource |
| [ibm_is_lb_pool_member.tfe](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_lb_pool_member) | resource |
| [ibm_is_security_group.lb](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_security_group) | resource |
| [ibm_is_security_group.tfe](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_security_group) | resource |
| [ibm_is_security_group_rule.lb_egress_admin_console](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_security_group_rule) | resource |
| [ibm_is_security_group_rule.lb_egress_tfe](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_security_group_rule) | resource |
| [ibm_is_security_group_rule.lb_ingress_443_cidr](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_security_group_rule) | resource |
| [ibm_is_security_group_rule.lb_ingress_443_sg](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_security_group_rule) | resource |
| [ibm_is_security_group_rule.lb_ingress_admin_console_cidr](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_security_group_rule) | resource |
| [ibm_is_security_group_rule.tfe_egress_all](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_security_group_rule) | resource |
| [ibm_is_security_group_rule.tfe_ingress_admin_console_lb](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/resources/is_security_group_rule) | resource |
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
| <a name="input_database_max_connections"></a> [database\_max\_connections](#input\_database\_max\_connections) | Maximum number of connections to the PostgreSQL deployment, of which the service reserves 15. When `null`, the service's default of 115. Every node holds connection pools: allow about 100 a node, and raise this before adding a third node. The service restarts the database to apply a change, and asks for 5 to 10 MB of memory a connection. | `number` | `null` | no |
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
| <a name="input_sm_tfe_redis_password_crn"></a> [sm\_tfe\_redis\_password\_crn](#input\_sm\_tfe\_redis\_password\_crn) | CRN of the Secrets Manager secret holding the Redis admin password. Required when `tfe_operational_mode` is `active-active`. | `string` | `null` | no |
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
| <a name="input_tfe_run_pipeline_image"></a> [tfe\_run\_pipeline\_image](#input\_tfe\_run\_pipeline\_image) | Fully qualified container image reference for the Terraform default agent container (e.g., 'internal-registry.example.com/tfe-agent:latest'). This is referred to as the [TFE\_RUN\_PIPELINE\_IMAGE](https://developer.hashicorp.com/terraform/enterprise/deploy/reference/configuration#tfe_run_pipeline_image) and is the image that is used to execute Terraform runs when execution mode is set to remote. The container registry hosting this image must allow anonymous (unauthenticated) pulls. Each node pulls it, without signing in to the registry, when it starts: the registry must be reachable from the nodes and serve the image to anyone. A change reaches a node when the node is replaced. | `string` | `null` | no |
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
| <a name="output_lb_dns_name"></a> [lb\_dns\_name](#output\_lb\_dns\_name) | DNS name of the TFE load balancer. |
| <a name="output_tfe_admin_console_url_pattern"></a> [tfe\_admin\_console\_url\_pattern](#output\_tfe\_admin\_console\_url\_pattern) | URL pattern to access the TFE Admin Console. Only applicable if `tfe_admin_console_disabled` is set to false. |
| <a name="output_tfe_create_initial_admin_user_url"></a> [tfe\_create\_initial\_admin\_user\_url](#output\_tfe\_create\_initial\_admin\_user\_url) | URL to create the initial TFE admin user. |
| <a name="output_tfe_database_host"></a> [tfe\_database\_host](#output\_tfe\_database\_host) | Private PostgreSQL endpoint TFE connects to. |
| <a name="output_tfe_object_storage_bucket_name"></a> [tfe\_object\_storage\_bucket\_name](#output\_tfe\_object\_storage\_bucket\_name) | Name of the TFE Cloud Object Storage bucket. |
| <a name="output_tfe_security_group_id"></a> [tfe\_security\_group\_id](#output\_tfe\_security\_group\_id) | ID of the TFE nodes' security group. |
| <a name="output_tfe_url"></a> [tfe\_url](#output\_tfe\_url) | URL of the TFE application. |
<!-- END_TF_DOCS -->
