output "github_trust" {
  description = "Domain URL and OAuth client each workflow exchanges its GitHub token with."
  value = {
    tenancy_1 = module.tenancy_1.client
    tenancy_2 = module.tenancy_2.client
  }
  sensitive = true
}
