#!/bin/bash
# 5. Cleanup – destroy everything so Azure does not charge you
source "$(dirname "$0")/common.sh"
need_tools

step "Pulling latest main"
git checkout main && git pull origin main

step "terraform destroy (uses the remote state, so it also removes what GitHub Actions created)"
terraform init -reconfigure
terraform destroy -auto-approve

pause "Delete the remote state storage too (terraform-state-rg)? Press Enter to delete, Ctrl+C to keep it..."
az group delete --name terraform-state-rg --yes --no-wait
echo "Cleanup started. tf-manual-rg is destroyed and terraform-state-rg is being deleted."
