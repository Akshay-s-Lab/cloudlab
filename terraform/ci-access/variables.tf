variable "oci_region" {
  description = "OCI region used by both tenancies."
  type        = string
  default     = "ap-mumbai-1"
}

variable "tenancy_1_profile" {
  description = "OCI CLI profile of an administrator in tenancy 1."
  type        = string
}

variable "tenancy_1_ocid" {
  description = "OCID of tenancy 1, which owns the state bucket."
  type        = string
}

variable "tenancy_2_profile" {
  description = "OCI CLI profile of an administrator in tenancy 2."
  type        = string
}

variable "tenancy_2_ocid" {
  description = "OCID of tenancy 2."
  type        = string
}

variable "state_bucket" {
  description = "Bucket holding every Terraform state."
  type        = string
  default     = "cloudlab-terraform-state"
}
