resource "oci_core_remote_peering_connection" "acceptor" {
  provider = oci.tenancy_2

  compartment_id = var.tenancy_2_compartment_ocid
  drg_id         = var.tenancy_2_gateway_id
  display_name   = "cloudlab-acceptor"
}

resource "oci_core_remote_peering_connection" "requestor" {
  provider = oci.tenancy_1

  compartment_id   = var.tenancy_1_compartment_ocid
  drg_id           = var.tenancy_1_gateway_id
  display_name     = "cloudlab-requestor"
  peer_id          = oci_core_remote_peering_connection.acceptor.id
  peer_region_name = var.region

  depends_on = [
    oci_identity_policy.requestor,
    oci_identity_policy.acceptor,
  ]
}
