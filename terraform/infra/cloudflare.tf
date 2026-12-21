locals {
  cloudflare_account_id = var.cloudflare_account_id
}

data "cloudflare_account_api_token_permission_groups_list" "zone_read" {
  account_id = local.cloudflare_account_id
  name       = "Zone Read"
  scope      = "com.cloudflare.api.account.zone"
}

data "cloudflare_account_api_token_permission_groups_list" "dns_write" {
  account_id = local.cloudflare_account_id
  name       = "DNS Write"
  scope      = "com.cloudflare.api.account.zone"
}

resource "cloudflare_account_token" "external_dns" {
  account_id = local.cloudflare_account_id
  name       = "cloudlab-external-dns"

  policies = [
    {
      effect = "allow"
      permission_groups = [
        { id = data.cloudflare_account_api_token_permission_groups_list.zone_read.result[0].id },
        { id = data.cloudflare_account_api_token_permission_groups_list.dns_write.result[0].id },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.zone.${var.cloudflare_zone_id}" = "*"
      })
    },
  ]
}

locals {
  fuyu_forward_auth_hosts = [
    "altmount.kakatkarakshay.dev",
    "bazarr.kakatkarakshay.dev",
    "biscuit.kakatkarakshay.dev",
    "cleanuparr.kakatkarakshay.dev",
    "infinidysk.kakatkarakshay.dev",
    "prowlarr.kakatkarakshay.dev",
    "qbittorrent.kakatkarakshay.dev",
    "radarr.kakatkarakshay.dev",
    "requests.kakatkarakshay.dev",
    "romarr.kakatkarakshay.dev",
    "rusk.kakatkarakshay.dev",
    "sabnzbd.kakatkarakshay.dev",
    "sonarr-anime.kakatkarakshay.dev",
    "sonarr.kakatkarakshay.dev",
  ]
}

resource "cloudflare_ruleset" "cache_settings" {
  zone_id = var.cloudflare_zone_id
  name    = "Cache rules"
  kind    = "zone"
  phase   = "http_request_cache_settings"

  rules = [
    {
      ref         = "jellyfin_images"
      description = "Cache Jellyfin artwork, whose URLs change with the image tag"
      expression  = "(http.host eq \"jellyfin.kakatkarakshay.dev\" and lower(http.request.uri.path) contains \"/images/\")"
      action      = "set_cache_settings"
      action_parameters = {
        cache = true
        edge_ttl = {
          mode    = "override_origin"
          default = 2592000
        }
        browser_ttl = {
          mode = "respect_origin"
        }
      }
      enabled = true
    },
    {
      ref         = "fuyu_forward_auth_bypass"
      description = "Never cache apps behind Authentik forward auth, so cached responses cannot skip the sign-in"
      expression  = "(http.host in {${join(" ", formatlist("\"%s\"", local.fuyu_forward_auth_hosts))}})"
      action      = "set_cache_settings"
      action_parameters = {
        cache = false
      }
      enabled = true
    },
  ]
}
