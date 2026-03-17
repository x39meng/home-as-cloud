# 🪟 Windows Deployment Guide

If your primary machine runs **Windows + WSL2**, you have two ways to run the `cloudflared` tunnel connector. Running it as a **Native Windows Service** is the recommended approach for home network persistence.

---

## 🚀 Option A: Native Windows Service (Recommended)

Running `cloudflared` directly on Windows ensures the tunnel stays active regardless of your WSL state and provides the most reliable access to your physical LAN.

### 1. Download the Executable
Download the latest `cloudflared-windows-amd64.exe` from the [Cloudflare Releases Page](https://github.com/cloudflare/cloudflared/releases/latest).

> [!TIP]
> Rename the downloaded file to just `cloudflared.exe` and move it to a folder in your System PATH (e.g., `C:\bin\`) for easier access.

### 2. Install the Service
Open **PowerShell as Administrator** and run the following command:

```powershell
# Replace <TUNNEL_TOKEN> with your actual token
.\cloudflared.exe service install <TUNNEL_TOKEN>
```

**To get your token from WSL:**
```bash
cd terraform
terraform output -raw tunnel_token
```

### 3. Start & Verify
```powershell
# Start the service
Start-Service cloudflared

# Verify it's running
Get-Service cloudflared
```

---

## 🐳 Option B: Docker Desktop

If you prefer to manage everything via containers and already have **Docker Desktop** installed with WSL integration enabled.

### 1. Requirements
- Docker Desktop must be running.
- **WSL Integration** must be enabled for your Ubuntu distro in:
  `Settings` → `Resources` → `WSL Integration`.

### 2. Deployment
From your WSL terminal, simply run the project's deploy script:

```bash
bash scripts/deploy.sh
```

### 3. Desktop Networking Note
Docker Desktop on Windows manages networking differently than Linux. This project's `docker-compose.yml` uses the `host-gateway` feature to bridge the tunnel to your Windows host's physical network:

```yaml
extra_hosts:
  - "host.docker.internal:host-gateway"
```

---

## 🔍 Monitoring
You can monitor your tunnel status at any time via the [Cloudflare Zero Trust Dashboard](https://one.dash.cloudflare.com) under **Networks → Tunnels**.
