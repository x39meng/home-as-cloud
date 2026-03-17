# =============================================================================
# Cloudflare Account & Auth
# =============================================================================

variable "cloudflare_account_id" {
  description = "Your Cloudflare account ID (found in the dashboard URL or Overview page)"
  type        = string
}

variable "cloudflare_api_token" {
  description = "API token with Tunnel, Access, Zero Trust, and DNS permissions"
  type        = string
  sensitive   = true
}

# =============================================================================
# Identity & Access
# =============================================================================

variable "allowed_emails" {
  description = "List of email addresses allowed to enroll devices and access the network"
  type        = list(string)
}

# =============================================================================
# Network Configuration
# =============================================================================

variable "home_network_cidr" {
  description = "The CIDR range of your home network to expose through the tunnel"
  type        = string
  default     = "192.168.0.0/24"
}

variable "tunnel_name" {
  description = "Name for the Cloudflare Tunnel"
  type        = string
  default     = "home-network-tunnel"
}

variable "tunnel_secret" {
  description = "32-byte base64 encoded secret for the tunnel"
  type        = string
  sensitive   = true
}
