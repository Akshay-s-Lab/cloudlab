resource "oci_core_drg" "this" {
  compartment_id = var.compartment_id
  display_name   = var.display_name
}

resource "oci_core_drg_route_distribution" "tunnels" {
  drg_id            = oci_core_drg.this.id
  display_name      = "${var.display_name}-tunnels"
  distribution_type = "IMPORT"
}

resource "oci_core_drg_route_distribution_statement" "tunnels" {
  drg_route_distribution_id = oci_core_drg_route_distribution.tunnels.id
  action                    = "ACCEPT"
  priority                  = 1

  match_criteria {
    match_type      = "DRG_ATTACHMENT_TYPE"
    attachment_type = "IPSEC_TUNNEL"
  }
}

resource "oci_core_drg_route_table" "vcn" {
  drg_id                           = oci_core_drg.this.id
  display_name                     = "${var.display_name}-vcn"
  import_drg_route_distribution_id = oci_core_drg_route_distribution.tunnels.id
  is_ecmp_enabled                  = true

  depends_on = [oci_core_drg_route_distribution_statement.tunnels]
}

resource "oci_core_drg_attachment" "vcn" {
  drg_id             = oci_core_drg.this.id
  display_name       = var.display_name
  drg_route_table_id = oci_core_drg_route_table.vcn.id

  network_details {
    id   = var.vcn_id
    type = "VCN"
  }
}

resource "oci_core_cpe" "peer" {
  compartment_id = var.compartment_id
  display_name   = var.display_name
  ip_address     = var.peer_public_ip
}

resource "oci_core_ipsec" "this" {
  compartment_id = var.compartment_id
  cpe_id         = oci_core_cpe.peer.id
  drg_id         = oci_core_drg.this.id
  display_name   = var.display_name
  static_routes  = var.peer_cidrs
}

data "oci_core_ipsec_connection_tunnels" "this" {
  ipsec_id = oci_core_ipsec.this.id
}

locals {
  tunnel_ids = sort(data.oci_core_ipsec_connection_tunnels.this.ip_sec_connection_tunnels[*].id)
}

resource "oci_core_ipsec_connection_tunnel_management" "this" {
  count = 2

  ipsec_id      = oci_core_ipsec.this.id
  tunnel_id     = local.tunnel_ids[count.index]
  display_name  = "${var.display_name}-${count.index + 1}"
  routing       = "BGP"
  ike_version   = "V2"
  shared_secret = var.shared_secret

  bgp_session_info {
    customer_bgp_asn      = tostring(var.peer_asn)
    customer_interface_ip = "${cidrhost(var.tunnel_cidrs[count.index], 1)}/30"
    oracle_interface_ip   = "${cidrhost(var.tunnel_cidrs[count.index], 2)}/30"
  }
}
