output "client" {
  description = "Domain URL and credentials of the OAuth client."
  value = {
    domain_url    = trimsuffix(local.domain_url, ":443")
    client_id     = oci_identity_domains_app.this.name
    client_secret = oci_identity_domains_app.this.client_secret
  }
  sensitive = true
}
