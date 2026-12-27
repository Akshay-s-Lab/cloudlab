resource "oci_identity_user" "this" {
  compartment_id = var.tenancy_id
  name           = "home-vpn"
  description    = "Recreates the VPN connections to home when the home address changes."
  email          = "home-vpn@kakatkarakshay.dev"
}

resource "oci_identity_user_capabilities_management" "this" {
  user_id                      = oci_identity_user.this.id
  can_use_api_keys             = true
  can_use_auth_tokens          = false
  can_use_console_password     = false
  can_use_customer_secret_keys = false
  can_use_smtp_credentials     = false
}

resource "oci_identity_api_key" "this" {
  user_id   = oci_identity_user.this.id
  key_value = var.public_key
}

resource "oci_identity_group" "this" {
  compartment_id = var.tenancy_id
  name           = "home-vpn"
  description    = "Manages the VPN connections to home."
}

resource "oci_identity_user_group_membership" "this" {
  group_id = oci_identity_group.this.id
  user_id  = oci_identity_user.this.id
}

resource "oci_identity_policy" "this" {
  compartment_id = var.tenancy_id
  name           = "home-vpn"
  description    = "Lets Yuzu repair the VPN connections to home."
  statements = [
    "Allow group ${oci_identity_group.this.name} to manage ipsec-connections in compartment id ${var.compartment_id}",
    "Allow group ${oci_identity_group.this.name} to manage cpes in compartment id ${var.compartment_id}",
    "Allow group ${oci_identity_group.this.name} to use drgs in compartment id ${var.compartment_id}",
  ]
}
