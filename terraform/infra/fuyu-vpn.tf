module "tenancy_1_fuyu_vpn" {
  source = "./modules/site-vpn"

  compartment_id = var.tenancy_1_compartment_ocid
  vcn_id         = module.tenancy_1_vcn.id
  display_name   = "cloudlab-fuyu"
  peer_public_ip = var.fuyu_public_ip
  peer_asn       = var.fuyu_asn
  peer_cidrs     = var.vpn_cidrs
  tunnel_cidrs   = ["192.168.51.0/30", "192.168.51.4/30"]
  shared_secret  = var.tenancy_1_fuyu_vpn_secret

  providers = {
    oci = oci.tenancy_1
  }
}

module "tenancy_2_fuyu_vpn" {
  source = "./modules/site-vpn"

  compartment_id = var.tenancy_2_compartment_ocid
  vcn_id         = module.tenancy_2_vcn.id
  display_name   = "cloudlab-fuyu"
  peer_public_ip = var.fuyu_public_ip
  peer_asn       = var.fuyu_asn
  peer_cidrs     = var.vpn_cidrs
  tunnel_cidrs   = ["192.168.51.8/30", "192.168.51.12/30"]
  shared_secret  = var.tenancy_2_fuyu_vpn_secret

  providers = {
    oci = oci.tenancy_2
  }
}
