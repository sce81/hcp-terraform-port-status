#!/usr/bin/env bash
# Idempotent Cloud Agent bootstrap for the hcp-terraform-port-status root module.
# Installs a pinned Terraform CLI and pre-fetches providers so offline
# validation (fmt / init -backend=false / validate) works without cloud
# credentials or the remote S3 backend.
set -euo pipefail

TERRAFORM_VERSION="${TERRAFORM_VERSION:-1.15.9}"
INSTALL_DIR="/usr/local/bin"

# Repository root is the parent of this script's .cursor directory.
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

log() { printf '==> %s\n' "$*"; }

ensure_prereqs() {
  local missing=()
  command -v curl >/dev/null 2>&1 || missing+=(curl)
  command -v unzip >/dev/null 2>&1 || missing+=(unzip)
  if [ "${#missing[@]}" -gt 0 ]; then
    log "Installing prerequisites: ${missing[*]}"
    sudo apt-get update -y
    sudo apt-get install -y --no-install-recommends "${missing[@]}"
  fi
}

install_terraform() {
  if command -v terraform >/dev/null 2>&1 \
    && terraform version | head -n1 | grep -q "v${TERRAFORM_VERSION}\b"; then
    log "Terraform ${TERRAFORM_VERSION} already installed"
    return 0
  fi

  local arch zip tmp
  arch="$(dpkg --print-architecture)" # amd64 or arm64
  zip="terraform_${TERRAFORM_VERSION}_linux_${arch}.zip"
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' RETURN

  log "Downloading Terraform ${TERRAFORM_VERSION} (${arch})"
  curl -fsSL -o "${tmp}/${zip}" \
    "https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/${zip}"
  unzip -o -q "${tmp}/${zip}" -d "$tmp"
  sudo install -m 0755 "${tmp}/terraform" "${INSTALL_DIR}/terraform"
}

ensure_prereqs
install_terraform

log "Terraform version"
terraform version

cd "$REPO_ROOT"
# Fetch providers/modules without contacting the remote backend or cloud APIs.
log "terraform init (backend disabled)"
terraform init -backend=false -input=false

log "terraform validate"
terraform validate

log "Bootstrap complete"
