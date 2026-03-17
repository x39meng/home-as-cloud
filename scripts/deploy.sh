#!/usr/bin/env bash
# =============================================================================
# deploy.sh — Deploy Cloudflare Zero Trust infra + start cloudflared
# =============================================================================
# Run this on your Linux desktop or WSL environment AFTER setup.sh and filling in tfvars.
# Usage: bash scripts/deploy.sh
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$SCRIPT_DIR/.."
TF_DIR="$PROJECT_DIR/terraform"
DOCKER_DIR="$PROJECT_DIR/docker"

echo "============================================="
echo "  Cloudflare Zero Trust — Deploy"
echo "============================================="

# ---- 1. Validate terraform.tfvars ----
if [ ! -f "$TF_DIR/terraform.tfvars" ]; then
    echo "❌ Error: terraform/terraform.tfvars not found"
    echo "   Copy the example and fill in your values:"
    echo "   cp terraform/terraform.tfvars.example terraform/terraform.tfvars"
    exit 1
fi

# ---- 2. Terraform plan ----
echo ""
echo "📋 Running terraform plan..."
terraform -chdir="$TF_DIR" plan -out=tfplan

echo ""
read -p "👉 Apply this plan? (yes/no): " apply_confirm
if [ "$apply_confirm" != "yes" ]; then
    echo "❌ Aborted."
    exit 0
fi

# ---- 3. Terraform apply ----
echo ""
echo "🚀 Applying Terraform..."
terraform -chdir="$TF_DIR" apply tfplan
rm -f "$TF_DIR/tfplan"

# ---- 4. Extract tunnel token ----
echo ""
echo "🔑 Extracting tunnel token..."
TUNNEL_TOKEN=$(terraform -chdir="$TF_DIR" output -raw tunnel_token)

if [ -z "$TUNNEL_TOKEN" ]; then
    echo "❌ Error: Could not retrieve tunnel token"
    exit 1
fi

# ---- 5. Write .env for Docker Compose ----
echo "TUNNEL_TOKEN=${TUNNEL_TOKEN}" > "$DOCKER_DIR/.env"
echo "✅ Tunnel token written to docker/.env"

# ---- 6. Start cloudflared ----
echo ""
echo "🐳 Starting cloudflared container..."
docker compose -f "$DOCKER_DIR/docker-compose.yml" up -d

echo ""
echo "============================================="
echo "  ✅ Deployment complete!"
echo "============================================="
echo ""
echo "Tunnel ID: $(terraform -chdir="$TF_DIR" output -raw tunnel_id)"
echo "Tunnel name: $(terraform -chdir="$TF_DIR" output -raw tunnel_name)"
echo ""
echo "🔍 Check tunnel status:"
echo "   docker logs cloudflared"
echo "   https://one.dash.cloudflare.com → Networks → Connectors → Tunnels"
echo ""
echo "🖥️  Windows users: install as a native service instead of Docker:"
echo "   cloudflared service install <TOKEN>"
echo "   Start-Service cloudflared"
echo "   Run:  terraform -chdir=$TF_DIR output -raw tunnel_token  to get the token."
echo ""
echo "📱 Next: Configure your phone/remote devices"
echo "   1. Install 'Cloudflare One' (1.1.1.1) app on your phone"
echo "   2. Go to Settings → Account → Login to Cloudflare Zero Trust"
echo "   3. Enter your Zero Trust org name"
echo "   4. Authenticate with your email"
echo "   5. Enable WARP toggle — you can now access your home network!"
echo ""
echo "✅ Split tunnels are automatically configured by Terraform."
echo "   No manual dashboard changes required."
echo ""
