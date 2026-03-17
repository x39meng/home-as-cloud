# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [1.0.0] - 2026-03-16

### Added
- Cloudflare Tunnel with enforced `tunnel_secret` for reproducible deployments.
- CIDR route for home network access via WARP.
- Gateway network policies (allow by email + catch-all block).
- Device enrollment policy restricted to allowed emails.
- Automated split tunnel configuration (removes `192.168.0.0/16` from WARP exclude list).
- Windows native service and Linux Docker support for `cloudflared`.
- Setup and deploy shell scripts.
- Comprehensive README with troubleshooting guide.
