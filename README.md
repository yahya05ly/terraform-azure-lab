# terraform-azure-lab

Terraform with Azure and GitHub Actions (Lab 8 – Infrastructure as Code).

| Run | Part |
|---|---|
| `./scripts/partA.sh` | A – init → plan → apply → verify → destroy, then push |
| `./scripts/partB.sh` | B – remote state in Azure Storage |
| `./scripts/partC.sh` | C – service principal (OIDC) + GitHub Actions workflow |
| `./scripts/partC-test.sh` | C.5 – PR that runs `terraform plan` |
| `./scripts/cleanup.sh` | 5 – destroy everything |

Changes from the handout so it works on Azure today: Ubuntu 22.04 image (18.04 is retired),
Standard public IP (Basic is retired), `source_address_prefix = "*"`, random VM password,
`.terraform/` ignored, and in the workflow: OIDC login, `plan.txt` written, and no `needs`
on the apply job (it would always be skipped on push).
