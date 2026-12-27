resource "oci_core_cpe" "peer" {
  compartment_id = var.compartment_id
  display_name   = var.display_name
  ip_address     = var.peer_public_ip
}

resource "oci_core_ipsec" "this" {
  compartment_id = var.compartment_id
  cpe_id         = oci_core_cpe.peer.id
  drg_id         = var.gateway_id
  display_name   = var.display_name
  static_routes  = var.peer_cidrs

  cpe_local_identifier      = var.peer_hostname
  cpe_local_identifier_type = var.peer_hostname == null ? null : "HOSTNAME"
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

  oracle_can_initiate = var.peer_hostname == null ? null : "RESPONDER_ONLY"

  bgp_session_info {
    customer_bgp_asn      = tostring(var.peer_asn)
    customer_interface_ip = "${cidrhost(var.tunnel_cidrs[count.index], 1)}/30"
    oracle_interface_ip   = "${cidrhost(var.tunnel_cidrs[count.index], 2)}/30"
  }

  # Oracle only accepts the first key renewal with the group of the IKE session, which is GROUP20.
  phase_two_details {
    is_custom_phase_two_config  = true
    custom_encryption_algorithm = "AES_256_GCM"
    is_pfs_enabled              = true
    dh_group                    = "GROUP20"
    lifetime                    = 3600
  }

  lifecycle {
    replace_triggered_by = [oci_core_ipsec.this.id]
  }
}

resource "oci_core_drg_attachment_management" "this" {
  count = 2

  compartment_id     = var.compartment_id
  drg_id             = var.gateway_id
  attachment_type    = "IPSEC_TUNNEL"
  network_id         = local.tunnel_ids[count.index]
  display_name       = "${var.display_name}-${count.index + 1}"
  drg_route_table_id = var.route_table_id

  lifecycle {
    replace_triggered_by = [oci_core_ipsec.this.id]
  }
}
