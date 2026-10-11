variable "downloads_wif_credentials" {
  description = "Google external-account credential configuration for read-only Drive downloads."
  type        = string
  sensitive   = true

  validation {
    condition     = can(jsondecode(var.downloads_wif_credentials).service_account_impersonation_url) && try(jsondecode(var.downloads_wif_credentials).type == "external_account", false)
    error_message = "Provide an external_account WIF configuration with service account impersonation."
  }
}

resource "infisical_secret_folder" "downloads" {
  project_id       = infisical_project.cloudlab.id
  environment_slug = var.infisical_environment_slug
  folder_path      = infisical_secret_folder.apps.path
  name             = "downloads"
}

resource "infisical_secret" "downloads_wif_credentials" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.downloads.path
  name         = "WIF_CREDENTIALS"
  value        = var.downloads_wif_credentials
}
