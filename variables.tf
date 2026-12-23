# Copyright IBM Corp. 2026
# SPDX-License-Identifier: MPL-2.0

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
  description = "CRN of the Secrets Manager secret holding the Redis admin password."
  validation {
    condition     = can(regex("^crn:v1:[a-z0-9-]+:[a-z0-9-]+:secrets-manager:[a-z0-9-]+:a/[0-9a-f]+:[0-9a-f-]+:secret:[0-9a-f-]+$", var.sm_tfe_redis_password_crn)) && try(split(":", var.sm_tfe_redis_password_crn)[7], null) == try(split(":", var.sm_tfe_license_crn)[7], null)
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

variable "sm_tfe_secret_group_id" {
  type        = string
  description = "ID of the Secrets Manager group holding TFE secrets."
}

variable "cloud_logs_instance_crn" {
  type        = string
  description = "CRN of the IBM Cloud Logs instance for TFE node logs."
  validation {
    condition     = can(regex("^crn:v1:[a-z0-9-]+:[a-z0-9-]+:logs:[a-z0-9-]+:a/[0-9a-f]+:[0-9a-f-]+::$", var.cloud_logs_instance_crn))
    error_message = "Value must be the CRN of an IBM Cloud Logs instance."
  }
}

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

variable "tfe_fqdn" {
  type        = string
  description = "Fully qualified domain name clients use for TFE."
}

variable "lb_is_internal" {
  type        = bool
  description = "Whether the load balancer is private."
  default     = true
}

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

variable "tfe_operational_mode" {
  type        = string
  description = "TFE operational mode."
  default     = "active-active"
  validation {
    condition     = contains(["active-active", "external"], var.tfe_operational_mode)
    error_message = "Operational mode must be `active-active` or `external`."
  }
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

variable "vm_os_distro" {
  type        = string
  description = "Operating system distribution of TFE nodes."
  default     = "rhel"
  validation {
    condition     = contains(["ubuntu", "rhel"], var.vm_os_distro)
    error_message = "Operating system must be `ubuntu` or `rhel`."
  }
}

variable "container_runtime" {
  type        = string
  description = "Container runtime for TFE nodes."
  default     = "podman"
  validation {
    condition     = contains(["docker", "podman"], var.container_runtime) && ((var.vm_os_distro == "ubuntu" && var.container_runtime == "docker") || (var.vm_os_distro == "rhel" && var.container_runtime == "podman"))
    error_message = "Use Docker on Ubuntu and Podman on RHEL."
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

variable "tfe_image_tag" {
  type        = string
  description = "Terraform Enterprise container image tag."
  default     = "2.1.2"
}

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

variable "cloud_logs_agent_version" {
  type        = string
  description = "Version of the IBM Cloud Logs agent to install."
  default     = "1.9.2"
}
