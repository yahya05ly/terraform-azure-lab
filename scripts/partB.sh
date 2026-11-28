#!/bin/bash
# PART B – Remote state in Azure Storage
source "$(dirname "$0")/common.sh"
need_tools

step "B.1.1 Resource group for state"
az group create --name terraform-state-rg --location "$LOCATION" -o table

if [ -z "$STORAGE_ACCOUNT_NAME" ]; then
  STORAGE_ACCOUNT_NAME="tfstate$(openssl rand -hex 4)"
  echo "STORAGE_ACCOUNT_NAME=$STORAGE_ACCOUNT_NAME" > .lab8.env
fi
step "B.1.2 Storage account: $STORAGE_ACCOUNT_NAME"
az storage account create \
  --name "$STORAGE_ACCOUNT_NAME" \
  --resource-group terraform-state-rg \
  --location "$LOCATION" \
  --sku Standard_LRS \
  --encryption-services blob -o table

step "B.1.3 Container tfstate"
KEY="$(az storage account keys list --resource-group terraform-state-rg --account-name "$STORAGE_ACCOUNT_NAME" --query "[0].value" -o tsv)"
az storage container create --name tfstate --account-name "$STORAGE_ACCOUNT_NAME" --account-key "$KEY" -o table
echo "B.1.4 Storage key retrieved (not printed). Terraform reads it itself through your az login."

step "B.2 Adding the remote backend to providers.tf"
cat > providers.tf <<TF
# providers.tf
terraform {
  required_version = ">= 1.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }

  # REMOTE STATE BACKEND
  backend "azurerm" {
    resource_group_name  = "terraform-state-rg"
    storage_account_name = "$STORAGE_ACCOUNT_NAME"
    container_name       = "tfstate"
    key                  = "terraform.tfstate"
  }
}

provider "azurerm" {
  features {}
}
TF

step "B.3 terraform init -reconfigure"
terraform init -reconfigure

step "B.4 terraform plan (state is now in Azure Storage)"
terraform plan

step "B.5 Commit and push"
git add .
git commit -m "feat: Configure remote state backend in Azure Storage" || true
git push origin main
echo -e "\nPart B done. Next: ./scripts/partC.sh"
