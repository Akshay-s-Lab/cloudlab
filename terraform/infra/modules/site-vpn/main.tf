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

resource "oci_core_drg_route_distribution_statement" "peer_gateway" {
  drg_route_distribution_id = oci_core_drg_route_distribution.tunnels.id
  action                    = "ACCEPT"
  priority                  = 2

  match_criteria {
    match_type      = "DRG_ATTACHMENT_TYPE"
    attachment_type = "REMOTE_PEERING_CONNECTION"
  }
}

resource "oci_core_drg_route_table" "vcn" {
  drg_id                           = oci_core_drg.this.id
  display_name                     = "${var.display_name}-vcn"
  import_drg_route_distribution_id = oci_core_drg_route_distribution.tunnels.id
  is_ecmp_enabled                  = true

  depends_on = [
    oci_core_drg_route_distribution_statement.tunnels,
    oci_core_drg_route_distribution_statement.peer_gateway,
  ]
}

resource "oci_core_drg_route_distribution" "networks" {
  drg_id            = oci_core_drg.this.id
  display_name      = "${var.display_name}-networks"
  distribution_type = "IMPORT"
}

resource "oci_core_drg_route_distribution_statement" "networks" {
  for_each = { VCN = 1, REMOTE_PEERING_CONNECTION = 2 }

  drg_route_distribution_id = oci_core_drg_route_distribution.networks.id
  action                    = "ACCEPT"
  priority                  = each.value

  match_criteria {
    match_type      = "DRG_ATTACHMENT_TYPE"
    attachment_type = each.key
  }
}

resource "oci_core_drg_route_table" "tunnels" {
  drg_id                           = oci_core_drg.this.id
  display_name                     = "${var.display_name}-tunnels"
  import_drg_route_distribution_id = oci_core_drg_route_distribution.networks.id

  depends_on = [oci_core_drg_route_distribution_statement.networks]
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

module "connection" {
  source = "../vpn-connection"

  compartment_id = var.compartment_id
  gateway_id     = oci_core_drg.this.id
  route_table_id = oci_core_drg_route_table.tunnels.id
  display_name   = var.display_name
  peer_public_ip = var.peer_public_ip
  peer_asn       = var.peer_asn
  peer_cidrs     = var.peer_cidrs
  tunnel_cidrs   = var.tunnel_cidrs
  shared_secret  = var.shared_secret
}

moved {
  from = oci_core_cpe.peer
  to   = module.connection.oci_core_cpe.peer
}

moved {
  from = oci_core_ipsec.this
  to   = module.connection.oci_core_ipsec.this
}

moved {
  from = oci_core_ipsec_connection_tunnel_management.this
  to   = module.connection.oci_core_ipsec_connection_tunnel_management.this
}
