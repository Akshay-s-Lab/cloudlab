variable "tenancy_id" {
  description = "OCID of the tenancy, where Oracle keeps users and policies."
  type        = string
}

variable "compartment_id" {
  description = "OCID of the compartment that holds the VPN gateway."
  type        = string
}

variable "public_key" {
  description = "Public half of the API key Yuzu signs its requests with."
  type        = string
}
