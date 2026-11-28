#!/bin/bash
# PART C – Service principal (OIDC, no passwords) + GitHub Actions workflow
source "$(dirname "$0")/common.sh"
need_tools

SUB_ID="$(az account show --query id -o tsv)"
TENANT_ID="$(az account show --query tenantId -o tsv)"

step "Creating the app registration / service principal terraform-gh-actions"
CLIENT_ID="$(az ad app list --display-name terraform-gh-actions --query "[0].appId" -o tsv)"
[ -z "$CLIENT_ID" ] && CLIENT_ID="$(az ad app create --display-name terraform-gh-actions --query appId -o tsv)"
az ad sp show --id "$CLIENT_ID" >/dev/null 2>&1 || az ad sp create --id "$CLIENT_ID" -o none

step "Giving it Contributor on the subscription"
for i in 1 2 3 4 5 6; do
  az role assignment create --assignee "$CLIENT_ID" --role Contributor --scope "/subscriptions/$SUB_ID" -o none && break
  echo "Waiting for Azure AD to catch up..."; sleep 15
done

step "Trusting GitHub Actions from $REPO (OIDC federated credentials)"
for SUBJECT in "pull_request" "environment:production" "ref:refs/heads/main"; do
  NAME="gh-$(echo "$SUBJECT" | tr ':/' '--')"
  if az ad app federated-credential list --id "$CLIENT_ID" --query "[?name=='$NAME'] | length(@)" -o tsv | grep -q '^1$'; then
    echo "exists: $NAME"
  else
    printf '{"name":"%s","issuer":"https://token.actions.githubusercontent.com","subject":"repo:%s:%s","audiences":["api://AzureADTokenExchange"]}' \
      "$NAME" "$REPO" "$SUBJECT" > /tmp/fic.json
    az ad app federated-credential create --id "$CLIENT_ID" --parameters @/tmp/fic.json -o none
    echo "created: $NAME"
  fi
done

step "C.1 Values for the GitHub secrets (these are IDs, not passwords)"
echo "AZURE_CLIENT_ID=$CLIENT_ID"
echo "AZURE_TENANT_ID=$TENANT_ID"
echo "AZURE_SUBSCRIPTION_ID=$SUB_ID"
open "https://github.com/$REPO/settings/secrets/actions" || true
pause "Add the 3 secrets in GitHub (or send them to Claude), then press Enter to push the workflow..."

step "C.4 Commit and push the workflow"
mkdir -p .github/workflows
cp scripts/terraform.yml .github/workflows/terraform.yml
git add .github/workflows/terraform.yml
git commit -m "ci: Add Terraform CI/CD workflow with GitHub Actions" || true
git push origin main
echo -e "\nWorkflow pushed. Next: ./scripts/partC-test.sh"
