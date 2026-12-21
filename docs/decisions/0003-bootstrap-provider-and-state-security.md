# ADR-0003: AzureRM-only, secured state bootstrap

**Status:** Accepted; bootstrap deployed, governance backend initialised  
**Date:** 2026-12-17  
**Requirements:** SEC-03, SEC-08

## Context

Operational Terraform stacks require a persistent state backend before they can initialise. State may contain sensitive configuration and must not be published with source code. The lab operator works from a local workstation; a private deployment runner and private networking have not yet been provisioned.

## Decision

- Deploy the backend in a dedicated resource group in the management subscription using a separate bootstrap root.
- Use AzureRM 5.0.0 for the bootstrap resources, without an additional AzAPI provider. Use the actual installed provider schema rather than assuming that the latest documentation matches the pinned version.
- Use a private Blob container with Entra ID-based access and assign Storage Blob Data Contributor at container scope to the authenticated deployment identity.
- Disable anonymous blob access and shared-key authorisation; require HTTPS/TLS 1.2 and restrict the public endpoint to the approved operator IPv4 address with a deny-by-default rule.
- Enable blob versioning, blob soft deletion and container soft deletion for recovery. Use seven-day retention for this short-lived lab.
- Protect the resource group, storage account and container against accidental Terraform destruction using `prevent_destroy`; this is not an Azure resource lock.
- Use Standard LRS for the lab and keep initial bootstrap state private and local. Operational stacks use separate keys in the shared remote backend.

## Alternatives and trade-offs

| Alternative | Assessment |
|---|---|
| Local state for every stack | Simpler, but weaker central state access and coordination. |
| AzureRM plus AzAPI | Direct ARM API access can solve provider limitations, but introduces an unnecessary dependency when AzureRM supports the required configuration. |
| Private endpoint and private runner | Stronger network isolation; deferred until network and runner infrastructure are ready. |
| ZRS or geo-redundant storage | Greater resilience; evaluate against real production recovery objectives rather than assume the short-lived lab LRS design is production-grade. |

## Consequences

The approved workstation public IP must remain current. Entra RBAC propagation and network reachability must be verified before state access. Bootstrap state and saved plans remain sensitive; exclude them from Git. Resource deletion must be deliberate after all dependent state files are securely retired. Provider versions across other stacks must be reviewed separately rather than silently upgraded.

## Validation

Configuration validation passed and the initial bootstrap plan proposed four additions without changes or deletions. Bootstrap deployment and the storage/RBAC configuration were subsequently verified through local state and portal evidence; governance backend initialisation succeeded and local configuration validation passed. Governance adoption, the no-change follow-up plan and state persistence were subsequently verified. See [T-08 deployment and backend verification](../../evidence/T-08-terraform-governance-adoption/bootstrap-deployment-and-backend.md) and [governance adoption verification](../../evidence/T-08-terraform-governance-adoption/governance-import-plan-review.md).

## References

- [Terraform AzureRM backend](https://developer.hashicorp.com/terraform/language/backend/azurerm)
- [Microsoft - AzureRM and AzAPI provider selection](https://learn.microsoft.com/en-us/azure/developer/terraform/provider-selection-azurerm-vs-azapi)
- [Microsoft - Azure Storage firewall and network access](https://learn.microsoft.com/en-us/azure/storage/common/storage-network-security)
- [Terraform lifecycle reference](https://developer.hashicorp.com/terraform/language/meta-arguments/lifecycle)
