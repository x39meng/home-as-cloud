# Home-as-Cloud — Cloudflare Zero Trust Home Network Access

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.2-blueviolet)](https://www.terraform.io/)
[![Cloudflare](https://img.shields.io/badge/Cloudflare-Zero%20Trust-orange)](https://www.cloudflare.com/zero-trust/)

Access your home network from **anywhere** using Cloudflare Zero Trust — completely within the **free tier**.

## Why Home-as-Cloud?

*   **100% Free**: Operates entirely within Cloudflare's Zero Trust free tier (up to 50 users). No monthly fees or credit card required.
*   **No Port Forwarding**: `cloudflared` uses an outbound-only connection. Your firewall remains closed to the public internet.
*   **No Public IP/CGNAT Friendly**: Works perfectly even if your ISP uses CGNAT or provides a dynamic IP. No DDNS scripts needed.
*   **No Domain Purchase Required**: Unlike traditional web tunnels, private network access via WARP can use Cloudflare's free `*.cloudflareaccess.com` team domain.
*   **Local AI Ready**: Perfect for securely accessing home-hosted LLMs (Ollama, LM Studio) or Image Generators (ComfyUI) from your mobile devices.

## What This Does

Your desktop (Windows or Linux) runs `cloudflared`, which creates a secure, outbound-only tunnel to Cloudflare's global network. Remote devices (phone, laptop) connect via the **WARP client** (Cloudflare One app), and traffic to your home network (e.g., `192.168.1.0/24`) is routed through the tunnel.

**Common Use Cases:**
- **Local AI**: Chat with your home **LM Studio** instance or check **ComfyUI** renders on your phone.
- **Home Lab / NAS**: Access Files, Home Assistant, or SSH into servers without exposed ports.
- **Remote Desktop**: RDP or VNC into your workstation from anywhere.

## Architecture

```
📱 Phone (WARP)  ──┐
                    ├──→ ☁️ Cloudflare Edge ──→ 🖥️ Desktop (cloudflared) ──→ 🏠 Home Network
💻 Remote PC (WARP)─┘        (Zero Trust)          (Windows or Linux)        (192.168.1.0/24)
```

**How it works:**
1. `cloudflared` on your desktop opens an outbound tunnel to Cloudflare (no port forwarding needed).
2. Cloudflare WARP on your phone encrypts all traffic and sends it to the Cloudflare Edge.
3. Cloudflare matches the destination IP against the tunnel route and forwards it through the tunnel.
4. `cloudflared` receives the packet and delivers it to the target device on your LAN.

## Prerequisites

- **Cloudflare account** (free) with a domain added to your account
- **Home PC** (Windows or Linux) that stays on and connected to your home network
- **Terraform** (installed automatically by `setup.sh`, or manually via WSL)
- **OpenSSL** (to generate the tunnel secret)
- **Docker** *(Linux only)* — installed automatically by `setup.sh`

## Quick Start

### 1. Setup Environment

Clone the repo and run the setup script (WSL or native Linux):

```bash
git clone <this-repo>
cd home-as-cloud
bash scripts/setup.sh
```

This installs **Terraform** and **Docker**, then runs `terraform init`.

### 2. Create a Cloudflare API Token

Go to [Cloudflare Dashboard → API Tokens](https://dash.cloudflare.com/profile/api-tokens) and create a **Custom Token** with:

| Permission | Access Level |
|---|---|
| Account > Cloudflare Tunnel | Edit |
| Account > Access: Organizations, Identity Providers, and Groups | Edit |
| Account > Access: Apps and Policies | Edit |
| Account > Zero Trust | Edit |

### 3. Configure Variables

```bash
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
```

Edit `terraform/terraform.tfvars` and fill in:

| Variable | Description | Example |
|---|---|---|
| `cloudflare_account_id` | Your Cloudflare account ID (from dashboard URL) | `"abc123def456..."` |
| `cloudflare_api_token` | The API token you just created | `"your-api-token-here"` |
| `allowed_emails` | Email(s) allowed to enroll WARP devices | `["you@example.com"]` |
| `home_network_cidr` | Your home LAN subnet in CIDR notation | `"192.168.1.0/24"` |
| `tunnel_name` | A friendly name for your tunnel | `"home-network-tunnel"` |
| `tunnel_secret` | 32-byte base64 secret (see below) | `"A1B2C3D4..."` |

**Generate the tunnel secret:**
```bash
openssl rand -base64 32
```
Copy the output into `tunnel_secret`. This secret is used to authenticate the `cloudflared` client with Cloudflare's servers. See [How `tunnel_secret` Works](#how-tunnel_secret-works) for details.

### 4. Deploy Infrastructure

```bash
bash scripts/deploy.sh
```

This script will:
1. Run `terraform plan` and ask for confirmation.
2. Run `terraform apply` to create all Cloudflare resources.
3. Extract the `tunnel_token` and write it to `docker/.env`.
4. Start the `cloudflared` Docker container (Linux only).

### 5. Install & Start the Client

#### Option A: Windows Service (Native)
**Recommended for Windows + WSL users.** This ensures the tunnel starts automatically on boot.

> [!IMPORTANT]
> For a more detailed guide including troubleshooting and Docker Desktop tips, see the [🪟 Windows Deployment Guide](docs/windows-setup.md).

1. **Get your Token** (from WSL):
   ```bash
   cd terraform && terraform output -raw tunnel_token
   ```

2. **Install Service** (PowerShell as Admin):
   ```powershell
   .\cloudflared.exe service install <YOUR_TOKEN>
   Start-Service cloudflared
   ```

3. **Verify**:
   ```powershell
   Get-Service cloudflared
   ```

#### Option B: Docker *(automated for Linux users)*

The `deploy.sh` script handles this automatically. To run manually:

```bash
docker run -d --name cloudflared --restart unless-stopped \
  cloudflare/cloudflared:latest tunnel --no-autoupdate run \
  --token $(cd terraform && terraform output -raw tunnel_token)
```

### 6. Enable Gateway Proxy (One-Time Dashboard Step)

> ⚠️ **Required** — Without this, TCP/UDP traffic won't be proxied through the tunnel.

1. Go to [Cloudflare One Dashboard](https://one.dash.cloudflare.com).
2. Navigate to **Settings → Network → Firewall**.
3. Enable **Proxy** with **TCP** and **UDP** checked.

### 7. Connect Your Phone

1. Install the [Cloudflare One](https://1.1.1.1/) app (iOS / Android).
2. Open the app → **Settings → Account → Login to Cloudflare Zero Trust**.
3. Enter your **team name** (found in dashboard → Settings → Custom Pages → Team domain).
4. Authenticate with your email (you'll receive a one-time PIN).
5. Enable the **WARP toggle**.
6. 🎉 Access any device on your home network from your phone!

---

## File Structure

```
home-as-cloud/
├── terraform/
│   ├── providers.tf              # Cloudflare provider config (v5+)
│   ├── variables.tf              # Input variables (account ID, token, CIDR, secret)
│   ├── terraform.tfvars.example  # Example config — safe to commit
│   ├── tunnel.tf                 # Tunnel + secret + CIDR route
│   ├── device_settings.tf        # Gateway settings, enrollment policy, split tunnels
│   ├── gateway_policies.tf       # Network access policies (allow + block)
│   └── outputs.tf                # Tunnel token + run commands
├── docs/
│   └── windows-setup.md          # 🪟 Windows Deployment Guide
├── docker/
│   └── docker-compose.yml        # cloudflared container (Linux)
├── scripts/
│   ├── setup.sh                  # Install Terraform + Docker
│   └── deploy.sh                 # Apply Terraform + start cloudflared
├── .gitignore
└── README.md
```

## Management

### Check tunnel status
```bash
# Linux (Docker)
docker logs cloudflared

# Windows (Service)
Get-WinEvent -ProviderName 'cloudflared' -MaxEvents 10 | Select-Object Message | Format-List

# Or visit the dashboard:
# https://one.dash.cloudflare.com → Networks → Tunnels
```

### Update tunnel configuration
```bash
cd terraform
terraform plan    # Preview changes
terraform apply   # Apply changes
```

After applying, restart the client to pick up new tokens (if the tunnel was recreated):
```bash
# Linux
docker compose -f docker/docker-compose.yml restart

# Windows (Admin PowerShell)
Restart-Service cloudflared
```

### Tear down everything
```bash
# Stop the client
docker compose -f docker/docker-compose.yml down   # Linux
# or: Stop-Service cloudflared                      # Windows

# Destroy all Cloudflare resources
cd terraform && terraform destroy
```

---

## How `tunnel_secret` Works

The `tunnel_token` that `cloudflared` uses is a Base64-encoded JSON object containing three fields:

```json
{
  "a": "<account_id>",
  "t": "<tunnel_id>",
  "s": "<tunnel_secret>"
}
```

- **Without a fixed secret:** Terraform lets Cloudflare generate a random secret. If you ever `terraform destroy` and re-create the tunnel, the secret changes, invalidating every client token.
- **With a fixed secret:** By setting `tunnel_secret` in your `terraform.tfvars`, the secret stays constant across re-deployments. Your existing `cloudflared` clients continue to work without needing a new token.

> ⚠️ **Security:** Anyone with the `tunnel_secret` and your `tunnel_id` can connect to your Zero Trust organization. Keep your `terraform.tfvars` private and **never** commit it to Git.

## Reproducibility & Security

- **Infrastructure as Code:** All Cloudflare resources (tunnel, routes, policies, device profiles) are managed by Terraform.
- **Automated Split Tunnels:** The `cloudflare_zero_trust_device_default_profile` resource removes `192.168.0.0/16` from the WARP exclude list, so home network traffic flows through the tunnel automatically.
- **Enforced Secrets:** The `tunnel_secret` is pinned in Terraform, ensuring stable, reproducible tokens.
- **Defence in Depth:** Gateway policies allow only your email(s) to access the home network; a catch-all rule blocks all other private network access.
- **Gitignore:** All sensitive files (`.tfvars`, `.tfstate`, `.env`, crash logs) are excluded from version control.

## Free Tier Limits

| Resource | Limit | Used |
|---|---|---|
| Users (seats) | 50 | 1 ✅ |
| Tunnels | 1,000 | 1 ✅ |
| Gateway network policies | 50 | 2 ✅ |
| Access policies | 500 | 1 ✅ |

## Troubleshooting

### "Invalid tunnel secret"
The secret stored in Cloudflare doesn't match the one in your token. Fix by re-applying Terraform:
```bash
cd terraform && terraform apply
```
Then update your client with the new token from `terraform output -raw tunnel_token`.

### Tunnel shows "Down" in dashboard

**Check connectivity:**
```bash
# Can cloudflared reach Cloudflare?
nslookup region1.v2.argotunnel.com
```

**Common cause — IPv6 DNS flapping (some ISPs provide unstable IPv6 DNS servers):**

Your system may be trying to use broken IPv6 DNS servers. Fix by preferring IPv4:
```powershell
# Windows (Admin PowerShell)
netsh interface ipv6 set prefixpolicy ::ffff:0:0/96 45 4
Restart-Service cloudflared
```

**Check the service logs:**
```powershell
# Windows
Get-WinEvent -ProviderName 'cloudflared' -MaxEvents 20 | Select-Object Message | Format-List

# Linux
docker logs cloudflared --tail 20
```

### Can't reach home IP from phone
1. ✅ Verify the tunnel is **Healthy** in [Cloudflare One Dashboard](https://one.dash.cloudflare.com) → Networks → Tunnels.
2. ✅ Ensure **Gateway Proxy** (TCP + UDP) is enabled: Settings → Network → Firewall.
3. ✅ Check that WARP is **connected** on your phone (blue toggle in the Cloudflare One app).
4. ✅ Check your **Windows Firewall** allows inbound connections for the service you're trying to reach (e.g., RDP, SSH, HTTP).
5. ✅ Ensure the home network route exists: `terraform output tunnel_id` → check Routes in the dashboard.

### WARP enrollment fails on phone
- Verify your email is in the `allowed_emails` variable in `terraform.tfvars`.
- Check device enrollment policies in the dashboard under **Settings → WARP Client**.
- Make sure you're entering the correct **team name** (not your email).
