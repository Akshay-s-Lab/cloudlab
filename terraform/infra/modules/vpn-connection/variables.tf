variable "compartment_id" {
  type = string
}

variable "gateway_id" {
  type = string
}

variable "route_table_id" {
  description = "Gateway route table for traffic from the tunnels, also advertised to the peer."
  type        = string
}

variable "display_name" {
  type = string
}

variable "peer_public_ip" {
  type = string
}

variable "peer_hostname" {
  description = "Name a peer behind NAT identifies itself with. Oracle then waits for the peer to connect."
  type        = string
  default     = null
}

variable "peer_asn" {
  type = number
}

variable "peer_cidrs" {
  type = list(string)
}

variable "tunnel_cidrs" {
  description = "One /30 per tunnel. The peer takes the first address and Oracle the second."
  type        = list(string)

  validation {
    condition     = length(var.tunnel_cidrs) == 2 && alltrue([for cidr in var.tunnel_cidrs : endswith(cidr, "/30")])
    error_message = "tunnel_cidrs must contain exactly two /30 CIDRs."
  }
}

variable "shared_secret" {
  type      = string
  sensitive = true
}
