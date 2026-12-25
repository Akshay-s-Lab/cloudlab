output "tunnel_endpoints" {
  description = "Oracle's public address for each tunnel, keyed by tunnel CIDR."
  value = {
    for index, tunnel in oci_core_ipsec_connection_tunnel_management.this :
    var.tunnel_cidrs[index] => tunnel.vpn_ip
  }
}
