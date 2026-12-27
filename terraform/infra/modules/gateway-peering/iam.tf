resource "oci_identity_policy" "requestor" {
  provider = oci.tenancy_1

  compartment_id = var.tenancy_1_ocid
  name           = "CloudLabGatewayPeering"
  description    = "Authorize the requestor group to peer the VPN gateways of both tenancies."
  statements = [
    "Define tenancy Acceptor as ${var.tenancy_2_ocid}",
    "Allow group ${var.requestor_group_name} to manage remote-peering-from in compartment id ${var.tenancy_1_compartment_ocid}",
    "Endorse group ${var.requestor_group_name} to manage remote-peering-to in tenancy Acceptor",
  ]
}

resource "oci_identity_policy" "acceptor" {
  provider = oci.tenancy_2

  compartment_id = var.tenancy_2_ocid
  name           = "CloudLabGatewayPeering"
  description    = "Admit the requestor group to peer the VPN gateways of both tenancies."
  statements = [
    "Define tenancy Requestor as ${var.tenancy_1_ocid}",
    "Define group RequestorGroup as ${var.requestor_group_ocid}",
    "Admit group RequestorGroup of tenancy Requestor to manage remote-peering-to in compartment id ${var.tenancy_2_compartment_ocid}",
  ]
}
