variable "tenancy_id" {
  description = "OCID of the tenancy GitHub Actions signs in to."
  type        = string
}

variable "state_bucket" {
  description = "Bucket the state keys of the identities are in."
  type        = string
  default     = null
}

variable "identities" {
  description = "Service users keyed by name, each used by the workflows whose GitHub token has the given subject."
  type = map(object({
    subject            = string
    administrator      = optional(bool, false)
    read_all           = optional(bool, false)
    written_state_keys = optional(list(string), [])
    locked_state_keys  = optional(list(string), [])
  }))
}
