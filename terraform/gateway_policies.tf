# =============================================================================
# Gateway Network Policies
# =============================================================================
# These policies control who can reach your private network through WARP.
# Policies are evaluated in order of precedence (lowest number = highest priority).

# Allow your email(s) to access the home network
resource "cloudflare_zero_trust_gateway_policy" "allow_home_network" {
  account_id  = var.cloudflare_account_id
  name        = "Allow home network access"
  description = "Allow enrolled users to access the home network"
  precedence  = 10
  action      = "allow"
  enabled     = true

  filters = ["l4"]

  # Match traffic destined for home network
  traffic = "net.dst.ip in {${var.home_network_cidr}}"

  # Only allow specific users
  identity = join(" or ", [
    for email in var.allowed_emails : "identity.email == \"${email}\""
  ])
}

# Catch-all: block all other private network access
resource "cloudflare_zero_trust_gateway_policy" "block_private_catch_all" {
  account_id  = var.cloudflare_account_id
  name        = "Block unauthorized private network access"
  description = "Catch-all block for any unauthorized private network access"
  precedence  = 10000
  action      = "block"
  enabled     = true

  filters = ["l4"]

  # Match all RFC1918 traffic
  traffic = "net.dst.ip in {10.0.0.0/8 172.16.0.0/12 192.168.0.0/16}"
}
