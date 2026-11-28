#!/bin/bash
# C.5 Test 1 – a pull request that changes main.tf (runs terraform plan and comments on the PR)
source "$(dirname "$0")/common.sh"

step "Creating branch feature/update-resources and changing the VM size"
git checkout main
git checkout -b feature/update-resources 2>/dev/null || git checkout feature/update-resources
sed -i '' 's/"Standard_B1s"/"Standard_B1ms"/' main.tf
git diff --stat
git commit -am "feat: Change VM size to Standard_B1ms" || true
git push -u origin feature/update-resources
open "https://github.com/$REPO/compare/main...feature/update-resources?expand=1" || true
git checkout main
echo -e "\nOpen the Pull Request in the page that just opened. The workflow will comment the plan on it."
echo "Then merge it, approve the 'production' deployment in Actions, and run ./scripts/cleanup.sh when done."
