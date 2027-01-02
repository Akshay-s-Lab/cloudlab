data "terraform_remote_state" "infra" {
  backend = "oci"

  config = {
    bucket              = "cloudlab-terraform-state"
    namespace           = "bms1yohq0tse"
    key                 = "cloudlab/terraform.tfstate"
    region              = var.oci_region
    auth                = "SecurityToken"
    config_file_profile = "tenancy-1"
  }
}

locals {
  infra = data.terraform_remote_state.infra.outputs
}
