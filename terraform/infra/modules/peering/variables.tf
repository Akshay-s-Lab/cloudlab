variable "tenancy_1_ocid" {
  type = string
}

variable "tenancy_1_compartment_ocid" {
  type = string
}

variable "tenancy_1_vcn_id" {
  type = string
}

variable "tenancy_1_vcn_cidr" {
  type = string
}

variable "tenancy_1_vcn_ipv6_cidr" {
  type = string
}

variable "tenancy_1_subnet_cidr" {
  type = string
}

variable "tenancy_2_ocid" {
  type = string
}

variable "tenancy_2_compartment_ocid" {
  type = string
}

variable "tenancy_2_vcn_id" {
  type = string
}

variable "tenancy_2_vcn_cidr" {
  type = string
}

variable "tenancy_2_vcn_ipv6_cidr" {
  type = string
}

variable "tenancy_2_subnet_cidr" {
  type = string
}

variable "requestor_group_name" {
  type = string
}

variable "requestor_group_ocid" {
  type = string
}

variable "tenancy_1_vpn_gateway_id" {
  type = string
}

variable "tenancy_2_vpn_gateway_id" {
  type = string
}

variable "vpn_cidrs" {
  type = list(string)
}
