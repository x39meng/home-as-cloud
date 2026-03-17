# =============================================================================
# Device & WARP Settings
# =============================================================================

# Gateway configuration — managed settings
# NOTE: Gateway proxy (TCP/UDP) must be enabled manually in the dashboard:
#   https://one.dash.cloudflare.com → Settings → Network → Firewall
#   Enable "Proxy" with TCP and UDP checked
resource "cloudflare_zero_trust_gateway_settings" "gateway_settings" {
  account_id = var.cloudflare_account_id

  settings = {
    activity_log = {
      enabled = false
    }
  }
}

# =============================================================================
# Device Enrollment — who can connect WARP to your Zero Trust org
# =============================================================================

# Allow only your email(s) to enroll devices
resource "cloudflare_zero_trust_access_policy" "warp_enrollment_policy" {
  account_id = var.cloudflare_account_id
  name       = "Allow personal devices"
  decision   = "allow"

  include = [
    for email in var.allowed_emails : {
      email = {
        email = email
      }
    }
  ]
}

# =============================================================================
# Split Tunnel Configuration
# =============================================================================
# By default, WARP excludes RFC1918 addresses (192.168.x.x, 10.x.x.x, etc.)
# from being routed through Cloudflare. We REMOVE 192.168.0.0/16 from
# the exclude list so that traffic to your home network goes through the tunnel.

resource "cloudflare_zero_trust_device_default_profile" "default_profile" {
  account_id = var.cloudflare_account_id

  # Most of these are Cloudflare defaults. 
  # We specifically omit 192.168.0.0/16 to allow home network routing.
  exclude = [
    { address = "10.0.0.0/8" },
    { address = "100.64.0.0/10" },
    { address = "169.254.0.0/16", description = "DHCP Unspecified" },
    { address = "172.16.0.0/12" },
    { address = "192.0.0.0/24" },
    { address = "224.0.0.0/24" },
    { address = "240.0.0.0/4" },
    { address = "255.255.255.255/32", description = "DHCP Broadcast" },
    { address = "fd00::/8" },
    { address = "fe80::/10", description = "IPv6 Link Local" },
    { address = "ff01::/16" },
    { address = "ff02::/16" },
    { address = "ff03::/16" },
    { address = "ff04::/16" },
    { address = "ff05::/16" },
  ]
}
