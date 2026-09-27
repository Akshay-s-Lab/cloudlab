data "cloudflare_zone" "cloudlab" {
  filter = {
    name = var.cloudflare_zone
  }
}

locals {
  cloudflare_account_id = "d78cbbb8fe6088741d7e81a3df977f80"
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
        "com.cloudflare.api.account.zone.${data.cloudflare_zone.cloudlab.id}" = "*"
      })
    },
  ]
}
