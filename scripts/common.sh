#!/bin/bash
# Shared setup for the Lab 8 scripts (run on your Mac, from any folder)
set -e
cd "$(dirname "$0")/.."
LOCATION="${LOCATION:-denmarkeast}"         # change with: LOCATION=westeurope ./scripts/partB.sh
REPO="yahya05ly/terraform-azure-lab"
[ -f .lab8.env ] && source .lab8.env

step() { printf "\n\033[1;34m==> %s\033[0m\n" "$*"; }
pause() { printf "\n\033[1;33m%s\033[0m " "$*"; read -r _; }

need_tools() {
  # Homebrew on Apple Silicon lives in /opt/homebrew and may not be on PATH yet
  [ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"
  [ -x /usr/local/bin/brew ] && eval "$(/usr/local/bin/brew shellenv)"
  if ! command -v brew >/dev/null 2>&1; then
    step "Installing Homebrew (asks for your Mac password, then takes 5-10 minutes)"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    [ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"
    [ -x /usr/local/bin/brew ] && eval "$(/usr/local/bin/brew shellenv)"
    command -v brew >/dev/null 2>&1 || { echo "Homebrew did not install. Send Claude a screenshot."; exit 1; }
  fi
  command -v az >/dev/null 2>&1 || { step "Installing Azure CLI"; brew install azure-cli; }
  command -v terraform >/dev/null 2>&1 || { step "Installing Terraform"; brew tap hashicorp/tap; brew install hashicorp/tap/terraform; }
  terraform --version | head -1
  if ! az account show >/dev/null 2>&1; then step "Logging in to Azure (a browser window opens)"; az login; fi
  az account show --query "{subscription:name, id:id, user:user.name}" -o table
  export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
}
