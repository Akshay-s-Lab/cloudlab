module "tenancy_1_home_vpn" {
  source = "./modules/vpn-connection"

  compartment_id = var.tenancy_1_compartment_ocid
  gateway_id     = module.tenancy_1_fuyu_vpn.gateway_id
  display_name   = "cloudlab-home"
  peer_public_ip = var.home_public_ip
  peer_hostname  = var.home_hostname
  peer_asn       = var.home_asn
  peer_cidrs     = var.vpn_cidrs
  tunnel_cidrs   = ["192.168.51.20/30", "192.168.51.24/30"]
  shared_secret  = var.tenancy_1_home_vpn_secret

  providers = {
    oci = oci.tenancy_1
  }
}

module "tenancy_2_home_vpn" {
  source = "./modules/vpn-connection"

  compartment_id = var.tenancy_2_compartment_ocid
  gateway_id     = module.tenancy_2_fuyu_vpn.gateway_id
  display_name   = "cloudlab-home"
  peer_public_ip = var.home_public_ip
  peer_hostname  = var.home_hostname
  peer_asn       = var.home_asn
  peer_cidrs     = var.vpn_cidrs
  tunnel_cidrs   = ["192.168.51.28/30", "192.168.51.32/30"]
  shared_secret  = var.tenancy_2_home_vpn_secret

  providers = {
    oci = oci.tenancy_2
  }
}
