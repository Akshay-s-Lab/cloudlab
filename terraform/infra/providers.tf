provider "oci" {
  alias = "tenancy_1"

  auth                = "SecurityToken"
  config_file_profile = "tenancy-1"
  region              = var.oci_region
}

provider "oci" {
  alias = "tenancy_2"

  auth                = "SecurityToken"
  config_file_profile = "tenancy-2"
  region              = var.oci_region
}

# Reads CLOUDFLARE_API_TOKEN from the environment.
provider "cloudflare" {}

# Uses OIDC in CI and Universal Auth for local administration.
provider "infisical" {
  host = var.infisical_host
  auth = {
    oidc      = var.infisical_auth_method == "oidc" ? {} : null
    universal = var.infisical_auth_method == "universal" ? {} : null
  }
}
