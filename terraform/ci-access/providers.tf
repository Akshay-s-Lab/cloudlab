# Applied by hand with an administrator's profiles, so CI cannot change its own access.
provider "oci" {
  alias = "tenancy_1"

  config_file_profile = var.tenancy_1_profile
  region              = var.oci_region
}

provider "oci" {
  alias = "tenancy_2"

  config_file_profile = var.tenancy_2_profile
  region              = var.oci_region
}
