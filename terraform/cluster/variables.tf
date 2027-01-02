variable "github_owner" {
  description = "GitHub organization that owns the CloudLab repository."
  type        = string
  default     = "Akshay-s-Lab"
}

variable "github_repository" {
  description = "Name of the CloudLab GitHub repository."
  type        = string
  default     = "cloudlab"
}

variable "oci_region" {
  description = "OCI region hosting the Terraform state bucket."
  type        = string
}

variable "infisical_host" {
  description = "Base URL of the Infisical instance."
  type        = string
  default     = "https://eu.infisical.com"
}

variable "infisical_auth_method" {
  description = "Infisical machine identity authentication method. CI uses OIDC; local runs may use Universal Auth."
  type        = string
  default     = "oidc"

  validation {
    condition     = contains(["oidc", "universal"], var.infisical_auth_method)
    error_message = "infisical_auth_method must be either oidc or universal."
  }
}

variable "private_repository" {
  description = "Name of the private GitHub repository Flux syncs alongside CloudLab."
  type        = string
  default     = "cloudlab-pvt"
}
