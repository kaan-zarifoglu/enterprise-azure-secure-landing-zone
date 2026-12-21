# T-08 Bootstrap Subtest - Initial Configuration and Plan Review

**Date:** 2026-12-17  
**Control:** CTRL-08  
**Result:** Pass for the initial configuration validation and plan review. This is the historical record of the initial attempt; see the [subsequent deployment and backend verification](bootstrap-deployment-and-backend.md) for the successful completion.

## Prerequisites and validation

| Check | Result |
|---|---|
| Terraform provider initialisation | AzureRM 5.0.0 installed; provider lock file generated. |
| `terraform validate` | Success; independently checked against the locally installed provider. |
| Subscription scope | Local bootstrap inputs match the verified management-subscription and tenant inputs; identifiers omitted. |
| Initial preview | 4 to add, 0 to change, 0 to destroy. |

## Planned resources

| Terraform address | Intended function |
|---|---|
| `azurerm_resource_group.state` | Dedicated state resource group in West Europe |
| `azurerm_storage_account.state` | Standard LRS StorageV2 backend account |
| `azurerm_storage_container.state` | Private `tfstate` container |
| `azurerm_role_assignment.state_writer` | Storage Blob Data Contributor, scoped to the container by the configuration |

## Security configuration reviewed

| Control | Observed planned configuration |
|---|---|
| Encryption in transit | HTTPS-only, minimum TLS 1.2 |
| Anonymous access | Disabled; private container |
| Shared-key access | Disabled; portal OAuth default enabled |
| Network access | Public endpoint enabled with default deny, one approved public IPv4 allow rule, and bypass disabled; IP omitted |
| Recovery | Versioning enabled; blob and container soft-delete retention seven days |
| Privileged access | Container-scoped Storage Blob Data Contributor; principal identifier omitted; scope resolved after deployment |

## Sanitised plan summary

```text
Plan: 4 to add, 0 to change, 0 to destroy.
```

This is a reviewed summary of the operator's initial unsaved preview, not a saved execution plan or a claim that Azure resources exist. Review the fresh plan shown by interactive apply before approval, or use a saved and reviewed plan. Do not publish raw plan output, which contains personal details and identifiers, or any generated binary plan.

## Verification pending at the initial plan review

- Apply only the reviewed expected changes, using either the interactive approval prompt or a saved plan created with `terraform plan "-out=bootstrap.tfplan"` in PowerShell.
- Verify deployed storage settings, network restrictions, recovery and container IAM in Azure.
- Verify the remote state backend can be initialised and used from the approved client.
- Record the governance import and no-change follow-up plan in this evidence directory.

## Deployment attempt - 2026-12-17

| Observation | Outcome |
|---|---|
| Initial interactive apply | Resource group created; Storage Account creation returned HTTP 409 `MissingSubscriptionRegistration` for `Microsoft.Storage`. |
| Terraform local state inspection | `azurerm_resource_group.state` and the client configuration data source present; no state storage account, container or RBAC assignment recorded. |
| Root cause | AzureRM 5.x does not auto-register resource providers by default; the storage namespace was not enabled in the target subscription. |
| Remediation | Register only `Microsoft.Storage` in the management subscription using authorised scoped registration. Re-plan and review the remaining resources before applying again. |

At this point the remaining deployment and runtime security verification were pending. No real identifiers, addresses or raw error output are included.

After adding targeted registration for `Microsoft.Storage`, the next plan was interrupted while Terraform waited for the Azure registration operation. Local validation still passed and state inspection then showed only the existing resource group and the client configuration data source. The interruption did not establish a permissions failure or a completed registration. The subsequent bootstrap completed successfully; see the [deployment and backend verification record](bootstrap-deployment-and-backend.md).
