locals {
  shared_attachment_types = { VCN = 1, IPSEC_TUNNEL = 2 }
}

resource "oci_core_drg_route_distribution" "tenancy_1" {
  provider = oci.tenancy_1

  drg_id            = var.tenancy_1_gateway_id
  display_name      = "cloudlab-peer-gateway"
  distribution_type = "IMPORT"
}

resource "oci_core_drg_route_distribution_statement" "tenancy_1" {
  provider = oci.tenancy_1
  for_each = local.shared_attachment_types

  drg_route_distribution_id = oci_core_drg_route_distribution.tenancy_1.id
  action                    = "ACCEPT"
  priority                  = each.value

  match_criteria {
    match_type      = "DRG_ATTACHMENT_TYPE"
    attachment_type = each.key
  }
}

resource "oci_core_drg_route_table" "tenancy_1" {
  provider = oci.tenancy_1

  drg_id                           = var.tenancy_1_gateway_id
  display_name                     = "cloudlab-peer-gateway"
  import_drg_route_distribution_id = oci_core_drg_route_distribution.tenancy_1.id
  is_ecmp_enabled                  = true

  depends_on = [oci_core_drg_route_distribution_statement.tenancy_1]
}

resource "oci_core_drg_attachment_management" "tenancy_1" {
  provider = oci.tenancy_1

  compartment_id     = var.tenancy_1_compartment_ocid
  drg_id             = var.tenancy_1_gateway_id
  attachment_type    = "REMOTE_PEERING_CONNECTION"
  network_id         = oci_core_remote_peering_connection.requestor.id
  display_name       = "cloudlab-requestor"
  drg_route_table_id = oci_core_drg_route_table.tenancy_1.id
}

resource "oci_core_drg_route_distribution" "tenancy_2" {
  provider = oci.tenancy_2

  drg_id            = var.tenancy_2_gateway_id
  display_name      = "cloudlab-peer-gateway"
  distribution_type = "IMPORT"
}

resource "oci_core_drg_route_distribution_statement" "tenancy_2" {
  provider = oci.tenancy_2
  for_each = local.shared_attachment_types

  drg_route_distribution_id = oci_core_drg_route_distribution.tenancy_2.id
  action                    = "ACCEPT"
  priority                  = each.value

  match_criteria {
    match_type      = "DRG_ATTACHMENT_TYPE"
    attachment_type = each.key
  }
}

resource "oci_core_drg_route_table" "tenancy_2" {
  provider = oci.tenancy_2

  drg_id                           = var.tenancy_2_gateway_id
  display_name                     = "cloudlab-peer-gateway"
  import_drg_route_distribution_id = oci_core_drg_route_distribution.tenancy_2.id
  is_ecmp_enabled                  = true

  depends_on = [oci_core_drg_route_distribution_statement.tenancy_2]
}

resource "oci_core_drg_attachment_management" "tenancy_2" {
  provider = oci.tenancy_2

  compartment_id     = var.tenancy_2_compartment_ocid
  drg_id             = var.tenancy_2_gateway_id
  attachment_type    = "REMOTE_PEERING_CONNECTION"
  network_id         = oci_core_remote_peering_connection.acceptor.id
  display_name       = "cloudlab-acceptor"
  drg_route_table_id = oci_core_drg_route_table.tenancy_2.id
}
