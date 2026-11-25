resource "infisical_secret_folder" "observability" {
  project_id       = infisical_project.cloudlab.id
  environment_slug = var.infisical_environment_slug
  folder_path      = "/platform"
  name             = "observability"
}

resource "infisical_secret_folder" "oauth2_proxy" {
  project_id       = infisical_project.cloudlab.id
  environment_slug = var.infisical_environment_slug
  folder_path      = "/platform"
  name             = "oauth2-proxy"
}

resource "infisical_secret_folder" "authentik" {
  project_id       = infisical_project.cloudlab.id
  environment_slug = var.infisical_environment_slug
  folder_path      = "/platform"
  name             = "authentik"
  description      = "authentik server secret key and bootstrap credentials."
}

resource "infisical_secret_folder" "github_packages" {
  project_id       = infisical_project.cloudlab.id
  environment_slug = var.infisical_environment_slug
  folder_path      = "/platform"
  name             = "github-packages"
}

resource "infisical_secret_folder" "apps" {
  project_id       = infisical_project.cloudlab.id
  environment_slug = var.infisical_environment_slug
  folder_path      = "/"
  name             = "apps"
}

resource "infisical_secret_folder" "codex_lb" {
  project_id       = infisical_project.cloudlab.id
  environment_slug = var.infisical_environment_slug
  folder_path      = infisical_secret_folder.apps.path
  name             = "codex-lb"
}

resource "infisical_secret" "idrive_access_key_id" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.idrive_credentials.path
  name         = "ACCESS_KEY_ID"
  value        = var.idrive_access_key_id
}

resource "infisical_secret" "idrive_secret_access_key" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.idrive_credentials.path
  name         = "ACCESS_SECRET_KEY"
  value        = var.idrive_secret_access_key
}

resource "infisical_secret" "idrive_e2_endpoint" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.idrive_credentials.path
  name         = "E2_ENDPOINT"
  value        = var.idrive_e2_endpoint
}

resource "infisical_secret" "loki_bucket" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.observability.path
  name         = "LOKI_BUCKET"
  value        = var.loki_bucket
}

resource "infisical_secret" "thanos_bucket" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.observability.path
  name         = "THANOS_BUCKET"
  value        = var.thanos_bucket
}

resource "infisical_secret" "oauth2_client_id" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.oauth2_proxy.path
  name         = "CLIENT_ID"
  value        = var.oauth2_client_id
}

resource "infisical_secret" "oauth2_client_secret" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.oauth2_proxy.path
  name         = "CLIENT_SECRET"
  value        = var.oauth2_client_secret
}

resource "random_bytes" "oauth2_proxy_cookie_secret" {
  length = 24
}

resource "infisical_secret" "oauth2_cookie_secret" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.oauth2_proxy.path
  name         = "COOKIE_SECRET"
  value        = random_bytes.oauth2_proxy_cookie_secret.base64
}

resource "infisical_secret" "oauth2_restricted_user_access" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.oauth2_proxy.path
  name         = "RESTRICTED_USER_ACCESS"
  value        = var.oauth2_authorized_emails
}

resource "infisical_secret" "authentik_secret_key" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.authentik.path
  name         = "SECRET_KEY"
  value        = var.authentik_secret_key
}

resource "infisical_secret" "authentik_root_email" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.authentik.path
  name         = "ROOT_EMAIL"
  value        = var.authentik_root_email
}

resource "infisical_secret" "authentik_google_client_id" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.authentik.path
  name         = "GOOGLE_CLIENT_ID"
  value        = var.oauth2_client_id
}

resource "infisical_secret" "authentik_google_client_secret" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.authentik.path
  name         = "GOOGLE_CLIENT_SECRET"
  value        = var.oauth2_client_secret
}

resource "random_password" "authentik_bootstrap_password" {
  length  = 32
  special = false
}

resource "infisical_secret" "authentik_bootstrap_password" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.authentik.path
  name         = "BOOTSTRAP_PASSWORD"
  value        = random_password.authentik_bootstrap_password.result
}

resource "random_password" "authentik_bootstrap_token" {
  length  = 60
  special = false
}

resource "infisical_secret" "authentik_bootstrap_token" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.authentik.path
  name         = "BOOTSTRAP_TOKEN"
  value        = random_password.authentik_bootstrap_token.result
}

resource "infisical_secret" "github_packages_username" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.github_packages.path
  name         = "USERNAME"
  value        = var.github_packages_username
}

resource "infisical_secret" "github_packages_token" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.github_packages.path
  name         = "TOKEN"
  value        = var.github_packages_token
}

resource "infisical_secret" "codex_lb_encryption_key" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.codex_lb.path
  name         = "ENCRYPTION_KEY"
  value        = var.codex_lb_encryption_key
}

resource "infisical_secret_folder" "headlamp" {
  project_id       = infisical_project.cloudlab.id
  environment_slug = var.infisical_environment_slug
  folder_path      = "/platform"
  name             = "headlamp"
  description      = "Kubeconfig for the homelab cluster, reached over the tailnet."
}

resource "infisical_secret" "headlamp_homelab_kubeconfig" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.headlamp.path
  name         = "HOMELAB_KUBECONFIG"
  value        = var.headlamp_homelab_kubeconfig
}

resource "infisical_secret_folder" "thanos" {
  project_id       = infisical_project.cloudlab.id
  environment_slug = var.infisical_environment_slug
  folder_path      = infisical_secret_folder.observability.path
  name             = "thanos"
}

resource "infisical_secret" "thanos_ca_cert" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.thanos.path
  name         = "CA_CERT"
  value        = tls_self_signed_cert.thanos_ca.cert_pem
}

resource "infisical_secret_folder" "loki" {
  project_id       = infisical_project.cloudlab.id
  environment_slug = var.infisical_environment_slug
  folder_path      = infisical_secret_folder.observability.path
  name             = "loki"
}

resource "infisical_secret" "loki_ca_cert" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.loki.path
  name         = "CA_CERT"
  value        = tls_self_signed_cert.loki_ca.cert_pem
}

resource "infisical_secret_folder" "netbird" {
  project_id       = infisical_project.cloudlab.id
  environment_slug = var.infisical_environment_slug
  folder_path      = infisical_secret_folder.apps.path
  name             = "netbird"
}

resource "random_bytes" "netbird_datastore_encryption_key" {
  length = 32
}

resource "infisical_secret" "netbird_datastore_encryption_key" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.netbird.path
  name         = "DATASTORE_ENCRYPTION_KEY"
  value        = random_bytes.netbird_datastore_encryption_key.base64
}

resource "random_password" "netbird_relay_auth_secret" {
  length  = 64
  special = false
}

resource "infisical_secret" "netbird_relay_auth_secret" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.netbird.path
  name         = "RELAY_AUTH_SECRET"
  value        = random_password.netbird_relay_auth_secret.result
}

resource "random_id" "netbird_idp_session_cookie_encryption_key" {
  byte_length = 16
}

resource "infisical_secret" "netbird_idp_session_cookie_encryption_key" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.netbird.path
  name         = "IDP_SESSION_COOKIE_ENCRYPTION_KEY"
  value        = random_id.netbird_idp_session_cookie_encryption_key.hex
}

resource "random_password" "authentik_netbird_client_secret" {
  length  = 64
  special = false
}

resource "infisical_secret" "authentik_netbird_client_secret" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.authentik.path
  name         = "NETBIRD_CLIENT_SECRET"
  value        = random_password.authentik_netbird_client_secret.result
}

resource "random_password" "authentik_jellyfin_client_secret" {
  length  = 64
  special = false
}

resource "infisical_secret" "authentik_jellyfin_client_secret" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.authentik.path
  name         = "JELLYFIN_CLIENT_SECRET"
  value        = random_password.authentik_jellyfin_client_secret.result
}

resource "infisical_secret_folder" "github_actions" {
  project_id       = infisical_project.cloudlab.id
  environment_slug = var.infisical_environment_slug
  folder_path      = "/platform"
  name             = "github-actions"
}

resource "infisical_secret" "github_actions_app_id" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.github_actions.path
  name         = "APP_ID"
  value        = var.github_actions_app_id
}

resource "infisical_secret" "github_actions_installation_id" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.github_actions.path
  name         = "INSTALLATION_ID"
  value        = var.github_actions_installation_id
}

resource "infisical_secret" "github_actions_app_private_key" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.github_actions.path
  name         = "PRIVATE_KEY"
  value        = var.github_actions_app_private_key
}

resource "infisical_secret_folder" "kite_relay" {
  project_id       = infisical_project.cloudlab.id
  environment_slug = var.infisical_environment_slug
  folder_path      = infisical_secret_folder.apps.path
  name             = "kite-relay"
}

resource "infisical_secret" "kite_relay_key" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.kite_relay.path
  name         = "RELAY_KEY"
  value        = var.kite_relay_key
}

resource "infisical_secret_folder" "gp_vpn" {
  project_id       = infisical_project.cloudlab.id
  environment_slug = var.infisical_environment_slug
  folder_path      = infisical_secret_folder.apps.path
  name             = "gp-vpn"
}

resource "infisical_secret" "gp_vpn_telegram_bot_token" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.gp_vpn.path
  name         = "TELEGRAM_BOT_TOKEN"
  value        = var.gp_vpn_telegram_bot_token
}

resource "infisical_secret" "gp_vpn_telegram_chat_id" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.gp_vpn.path
  name         = "TELEGRAM_CHAT_ID"
  value        = var.gp_vpn_telegram_chat_id
}

resource "random_password" "gp_vpn_broker_token" {
  length  = 48
  special = false
}

resource "infisical_secret" "gp_vpn_broker_token" {
  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.gp_vpn.path
  name         = "BROKER_TOKEN"
  value        = random_password.gp_vpn_broker_token.result
}

resource "infisical_secret" "gp_vpn_netbird_setup_key" {
  for_each = nonsensitive(toset(keys(var.gp_vpn_netbird_setup_keys)))

  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.gp_vpn.path
  name         = "NETBIRD_SETUP_KEY_${upper(replace(each.key, "-", "_"))}"
  value        = var.gp_vpn_netbird_setup_keys[each.key]
}

resource "infisical_secret_folder" "obsidian" {
  project_id       = infisical_project.cloudlab.id
  environment_slug = var.infisical_environment_slug
  folder_path      = infisical_secret_folder.apps.path
  name             = "obsidian"
  description      = "CouchDB credentials for Obsidian Self-hosted LiveSync."
}

resource "random_password" "obsidian" {
  for_each = toset(["COUCHDB_ADMIN_PASSWORD", "COUCHDB_COOKIE_AUTH_SECRET", "COUCHDB_ERLANG_COOKIE", "LIVESYNC_PASSWORD"])

  length  = 40
  special = false
}

resource "infisical_secret" "obsidian" {
  for_each = random_password.obsidian

  workspace_id = infisical_project.cloudlab.id
  env_slug     = var.infisical_environment_slug
  folder_path  = infisical_secret_folder.obsidian.path
  name         = each.key
  value        = each.value.result
}
