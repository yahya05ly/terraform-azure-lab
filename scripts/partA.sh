#!/bin/bash
# PART A – Manual Terraform: init -> plan -> apply -> verify -> destroy -> push
source "$(dirname "$0")/common.sh"
need_tools

step "A.4.1 terraform init"
terraform init

step "terraform validate"
terraform validate

step "A.4.2 terraform plan"
terraform plan

pause "Press Enter to run terraform apply (creates real resources in Azure)..."
step "A.4.3 terraform apply"
terraform apply -auto-approve
terraform output

URL="$(terraform output -raw website_url)"
step "A.4.4 Waiting for nginx on $URL (can take 2-3 minutes)"
for i in $(seq 1 30); do
  if curl -s -m 5 "$URL" | grep -q "Hello from Terraform"; then echo "Website is up: $URL"; break; fi
  sleep 10
done
open "$URL" || true
open "https://portal.azure.com/#browse/resourcegroups" || true

pause "Take your screenshots (website + Resource group tf-manual-rg in the Portal), then press Enter to DESTROY everything..."
step "A.4.5 terraform destroy"
terraform destroy -auto-approve

step "A.5 Commit and push to GitHub"
git add .
git commit -m "feat: Add Terraform configuration for Azure resources" || true
git push -u origin main
echo -e "\nPart A done. Next: ./scripts/partB.sh"
