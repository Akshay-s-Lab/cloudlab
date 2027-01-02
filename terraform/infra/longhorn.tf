resource "infisical_secret_folder" "longhorn" {
  project_id       = infisical_project.cloudlab.id
  environment_slug = var.infisical_environment_slug
  folder_path      = "/platform"
  name             = "longhorn"
  description      = "Key that Longhorn encrypts volumes and their backups with."
}

resource "infisical_secret" "longhorn_encryption_key" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.longhorn.path
  name         = "ENCRYPTION_KEY"
  value        = var.longhorn_encryption_key
}
