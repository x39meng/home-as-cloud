# Contributing to Home-as-Cloud

Thanks for your interest in contributing! This project is a simple, focused tool for setting up Cloudflare Zero Trust home network access via Terraform.

## How to Contribute

### Reporting Issues
- Open a [GitHub Issue](../../issues) with a clear description of the problem.
- Include your OS (Windows/Linux), Terraform version, and `cloudflared` version.
- Paste relevant log output (redact any tokens, account IDs, or secrets).

### Submitting Changes
1. Fork the repo and create a feature branch from `main`.
2. Make your changes. Keep commits focused and well-described.
3. Test your Terraform changes with `terraform plan` before submitting.
4. Open a Pull Request with a clear description of what you changed and why.

### Code Style
- **Terraform:** Follow [HashiCorp's style conventions](https://developer.hashicorp.com/terraform/language/syntax/style). Use `terraform fmt` before committing.
- **Shell scripts:** Use `set -euo pipefail`, quote variables, and add comments for non-obvious logic.
- **Markdown:** Keep lines readable. Use tables for structured data.

### What We're Looking For
- Bug fixes and documentation improvements.
- Support for additional platforms or deployment methods.
- Terraform module improvements (e.g., additional security policies).

## Security

If you discover a security vulnerability, please **do not** open a public issue. Instead, contact the maintainer directly.
