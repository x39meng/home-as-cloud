# =============================================================================
# Outputs — values needed after terraform apply
# =============================================================================

output "tunnel_id" {
  description = "The Cloudflare Tunnel ID"
  value       = cloudflare_zero_trust_tunnel_cloudflared.home_tunnel.id
}

output "tunnel_token" {
  description = "The token used by cloudflared to authenticate with this tunnel"
  value       = data.cloudflare_zero_trust_tunnel_cloudflared_token.home_tunnel_token.token
  sensitive   = true
}

output "tunnel_name" {
  description = "The name of the tunnel"
  value       = cloudflare_zero_trust_tunnel_cloudflared.home_tunnel.name
}

output "cloudflared_docker_run_command" {
  description = "Docker command to run cloudflared (Linux)"
  value       = "docker run -d --name cloudflared --restart unless-stopped cloudflare/cloudflared:latest tunnel --no-autoupdate run --token $(terraform output -raw tunnel_token)"
  sensitive   = false
}

output "cloudflared_windows_service_command" {
  description = "PowerShell command to install cloudflared as a Windows service"
  value       = "cloudflared service install $(terraform output -raw tunnel_token)"
  sensitive   = false
}
