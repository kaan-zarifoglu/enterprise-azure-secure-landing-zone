# Bootstrap

**Status:** Bootstrap deployed on 2026-12-17 after resolving the Microsoft.Storage resource-provider registration blocker; deployed storage configuration and container RBAC reviewed. Governance remote backend initialised. See [T-08 deployment and backend verification](../../evidence/T-08-terraform-governance-adoption/bootstrap-deployment-and-backend.md).

**Provider scope:** `sub-platform-management`. AzureRM 5.0.0 is pinned and its dependency lock file is available.

## Reproducible bootstrap procedure

Use the management subscription for this one-time state foundation. Verify the signed-in identity has permission to create resources and assign a container-scoped RBAC role. Copy `terraform.tfvars.example` to ignored `terraform.tfvars`, supply the tenant/management subscription IDs from the local governance input file, choose a globally unique storage account name, and enter the current public IPv4 address of the trusted workstation.

## Resource provider prerequisite

Azure resource-provider registration is per subscription. AzureRM 5.x does not automatically register namespaces by default. Register only the necessary namespace `Microsoft.Storage` in the management subscription, either using the subscription-scoped `resource_providers_to_register` provider argument or an authorised subscription administrator. Use a fresh plan after any partial apply; Terraform's state already records successfully created resources. Do not remove the state file or manually recreate the resource group. See [Microsoft's registration guidance](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/resource-providers-and-types).

Registration is asynchronous. If Terraform is interrupted while waiting, check the current status without printing subscription IDs: `az provider show --namespace Microsoft.Storage --subscription sub-platform-management --query registrationState -o tsv`. Allow registration to finish before retrying the plan.

```powershell
terraform init
terraform validate
terraform plan
# Inspect all proposed resources, the target subscription, the selected IP rule and the role scope.
# Apply creates a fresh plan; approve it only after confirming the expected actions.
terraform apply
terraform output
```

For a reproducible reviewed-plan workflow (especially CI/CD), save and inspect the plan before applying:

```powershell
terraform plan "-out=bootstrap.tfplan"
terraform show bootstrap.tfplan
terraform apply bootstrap.tfplan
```

The quotes around the `-out` argument avoid command-line argument splitting in Windows PowerShell 5.1. The saved plan is optional for interactive deployment and must not be committed.

This root uses AzureRM only, following the provider-selection decision in [ADR-0003](../../docs/decisions/0003-bootstrap-provider-and-state-security.md). The storage container references the account via its ARM resource ID; `storage_use_azuread = true` configures the provider to use Entra ID for supported storage data-plane operations. The governance backend's Entra authentication is configured separately after deployment.

The account disables anonymous blob access and shared-key authentication, requires HTTPS/TLS 1.2, restricts network access to the trusted public IPv4, and enables versioning plus seven-day blob/container soft delete. The signed-in deployment identity receives Storage Blob Data Contributor only at the `tfstate` container. Allow time for RBAC propagation before testing the backend. A changed public IP requires updating the allowed IP rule before accessing state. A private endpoint and private runner are a future enterprise extension; public network access from the selected IP is not equivalent to a private endpoint.

Initial bootstrap state is local and gitignored. Protect it and its plan (including on backups); never commit either. Keep this dedicated backend until dependent stacks have been securely cleaned up. The state RG/account/container are protected against accidental Terraform destruction.

The configuration, network, recovery and container access evidence has been captured and reviewed in [T-08](../../evidence/T-08-terraform-governance-adoption/README.md). The operational governance backend is initialised using the bootstrap outputs; the reviewed governance import, no-change follow-up and persisted remote state have been verified.

## Files

- `versions.tf`: AzureRM 5.0.0 provider requirement.
- `.terraform.lock.hcl`: resolved provider version and checksums; include in source control.
- `providers.tf`: Explicit tenant and subscription context.
- `variables.tf`: Starter inputs, extend once design is confirmed.
- `main.tf`: Resource group, state storage account, private container and container-scoped role assignment.
- `outputs.tf`: Non-secret state resource names for backend configuration.
- `terraform.tfvars.example`: Placeholder inputs, not real identifiers.
- Initial state handling must be designed before remote backend migration.

See the [deployment guide](../../docs/deployment-and-cleanup.md) before planning or applying, and the [sanitised initial plan review](../../evidence/T-08-terraform-governance-adoption/bootstrap-plan-review.md) for the recorded configuration-validation outcome.
