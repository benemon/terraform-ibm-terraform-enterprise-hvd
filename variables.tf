# Copyright IBM Corp. 2026
# SPDX-License-Identifier: MPL-2.0

#------------------------------------------------------------------------------
# Common
#------------------------------------------------------------------------------
variable "friendly_name_prefix" {
  type        = string
  description = "Friendly name prefix used for IBM Cloud resources."

  validation {
    condition     = length(var.friendly_name_prefix) > 0 && length(var.friendly_name_prefix) < 17
    error_message = "Friendly name prefix must be between 1 and 16 characters."
  }
}

variable "resource_group_id" {
  type        = string
  description = "ID of the resource group to create resources in."
}

variable "resource_tags" {
  type        = list(string)
  description = "List of lowercase tags to assign to IBM Cloud resources."
  default     = []

  validation {
    condition     = alltrue([for tag in var.resource_tags : tag == lower(tag)])
    error_message = "Tags must be lowercase."
  }
}

#------------------------------------------------------------------------------
# Prereqs
#------------------------------------------------------------------------------
variable "sm_tfe_license_crn" {
  type        = string
  description = "CRN of the Secrets Manager secret holding the TFE license."

  validation {
    condition     = can(regex("^crn:v1:[a-z0-9-]+:[a-z0-9-]+:secrets-manager:[a-z0-9-]+:a/[0-9a-f]+:[0-9a-f-]+:secret:[0-9a-f-]+$", var.sm_tfe_license_crn))
    error_message = "Value must be a Secrets Manager secret CRN."
  }
}

variable "sm_tfe_encryption_password_crn" {
  type        = string
  description = "CRN of the Secrets Manager secret holding the TFE encryption password."

  validation {
    condition     = can(regex("^crn:v1:[a-z0-9-]+:[a-z0-9-]+:secrets-manager:[a-z0-9-]+:a/[0-9a-f]+:[0-9a-f-]+:secret:[0-9a-f-]+$", var.sm_tfe_encryption_password_crn)) && try(split(":", var.sm_tfe_encryption_password_crn)[7], null) == try(split(":", var.sm_tfe_license_crn)[7], null)
    error_message = "Value must be a secret CRN in the TFE Secrets Manager instance."
  }
}

variable "sm_tfe_tls_crn" {
  type        = string
  description = "CRN of the Secrets Manager certificate secret for TFE TLS."

  validation {
    condition     = can(regex("^crn:v1:[a-z0-9-]+:[a-z0-9-]+:secrets-manager:[a-z0-9-]+:a/[0-9a-f]+:[0-9a-f-]+:secret:[0-9a-f-]+$", var.sm_tfe_tls_crn)) && try(split(":", var.sm_tfe_tls_crn)[7], null) == try(split(":", var.sm_tfe_license_crn)[7], null)
    error_message = "Value must be a secret CRN in the TFE Secrets Manager instance."
  }
}

variable "sm_tfe_database_admin_password_crn" {
  type        = string
  description = "CRN of the Secrets Manager secret holding the PostgreSQL admin password."

  validation {
    condition     = can(regex("^crn:v1:[a-z0-9-]+:[a-z0-9-]+:secrets-manager:[a-z0-9-]+:a/[0-9a-f]+:[0-9a-f-]+:secret:[0-9a-f-]+$", var.sm_tfe_database_admin_password_crn)) && try(split(":", var.sm_tfe_database_admin_password_crn)[7], null) == try(split(":", var.sm_tfe_license_crn)[7], null)
    error_message = "Value must be a secret CRN in the TFE Secrets Manager instance."
  }
}

variable "sm_tfe_database_user_password_crn" {
  type        = string
  description = "CRN of the Secrets Manager secret holding the TFE database user's password."

  validation {
    condition     = can(regex("^crn:v1:[a-z0-9-]+:[a-z0-9-]+:secrets-manager:[a-z0-9-]+:a/[0-9a-f]+:[0-9a-f-]+:secret:[0-9a-f-]+$", var.sm_tfe_database_user_password_crn)) && try(split(":", var.sm_tfe_database_user_password_crn)[7], null) == try(split(":", var.sm_tfe_license_crn)[7], null)
    error_message = "Value must be a secret CRN in the TFE Secrets Manager instance."
  }
}

variable "sm_tfe_redis_password_crn" {
  type        = string
  description = "CRN of the Secrets Manager secret holding the Redis admin password. Required when `tfe_operational_mode` is `active-active`."
  default     = null

  validation {
    condition     = var.tfe_operational_mode == "active-active" ? var.sm_tfe_redis_password_crn != null : true
    error_message = "Value must be set when `tfe_operational_mode` is `active-active`."
  }

  validation {
    condition     = var.sm_tfe_redis_password_crn == null ? true : can(regex("^crn:v1:[a-z0-9-]+:[a-z0-9-]+:secrets-manager:[a-z0-9-]+:a/[0-9a-f]+:[0-9a-f-]+:secret:[0-9a-f-]+$", var.sm_tfe_redis_password_crn)) && try(split(":", var.sm_tfe_redis_password_crn)[7], null) == try(split(":", var.sm_tfe_license_crn)[7], "")
    error_message = "Value must be a secret CRN in the TFE Secrets Manager instance."
  }
}

variable "sm_tfe_secret_group_id" {
  type        = string
  description = "ID of the Secrets Manager group holding TFE secrets."
}

#------------------------------------------------------------------------------
# TFE configuration settings
#------------------------------------------------------------------------------
variable "tfe_fqdn" {
  type        = string
  description = "Fully qualified domain name clients use for TFE."
}

variable "tfe_image_repository_url" {
  type        = string
  description = "Container registry hostname for the TFE application container image. Override this only if you are hosting the image in a custom registry. The registry must allow anonymous (unauthenticated) pulls."
  default     = "images.releases.hashicorp.com"
}

variable "tfe_image_name" {
  type        = string
  description = "Name of the TFE application container image. Override this only if you are hosting the image in a custom registry."
  default     = "hashicorp/terraform-enterprise"

  validation {
    condition     = var.tfe_image_repository_url == "images.releases.hashicorp.com" ? var.tfe_image_name == "hashicorp/terraform-enterprise" : true
    error_message = "`tfe_image_name` must be 'hashicorp/terraform-enterprise' when `tfe_image_repository_url` is set to 'images.releases.hashicorp.com'."
  }
}

variable "tfe_image_tag" {
  type        = string
  description = "Tag for the TFE application container image, representing the specific version of Terraform Enterprise to install."
  default     = "2.1.2"

  validation {
    condition = (
      can(regex("^v[0-9]{6}-[0-9]+$", var.tfe_image_tag)) ||
      can(regex("^v?[0-9]+\\.[0-9]+(\\.[0-9]+)?$", var.tfe_image_tag)) ||
      can(regex("^[0-9a-f]{7,}$", var.tfe_image_tag))
    )
    error_message = "tfe_image_tag must be a supported calver tag (for example v202409-3), semver tag (for example 1.2.1 or v1.2.1), or raw commit hash."
  }
}

variable "tfe_capacity_concurrency" {
  type        = number
  description = "Maximum number of concurrent Terraform runs to allow on a TFE node."
  default     = 10
}

variable "tfe_capacity_cpu" {
  type        = number
  description = "Maximum number of CPU cores that a Terraform run is allowed to consume in TFE. Set to `0` for no limit."
  default     = 0
}

variable "tfe_capacity_memory" {
  type        = number
  description = "Maximum amount of memory (in MiB) that a Terraform run is allowed to consume in TFE."
  default     = 2048
}

variable "tfe_license_reporting_opt_out" {
  type        = bool
  description = "Boolean to opt out of reporting TFE licensing information to HashiCorp."
  default     = false
}

variable "tfe_usage_reporting_opt_out" {
  type        = bool
  description = "Boolean to opt out of reporting TFE usage information to HashiCorp."
  default     = false
}

variable "tfe_operational_mode" {
  type        = string
  description = "TFE operational mode."
  default     = "active-active"

  validation {
    condition     = contains(["active-active", "external"], var.tfe_operational_mode)
    error_message = "Operational mode must be `active-active` or `external`."
  }
}

variable "tfe_run_pipeline_image" {
  type        = string
  description = "Fully qualified container image reference for the Terraform default agent container (e.g., 'internal-registry.example.com/tfe-agent:latest'). This is referred to as the [TFE_RUN_PIPELINE_IMAGE](https://developer.hashicorp.com/terraform/enterprise/deploy/reference/configuration#tfe_run_pipeline_image) and is the image that is used to execute Terraform runs when execution mode is set to remote. The container registry hosting this image must allow anonymous (unauthenticated) pulls. Each node pulls it, without signing in to the registry, when it starts: the registry must be reachable from the nodes and serve the image to anyone. A change reaches a node when the node is replaced."
  default     = null
}

variable "tfe_http_port" {
  type        = number
  description = "Port the TFE application container listens on for HTTP traffic. This is not the host port."
  default     = 8080

  validation {
    condition     = var.container_runtime == "podman" ? var.tfe_http_port != 80 : true
    error_message = "Value must not be `80` when `container_runtime` is `podman` to avoid conflicts."
  }
}

variable "tfe_https_port" {
  type        = number
  description = "Port the TFE application container listens on for HTTPS traffic. This is not the host port."
  default     = 8443

  validation {
    condition     = var.container_runtime == "podman" ? var.tfe_https_port != 443 : true
    error_message = "Value must not be `443` when `container_runtime` is `podman` to avoid conflicts."
  }
}

variable "tfe_tls_enforce" {
  type        = bool
  description = "Boolean to enforce TLS."
  default     = false
}

variable "tfe_hairpin_addressing" {
  type        = bool
  description = "Boolean to enable hairpin addressing for layer 4 load balancer with loopback prevention. Must be `true` when `lb_is_internal` is `true`."
  default     = true

  validation {
    condition     = var.lb_is_internal ? var.tfe_hairpin_addressing == true : true
    error_message = "Value must be `true` when `lb_is_internal` is `true`."
  }
}

variable "tfe_run_pipeline_docker_network" {
  type        = string
  description = "Docker network where the containers that execute Terraform runs will be created. The network must already exist, it will not be created automatically. Leave as `null` to use the default network created by TFE."
  default     = null
}

variable "tfe_iact_subnets" {
  type        = string
  description = "Comma-separated list of subnets in CIDR notation (e.g., `10.0.0.0/8,192.168.0.0/24`) that are allowed to retrieve the TFE initial admin creation token (IACT) via the API or web browser. Leave as `null` to disable IACT retrieval via the API from external clients."
  default     = null
}

variable "tfe_iact_time_limit" {
  type        = number
  description = "Number of minutes that the TFE initial admin creation token (IACT) can be retrieved via the API after the application starts."
  default     = 60
}

variable "tfe_iact_trusted_proxies" {
  type        = string
  description = "Comma-separated list of proxy IP addresses that are allowed to retrieve the TFE initial admin creation token (IACT) via the API or web browser. Leave as `null` to disable IACT retrieval via the API from external clients through a proxy."
  default     = null
}

variable "tfe_ipv6_enabled" {
  type        = bool
  description = "Boolean to enable TFE to listen on IPv6 and IPv4 addresses. When `false`, TFE listens on IPv4 addresses only."
  default     = false
}

#------------------------------------------------------------------------------
# Admin Console
#------------------------------------------------------------------------------
variable "tfe_admin_https_port" {
  type        = number
  description = "Port the TFE application container listens on for [system (admin) API endpoints](https://developer.hashicorp.com/terraform/enterprise/api-docs#system-endpoints-overview) HTTPS traffic. This value is used for both the host and container port."
  default     = 9443

  validation {
    condition     = var.tfe_admin_https_port != var.tfe_https_port && var.tfe_admin_https_port != var.tfe_http_port
    error_message = "`tfe_admin_https_port` must not be the same as `tfe_https_port` or `tfe_http_port` to avoid conflicts."
  }
}

variable "tfe_admin_console_disabled" {
  type        = bool
  description = "Boolean to disable the TFE Admin Console for advanced troubleshooting and diagnostics. When disabled, the admin console will not be accessible."
  default     = true
}

variable "cidr_allow_ingress_tfe_admin_console" {
  type        = list(string)
  description = "List of CIDR ranges to allow ingress traffic on the admin console port. Required when `tfe_admin_console_disabled` is `false`."
  default     = null

  validation {
    condition     = !var.tfe_admin_console_disabled ? (var.cidr_allow_ingress_tfe_admin_console != null && length(var.cidr_allow_ingress_tfe_admin_console) > 0) : true
    error_message = "Value must be set to a non-empty list when `tfe_admin_console_disabled` is `false`. Admin console requires at least one explicit CIDR range for security."
  }
  validation {
    condition = var.cidr_allow_ingress_tfe_admin_console != null ? alltrue([
      for cidr in var.cidr_allow_ingress_tfe_admin_console : can(cidrhost(cidr, 0))
    ]) : true
    error_message = "All values must be valid CIDR notation (e.g., '10.0.0.0/8')."
  }
}

#------------------------------------------------------------------------------
# Networking
#------------------------------------------------------------------------------
variable "vpc_id" {
  type        = string
  description = "ID of the VPC for TFE nodes and the load balancer."
}

variable "tfe_subnet_ids" {
  type        = list(string)
  description = "Subnet IDs for TFE nodes."

  validation {
    condition     = length(var.tfe_subnet_ids) > 0
    error_message = "At least one TFE subnet is required."
  }
}

variable "lb_subnet_ids" {
  type        = list(string)
  description = "Subnet IDs for the load balancer."

  validation {
    condition     = length(var.lb_subnet_ids) > 0
    error_message = "At least one load balancer subnet is required."
  }
}

variable "lb_is_internal" {
  type        = bool
  description = "Whether the load balancer is private."
  default     = true
}

variable "tfe_security_group_id" {
  type        = string
  description = "ID of an existing security group for TFE nodes."
  default     = null
}

variable "lb_security_group_id" {
  type        = string
  description = "ID of an existing security group for the load balancer."
  default     = null
}

variable "cidr_allow_ingress_tfe_443" {
  type        = list(string)
  description = "CIDR ranges allowed to reach the load balancer on port 443."
  default     = []
}

variable "sg_allow_ingress_tfe_443" {
  type        = list(string)
  description = "Security group IDs allowed to reach the load balancer on port 443."
  default     = []
}

variable "cidr_allow_ingress_vm_ssh" {
  type        = list(string)
  description = "CIDR ranges allowed to SSH to TFE nodes."
  default     = []
}

variable "sg_allow_ingress_vm_ssh" {
  type        = list(string)
  description = "Security group IDs allowed to SSH to TFE nodes."
  default     = []
}

#------------------------------------------------------------------------------
# DNS
#------------------------------------------------------------------------------
variable "create_tfe_dns_record" {
  type        = bool
  description = "Whether to create a private DNS Services record for TFE."
  default     = false
}

variable "dns_services_instance_guid" {
  type        = string
  description = "GUID of the DNS Services instance for the private TFE record."
  default     = null

  validation {
    condition     = var.create_tfe_dns_record ? var.dns_services_instance_guid != null : true
    error_message = "Set the DNS Services instance GUID when creating the private record."
  }
}

variable "dns_zone_id" {
  type        = string
  description = "ID of the private DNS zone for the TFE record."
  default     = null

  validation {
    condition     = var.create_tfe_dns_record ? var.dns_zone_id != null : true
    error_message = "Set the DNS zone ID when creating the private record."
  }
}

variable "create_tfe_public_dns_record" {
  type        = bool
  description = "Whether to create a Cloud Internet Services record for TFE."
  default     = false

  validation {
    condition     = var.create_tfe_public_dns_record ? var.cis_instance_crn != null && var.cis_domain_id != null : true
    error_message = "Set the CIS instance CRN and domain ID when creating the public record."
  }
}

variable "cis_instance_crn" {
  type        = string
  description = "CRN of the Cloud Internet Services instance for the public TFE record."
  default     = null
}

variable "cis_domain_id" {
  type        = string
  description = "ID of the Cloud Internet Services domain for the public TFE record."
  default     = null
}

variable "tfe_public_dns_record_proxied" {
  type        = bool
  description = "Whether Cloud Internet Services proxies the public TFE record."
  default     = false

  validation {
    condition     = var.tfe_public_dns_record_proxied ? var.create_tfe_public_dns_record : true
    error_message = "Enable the public DNS record when proxying it."
  }
}

#------------------------------------------------------------------------------
# Compute
#------------------------------------------------------------------------------
variable "container_runtime" {
  type        = string
  description = "Container runtime for TFE nodes."
  default     = "podman"

  validation {
    condition     = contains(["docker", "podman"], var.container_runtime) && ((var.vm_os_distro == "ubuntu" && var.container_runtime == "docker") || (var.vm_os_distro == "rhel" && var.container_runtime == "podman"))
    error_message = "Use Docker on Ubuntu and Podman on RHEL."
  }
}

variable "vm_os_distro" {
  type        = string
  description = "Operating system distribution of TFE nodes."
  default     = "rhel"

  validation {
    condition     = contains(["ubuntu", "rhel"], var.vm_os_distro)
    error_message = "Operating system must be `ubuntu` or `rhel`."
  }
}

variable "docker_version" {
  type        = string
  description = "Version of Docker to install on TFE instances. Applies when `container_runtime` is `docker`."
  default     = "28.0.1"
}

variable "instance_count" {
  type        = number
  description = "Number of TFE nodes to create."
  default     = 1

  validation {
    condition     = var.instance_count >= 1 && floor(var.instance_count) == var.instance_count && (var.instance_count == 1 || var.tfe_operational_mode == "active-active")
    error_message = "Use at least one node, and use active-active mode for more than one."
  }
}

variable "vm_image_id" {
  type        = string
  description = "Image ID to use instead of the stock image lookup."
  default     = null
}

variable "vm_profile" {
  type        = string
  description = "IBM Cloud instance profile for TFE nodes."
  default     = "bx2-8x32"
}

variable "vm_ssh_key_ids" {
  type        = list(string)
  description = "SSH key IDs for TFE nodes."
  default     = []
}

variable "vm_volume_encryption_key_crn" {
  type        = string
  description = "CRN of the Key Protect key for TFE node boot volumes."
  default     = null
}

variable "vm_boot_volume_profile" {
  type        = string
  description = "Profile for the TFE node boot volume."
  default     = "general-purpose"
}

variable "vm_boot_volume_size" {
  type        = number
  description = "Size in GB of the TFE node boot volume."
  default     = 150
}

variable "custom_tfe_startup_script_template" {
  type        = string
  description = "Filename of a custom TFE startup script template to use in place of of the built-in user_data script. The file must exist within a directory named './templates' in your current working directory."
  default     = null

  validation {
    condition     = var.custom_tfe_startup_script_template != null ? fileexists("${path.cwd}/templates/${var.custom_tfe_startup_script_template}") : true
    error_message = "File not found. Ensure the file exists within a directory named './templates' relative to your current working directory."
  }
}

#------------------------------------------------------------------------------
# Databases for PostgreSQL
#------------------------------------------------------------------------------
variable "tfe_database_version" {
  type        = string
  description = "Major version of the PostgreSQL deployment."
  default     = "17"
}

variable "tfe_database_user" {
  type        = string
  description = "Database user TFE connects as."
  default     = "tfeuser"

  validation {
    condition     = length(var.tfe_database_user) >= 4 && length(var.tfe_database_user) <= 32 && var.tfe_database_user != "admin"
    error_message = "The TFE database user must be 4 to 32 characters and cannot be `admin`."
  }
}

variable "tfe_database_parameters" {
  type        = string
  description = "PostgreSQL connection parameters passed to TFE."
  default     = "sslmode=require"
}

variable "database_max_connections" {
  type        = number
  description = "Maximum number of connections to the PostgreSQL deployment, of which the service reserves 15. When `null`, the service's default of 115. Every node holds connection pools: allow about 100 a node, and raise this before adding a third node. The service restarts the database to apply a change, and asks for 5 to 10 MB of memory a connection."
  default     = null

  validation {
    condition     = var.database_max_connections == null || coalesce(var.database_max_connections, 115) >= 115
    error_message = "Value must be at least the service's default of 115."
  }
}

variable "database_plan" {
  type        = string
  description = "Plan of the PostgreSQL deployment."
  default     = "standard"
}

variable "database_host_flavor" {
  type        = string
  description = "Host flavor of the PostgreSQL deployment members."
  default     = "multitenant"
}

#------------------------------------------------------------------------------
# Cloud Object Storage
#------------------------------------------------------------------------------
variable "cos_instance_crn" {
  type        = string
  description = "CRN of the shared Cloud Object Storage instance."
}

variable "key_protect_instance_guid" {
  type        = string
  description = "GUID of the Key Protect instance for the TFE bucket key."
}

variable "cos_bucket_force_delete" {
  type        = bool
  description = "Whether to delete the TFE bucket and key when they contain objects or remain in use."
  default     = false
}

#------------------------------------------------------------------------------
# Databases for Redis
#------------------------------------------------------------------------------
variable "tfe_redis_version" {
  type        = string
  description = "Version of the Redis deployment."
  default     = "8.2"
}

variable "redis_plan" {
  type        = string
  description = "Plan of the Redis deployment."
  default     = "standard"
}

variable "redis_host_flavor" {
  type        = string
  description = "Host flavor of the Redis deployment members."
  default     = "multitenant"
}

#------------------------------------------------------------------------------
# Logs
#------------------------------------------------------------------------------
variable "cloud_logs_instance_crn" {
  type        = string
  description = "CRN of the IBM Cloud Logs instance for TFE node logs."

  validation {
    condition     = can(regex("^crn:v1:[a-z0-9-]+:[a-z0-9-]+:logs:[a-z0-9-]+:a/[0-9a-f]+:[0-9a-f-]+::$", var.cloud_logs_instance_crn))
    error_message = "Value must be the CRN of an IBM Cloud Logs instance."
  }
}

variable "cloud_logs_agent_version" {
  type        = string
  description = "Version of the IBM Cloud Logs agent to install."
  default     = "1.9.2"
}
