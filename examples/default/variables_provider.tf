# Copyright IBM Corp. 2026
# SPDX-License-Identifier: MPL-2.0

terraform {
  required_version = ">= 1.9"
  required_providers {
    ibm = {
      source  = "IBM-Cloud/ibm"
      version = ">= 2.12.0"
    }
  }
}

provider "ibm" {
  region = var.region
}

variable "region" {
  type        = string
  description = "IBM Cloud region to deploy TFE in."
}
