data "oci_identity_domains" "default" {
  compartment_id = var.tenancy_id
  display_name   = "Default"
}

data "oci_identity_groups" "administrators" {
  compartment_id = var.tenancy_id
  name           = "Administrators"
}

locals {
  domain_url     = one(data.oci_identity_domains.default.domains).url
  limited        = { for name, identity in var.identities : name => identity if !identity.administrator }
  administrators = one(data.oci_identity_groups.administrators.groups).id

  statements = {
    for name, identity in local.limited : name => concat(
      identity.read_all ? ["Allow group ${name} to read all-resources in tenancy"] : [
        "Allow group ${name} to inspect objects in tenancy where target.bucket.name = '${var.state_bucket}'"
      ],
      [
        for key in identity.written_state_keys :
        "Allow group ${name} to manage objects in tenancy where all {target.bucket.name = '${var.state_bucket}', any {target.object.name = '${key}', target.object.name = '${key}.lock'}}"
      ],
      flatten([
        for key in identity.locked_state_keys : [
          "Allow group ${name} to read objects in tenancy where all {target.bucket.name = '${var.state_bucket}', target.object.name = '${key}'}",
          "Allow group ${name} to manage objects in tenancy where all {target.bucket.name = '${var.state_bucket}', target.object.name = '${key}.lock'}",
        ]
      ]),
    )
  }
}

resource "oci_identity_domains_app" "this" {
  idcs_endpoint = local.domain_url
  schemas = [
    "urn:ietf:params:scim:schemas:oracle:idcs:App",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:OCITags",
  ]
  display_name    = "github-actions"
  description     = "Exchanges GitHub Actions tokens for short-lived OCI sessions."
  active          = true
  is_oauth_client = true
  client_type     = "confidential"
  allowed_grants  = ["client_credentials"]

  based_on_template {
    value = "CustomWebAppTemplateId"
  }
}

resource "oci_identity_domains_user" "this" {
  for_each = var.identities

  idcs_endpoint = local.domain_url
  schemas = [
    "urn:ietf:params:scim:schemas:core:2.0:User",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:userState:User",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:OCITags",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:capabilities:User",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:user:User",
  ]
  user_name = each.key

  urnietfparamsscimschemasoracleidcsextensionuser_user {
    service_user = true
  }
}

resource "oci_identity_group" "limited" {
  for_each = local.limited

  compartment_id = var.tenancy_id
  name           = each.key
  description    = "Access of the GitHub Actions identity ${each.key}."
}

resource "oci_identity_user_group_membership" "this" {
  for_each = var.identities

  group_id = each.value.administrator ? local.administrators : oci_identity_group.limited[each.key].id
  user_id  = oci_identity_domains_user.this[each.key].ocid
}

resource "oci_identity_policy" "limited" {
  for_each = local.statements

  compartment_id = var.tenancy_id
  name           = each.key
  description    = "Access of the GitHub Actions identity ${each.key}."
  statements     = each.value

  depends_on = [oci_identity_group.limited]
}

resource "oci_identity_domains_identity_propagation_trust" "github" {
  idcs_endpoint       = local.domain_url
  schemas             = ["urn:ietf:params:scim:schemas:oracle:idcs:IdentityPropagationTrust"]
  attribute_sets      = ["all"]
  name                = "github-actions"
  description         = "Maps GitHub Actions workflows to service users by repository and trigger."
  type                = "JWT"
  active              = true
  issuer              = "https://token.actions.githubusercontent.com"
  public_key_endpoint = "https://token.actions.githubusercontent.com/.well-known/jwks"
  oauth_clients       = [oci_identity_domains_app.this.name]
  subject_type        = "User"
  allow_impersonation = true

  dynamic "impersonation_service_users" {
    for_each = var.identities
    content {
      rule  = "sub eq ${impersonation_service_users.value.subject}"
      value = oci_identity_domains_user.this[impersonation_service_users.key].id
    }
  }
}
