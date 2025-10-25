# Azure Pipelines + Terraform (basic starter)

This repo shows a minimal Azure DevOps pipeline to validate, plan, and apply Terraform that provisions an Azure Resource Group.

## What it creates

- Terraform configuration in `infra/`:
  - `azurerm` provider pinned via `versions.tf`
  - A parameterized Resource Group (`main.tf`)
  - Inputs (`variables.tf`) and outputs (`outputs.tf`)
- An Azure DevOps pipeline (`azure-pipelines.yml`) with 3 stages:
  - Validate: terraform init/fmt/validate
  - Plan: terraform plan -> uploads plan artifact
  - Apply: gated by an Environment for approval; downloads plan and applies

## Prerequisites

- Azure DevOps Project with:
  - An Azure Resource Manager Service Connection (Service principal) that has at least Contributor on the target subscription/resource group.
  - Optional: an Environment (e.g. `infra-prod`) with an approval. Update the pipeline variable `environmentName` to match.
- Azure Subscription access for the service principal.

## Setup

1) Import this repo and create a pipeline from `azure-pipelines.yml`.

2) Edit pipeline variables:

- `azureServiceConnection`: set to your ARM Service Connection name.
- `environmentName`: set to an existing Environment name if you want approval gating.
- Optionally add variables for Terraform inputs using the `TF_VAR_` prefix:
  - `TF_VAR_resource_group_name`
  - `TF_VAR_location`
  - `TF_VAR_tags` (as a JSON string, e.g. `{ "environment": "dev", "managedBy": "terraform" }`)

3) First run will create a plan artifact. Approve the Apply stage in the Environment to deploy.

## Remote backend (optional)

The configuration uses local state by default for simplicity. For team usage, enable an Azure Storage remote backend:

- Copy `infra/backend.azurerm.tf.example` to `infra/backend.tf` and update values.
- Ensure the storage account and container exist. Example CLI commands are included in the file comments.

Note: When using a remote backend, re-run `terraform init` to migrate state when prompted.

## Local usage (optional)

If you want to test locally:

```bash
# From repo root
cd infra
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

Authentication options:
- Login via Azure CLI and let the provider pick it up:
  ```bash
  az login
  az account set --subscription <SUBSCRIPTION_ID>
  ```
- Or export a service principal as environment variables:
  - `ARM_TENANT_ID`, `ARM_SUBSCRIPTION_ID`, `ARM_CLIENT_ID`, `ARM_CLIENT_SECRET`

## Notes on the pipeline

- The pipeline uses `AzureCLI@2` which authenticates using your Service Connection. The AzureRM provider can reuse this Azure CLI context automatically.
- Terraform is installed on the agent if not present, using the `terraformVersion` variable.
- The Apply stage uses an Environment for approvals. Configure approvals in Project Settings > Pipelines > Environments.

## Repository layout

- `infra/versions.tf` – Terraform and provider versions, provider config.
- `infra/variables.tf` – Input variables.
- `infra/main.tf` – Resource definitions (Resource Group).
- `infra/outputs.tf` – Output values.
- `infra/backend.azurerm.tf.example` – Example remote backend config.
- `azure-pipelines.yml` – Azure DevOps pipeline definition.
- `.gitignore` – Ignores Terraform local state and editor files.

## Next steps

- Add more modules/resources under `infra/`.
- Parameterize via variable groups or variable templates.
- Introduce separate environments (dev/test/prod) with different workspaces or folders.
- Add policy checks (terraform fmt -check, tflint, or OPA/OPA Conftest) in the Validate stage.
