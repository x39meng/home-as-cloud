# =============================================================================
# Cloudflare Tunnel — connects your home network to Cloudflare's edge
# =============================================================================

# Create a remotely-managed tunnel
resource "cloudflare_zero_trust_tunnel_cloudflared" "home_tunnel" {
  account_id    = var.cloudflare_account_id
  name          = var.tunnel_name
  tunnel_secret = var.tunnel_secret
  config_src    = "cloudflare"
}

# Read the tunnel token (used by cloudflared on your desktop to authenticate)
data "cloudflare_zero_trust_tunnel_cloudflared_token" "home_tunnel_token" {
  account_id = var.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.home_tunnel.id
}

# Configure the tunnel — catch-all route returns 404 for unmatched hostnames
# The real routing is done via the CIDR route below (private network access)
resource "cloudflare_zero_trust_tunnel_cloudflared_config" "home_tunnel_config" {
  account_id = var.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.home_tunnel.id

  config = {
    ingress = [
      {
        # Catch-all rule (required) — no public hostname needed for private network
        service = "http_status:404"
      }
    ]
  }
}

# Route your home network CIDR through the tunnel
# This tells Cloudflare: "any WARP client requesting this CIDR → send it through this tunnel"
resource "cloudflare_zero_trust_tunnel_cloudflared_route" "home_network_route" {
  account_id = var.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.home_tunnel.id
  network    = var.home_network_cidr
  comment    = "Route home network through tunnel"
}
