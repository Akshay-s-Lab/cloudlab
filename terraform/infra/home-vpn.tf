# Yuzu keeps the current home address in a CPE of this name and repairs the tunnels when it changes.
locals {
  home_address_name = "home-address"
}

data "oci_core_cpes" "tenancy_1" {
  provider       = oci.tenancy_1
  compartment_id = var.tenancy_1_compartment_ocid
}

data "oci_core_cpes" "tenancy_2" {
  provider       = oci.tenancy_2
  compartment_id = var.tenancy_2_compartment_ocid
}

module "tenancy_1_home_vpn" {
  source = "./modules/vpn-connection"

  compartment_id = var.tenancy_1_compartment_ocid
  gateway_id     = module.tenancy_1_fuyu_vpn.gateway_id
  route_table_id = module.tenancy_1_fuyu_vpn.tunnel_route_table_id
  display_name   = "cloudlab-home"
  peer_public_ip = one([for cpe in data.oci_core_cpes.tenancy_1.cpes : cpe.ip_address if cpe.display_name == local.home_address_name])
  peer_hostname  = "home-1.lan"
  peer_asn       = var.home_asn
  peer_cidrs     = var.vpn_cidrs
  tunnel_cidrs   = ["192.168.51.20/30", "192.168.51.24/30"]
  shared_secret  = var.tenancy_1_home_vpn_secret

  providers = {
    oci = oci.tenancy_1
  }
}

module "tenancy_1_home_vpn_access" {
  source = "./modules/home-vpn-access"

  tenancy_id     = var.tenancy_1_ocid
  compartment_id = var.tenancy_1_compartment_ocid
  public_key     = file("${path.module}/home-vpn.pub.pem")

  providers = {
    oci = oci.tenancy_1
  }
}

module "tenancy_2_home_vpn" {
  source = "./modules/vpn-connection"

  compartment_id = var.tenancy_2_compartment_ocid
  gateway_id     = module.tenancy_2_fuyu_vpn.gateway_id
  route_table_id = module.tenancy_2_fuyu_vpn.tunnel_route_table_id
  display_name   = "cloudlab-home"
  peer_public_ip = one([for cpe in data.oci_core_cpes.tenancy_2.cpes : cpe.ip_address if cpe.display_name == local.home_address_name])
  peer_hostname  = "home-2.lan"
  peer_asn       = var.home_asn
  peer_cidrs     = var.vpn_cidrs
  tunnel_cidrs   = ["192.168.51.28/30", "192.168.51.32/30"]
  shared_secret  = var.tenancy_2_home_vpn_secret

  providers = {
    oci = oci.tenancy_2
  }
}

module "tenancy_2_home_vpn_access" {
  source = "./modules/home-vpn-access"

  tenancy_id     = var.tenancy_2_ocid
  compartment_id = var.tenancy_2_compartment_ocid
  public_key     = file("${path.module}/home-vpn.pub.pem")

  providers = {
    oci = oci.tenancy_2
  }
}
