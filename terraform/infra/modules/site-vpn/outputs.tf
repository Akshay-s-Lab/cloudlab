output "gateway_id" {
  description = "Gateway ID, available once the gateway is attached to the VCN."
  value       = oci_core_drg_attachment.vcn.drg_id
}

output "tunnel_endpoints" {
  description = "Oracle's public address for each tunnel, keyed by tunnel CIDR."
  value       = module.connection.tunnel_endpoints
}

output "tunnel_route_table_id" {
  description = "Route table for every tunnel of this gateway."
  value       = oci_core_drg_route_table.tunnels.id
}
