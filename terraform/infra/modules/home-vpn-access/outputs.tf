output "user_id" {
  description = "OCID of the user Yuzu acts as."
  value       = oci_identity_user.this.id
}
