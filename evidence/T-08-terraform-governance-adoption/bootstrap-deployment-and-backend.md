# T-08 Bootstrap Subtest - Deployment and Remote Backend

**Date:** 2026-12-17  
**Control:** CTRL-08  
**Result:** Pass for bootstrap deployment, storage configuration review, governance backend initialisation and governance configuration validation. The subsequent [governance adoption verification](governance-import-plan-review.md) confirms the post-import no-change result and remote state persistence.

## Deployed foundation

The operator reported successful completion of the bootstrap after the earlier resource-provider registration blocker. Local bootstrap state subsequently contained all four managed resources:

| Resource | Purpose | Result |
|---|---|---|
| `azurerm_resource_group.state` | Dedicated state resource group in the management subscription | Recorded in state |
| `azurerm_storage_account.state` | Terraform state storage | Recorded in state |
| `azurerm_storage_container.state` | Private `tfstate` container | Private access confirmed in state |
| `azurerm_role_assignment.state_writer` | Storage Blob Data Contributor | Role and exact container scope confirmed in state |

The [initial plan and deployment-attempt record](bootstrap-plan-review.md) preserves the earlier failure and remediation history. No state values, personal identifiers or account names are published here.

## Runtime configuration evidence

| Check | Observed result | Evidence |
|---|---|---|
| Transport security | Secure transfer enabled; minimum TLS 1.2 | [Configuration](00a-state-storage-security.png) |
| Anonymous and shared-key access | Both disabled | [Configuration](00a-state-storage-security.png) |
| Network restriction | Public endpoint enabled from selected networks; one IPv4 entry, no virtual networks or exceptions | [Networking](00b-state-storage-network.png) |
| Recovery configuration | Blob and container soft delete enabled for seven days; blob versioning enabled | [Data protection](00c-state-recovery.png) |
| Data-plane RBAC | Storage Blob Data Contributor assigned directly at the `tfstate` container ("This resource") | [Container IAM](00d-state-container-rbac.png) |

These are configuration checks, not a negative access test or a recovery exercise. The backend remains a restricted public endpoint; a private endpoint and private runner are deferred enterprise enhancements. The IAM screenshot also displays a tenant-level elevated-access warning. Review and remove unneeded temporary elevation once the required governance operations are complete; the container-scoped assignment alone does not establish least privilege for the operator's entire tenant. Final 2026-12-21 publication review visually confirmed the operator display name and identifier are masked in the current committed IAM image.

## Governance backend initialisation

The governance root has a partial `azurerm` backend. Its Git-ignored `backend.hcl` was generated using the actual bootstrap outputs, with explicit tenant and subscription inputs matching the governance provider context.

| Parameter | Sanitised setting |
|---|---|
| Backend | `azurerm` |
| Resource group, storage account | Bootstrap outputs; values omitted |
| Container | `tfstate` |
| State key | `01-governance.terraform.tfstate` |
| Entra data-plane authentication | `use_azuread_auth = true` |
| Azure CLI authentication | `use_cli = true` |
| Tenant and subscription | Verified matching locally; identifiers omitted |

Executed from `terraform/stacks/01-governance`:

```powershell
terraform init -reconfigure "-backend-config=backend.hcl"
terraform validate
terraform fmt -check
```

| Verification | Result |
|---|---|
| Backend initialisation | Success reported by operator from the authorised workstation. Local initialisation metadata and provider lock file present. |
| Backend metadata | Correct type, state key, Entra/CLI authentication and matching bootstrap storage outputs confirmed locally without disclosing metadata. |
| `terraform validate` | Success, independently checked locally. |
| `terraform fmt -check` | Pass, independently checked locally. |
| Governance local resource state | No local resource state file observed. The internal `.terraform/terraform.tfstate` contains backend metadata and is not the remote governance resource state. |

Do not publish `backend.hcl`, `.terraform/`, `*.tfstate`, real inputs or saved binary plans. Initialisation is not proof of a persisted governance state blob or a successful import.

## Follow-up verification

- Completed: reviewed governance import-only plan (eight management groups and five subscription associations), 13 to import, zero to add, change or destroy.
- Completed: post-import follow-up plan reports no changes and the remote state blob name was captured without opening its contents. See the [governance adoption record](governance-import-plan-review.md).
- Review temporary elevated access, least-privilege separation for other stacks, and CI validation. Keep T-08 in progress until its wider acceptance criteria are met.

## Operational incident - 2026-12-18

The operator reported an HTTP 403 `AuthorizationFailure` during a subsequent governance plan after their public IPv4 address changed. The operator updated the approved address through the bootstrap configuration and reported successful recovery. Local bootstrap state inspection confirmed that the configured IPv4 matches the single recorded allowlist entry, default network access remains denied, bypass is disabled, and shared-key access remains disabled. No addresses or raw request identifiers are published.

This illustrates the availability and maintenance trade-off of an IP-restricted public backend used from a workstation with a dynamic address. A private endpoint and an authorised private deployment runner remain the proposed enterprise extension.
