#!/usr/bin/env bash
# =============================================================================
# setup.sh — One-time setup for the Cloudflare Zero Trust home network
# =============================================================================
# Run this on your Linux desktop or WSL environment to install prerequisites.
# For Windows, install cloudflared manually (see README.md).
# Usage: bash scripts/setup.sh
# =============================================================================

set -euo pipefail

echo "============================================="
echo "  Cloudflare Zero Trust — Home Network Setup"
echo "============================================="
echo ""

# ---- 1. Install Terraform ----
if command -v terraform &> /dev/null; then
    echo "✅ Terraform already installed: $(terraform version -json | python3 -c 'import sys,json; print(json.load(sys.stdin)["terraform_version"])' 2>/dev/null || terraform version | head -1)"
else
    echo "📦 Installing Terraform..."
    sudo apt-get update
    sudo apt-get install -y gnupg software-properties-common

    # Add HashiCorp GPG key
    wget -O- https://apt.releases.hashicorp.com/gpg | \
        gpg --dearmor | \
        sudo tee /usr/share/keyrings/hashicorp-archive-keyring.gpg > /dev/null

    # Add HashiCorp repo
    echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] \
        https://apt.releases.hashicorp.com $(lsb_release -cs) main" | \
        sudo tee /etc/apt/sources.list.d/hashicorp.list

    sudo apt-get update
    sudo apt-get install -y terraform
    echo "✅ Terraform installed: $(terraform version | head -1)"
fi

# ---- 2. Install Docker ----
if command -v docker &> /dev/null; then
    echo "✅ Docker already installed: $(docker --version)"
else
    echo "📦 Installing Docker..."
    sudo apt-get update
    sudo apt-get install -y ca-certificates curl
    sudo install -m 0755 -d /etc/apt/keyrings
    sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
    sudo chmod a+r /etc/apt/keyrings/docker.asc

    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] \
        https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
        sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

    sudo apt-get update
    sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

    # Add current user to docker group (avoids needing sudo for docker commands)
    sudo usermod -aG docker "$USER"
    echo "✅ Docker installed: $(docker --version)"
    echo "⚠️  Log out and back in for docker group membership to take effect"
fi

# ---- 3. Initialize Terraform ----
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TF_DIR="$SCRIPT_DIR/../terraform"

echo ""
echo "📁 Initializing Terraform in $TF_DIR..."
terraform -chdir="$TF_DIR" init

echo ""
echo "============================================="
echo "  ✅ Setup complete!"
echo "============================================="
echo ""
echo "Next steps:"
echo "  1. Copy terraform.tfvars.example → terraform.tfvars"
echo "     cp terraform/terraform.tfvars.example terraform/terraform.tfvars"
echo ""
echo "  2. Edit terraform/terraform.tfvars with your real values"
echo "     (account ID, API token, email)"
echo ""
echo "  3. Run the deploy script:"
echo "     bash scripts/deploy.sh"
echo ""
