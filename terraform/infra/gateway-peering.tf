module "gateway_peering" {
  source = "./modules/gateway-peering"

  region = var.oci_region

  tenancy_1_ocid             = var.tenancy_1_ocid
  tenancy_1_compartment_ocid = var.tenancy_1_compartment_ocid
  tenancy_1_gateway_id       = module.tenancy_1_fuyu_vpn.gateway_id

  tenancy_2_ocid             = var.tenancy_2_ocid
  tenancy_2_compartment_ocid = var.tenancy_2_compartment_ocid
  tenancy_2_gateway_id       = module.tenancy_2_fuyu_vpn.gateway_id

  requestor_group_name = var.requestor_group_name
  requestor_group_ocid = data.oci_identity_groups.requestor.groups[0].id

  providers = {
    oci.tenancy_1 = oci.tenancy_1
    oci.tenancy_2 = oci.tenancy_2
  }
}
