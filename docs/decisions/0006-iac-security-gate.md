# ADR-0006: Risk-based IaC security gate and state telemetry

**Status:** Accepted for lab CI; hosted High/Critical gate passed in run 3 and the negative regression passed in run 4. Workload ACL live ARM readback passed per operator (T-14); default-branch PR and required-check rules verified on 2026-12-22 (T-14). State telemetry remains pending.
**Date:** 2026-12-21  
**Requirements:** SEC-04, SEC-05, SEC-08, SEC-09, BR-05

## Context

The first two hosted Trivy configuration scans reported ten findings affecting the two storage accounts. An advisory success is not a clean scan. Storage network ACLs need to be explicit, but enabling service bypasses simply to suppress scanner output would weaken the reviewed network model.

## Decision

1. Retain the workload account's disabled public network access, private endpoint and Entra-only access. Explicitly set Storage network ACL default action to Deny, bypass to None, and empty allowed IP and virtual network lists. This addresses AZU-0012 at source and prevents fallback to a permissive public firewall. Confirm live ACLs and existing private data path after a reviewed in-place plan. Do not replace the storage account or enable its public endpoint.
2. Retain the bootstrap account's approved operator IP, default Deny, None bypass, and no shared keys. Its public endpoint is an intentional lab limitation, not the enterprise target.
3. Keep the existing advisory inventory of unsuppressed findings at all severities. Add an independent HIGH/CRITICAL job with exit code 1. Review medium/low/unknown findings from the advisory job; do not claim they are resolved or enforced. No global rule or file exclusions. CI remains credential-free, with no plan/apply and no remote backend access.
4. Prepare an optional Blob service diagnostic setting in bootstrap targeting the existing Security workspace, with explicit StorageRead, StorageWrite and StorageDelete categories. Default null means no deployment or log ingestion. Set the workspace ID only after cost, source/destination RBAC, and existing diagnostic inventory review. The dependency is a supplied ARM ID, not remote-state access. Remove this setting before deleting the Security workspace during cleanup.

## Narrowly scoped exceptions (accepted for lab CI by owner push on 2026-12-21)

| ID | Exact resource / check | Rationale and compensating controls | Owner | Expiry |
|---|---|---|---|---|
| EX-01 | `terraform/bootstrap/main.tf` / `azurerm_storage_account.state` / AZU-0010 | Trusted service bypass is deliberately not required. State ingress is default Deny with only the approved operator IP, Entra-only access, container-scoped role, TLS and recovery controls (T-08). | Platform/security project owner | 2027-01-21 |
| EX-02 | `terraform/stacks/05-workload-corp-prod/private_storage.tf` / `azurerm_storage_account.workload_data` / AZU-0010 | Intended private-only path (T-04). Public access disabled, explicit default Deny and no trusted service bypass; Entra-only access and scoped identity. Owner reported a no-change follow-up plan and live ARM readback passed; [T-14 transcript](../../evidence/T-06-network-segmentation/11-corp-security-configuration.txt). A fresh private data-plane test was not performed. | Platform/security project owner | 2027-01-21 |

Inline Trivy ignores specify only the resource/check and expiry. Reassess upon architecture change or expiry; remove when no longer justified. An expired exception must not be extended without review. The operator pushed the reviewed exception configuration as commit `e00b3cd`; this is lab owner acceptance, not formal organisational risk sign-off. The gate must still detect other high/critical findings. No exceptions for AZU-0012 or unrelated resources.

## Residual risk and treatment

| Finding | Disposition | Residual risk / review |
|---|---|---|
| AZU-0057 State | Planned remediation, opt-in disabled | Blob data-plane telemetry gap remains until approved deployment and ingestion proof. Review cost and approved test window before activation. |
| AZU-0057 Workload | Contextual scanner limitation | Separate diagnostic configuration and T-12 observed logs establish the Blob-specific monitoring path. Does not cover untested Storage services. Remains visible in advisory scan. |
| AZU-0058 Both | Lab limitation: LRS | Regional loss/outage risk; use production recovery objectives to choose redundancy. State versioning/soft deletion does not replace geographic redundancy. |
| AZU-0060 Both | Deferred CMK | Existing service-level encryption uses Microsoft-managed keys. Customer key control, lifecycle, recovery and cost need design review. |
| AZU-0061 Both | Deferred double encryption | Existing accounts cannot enable account-level infrastructure encryption in place. No destructive replacement to satisfy a scanner. Consider on future provisioning if required. |

Review all residual risks by 2027-01-21 and after material architecture changes. No change to paid services or licence configuration is approved by this ADR.

## Verification

- Local Terraform format and validate in all six roots. Verify hosted advisory and gate results after push. Review precise remaining finding IDs and ensure no blanket suppression.
- Run the isolated synthetic regression fixture in `tests/fixtures/trivy-negative`, which is outside the deployment roots and must never be applied. After the real gate passes, CI tests that Trivy returns exit code 1 and reports AZU-0012 (Critical) for the fixture; the overall regression step passes only with both conditions. This is a persistent scanner test, not a deployable environment. A passing gate alone does not establish merge protection. The active default-branch ruleset was separately verified on 2026-12-22 (T-14), including the required IaC gate and secret scan. Review rules after repository changes; independent human approval is not required in the solo lab.
- For workload ACL change, inspect a saved plan; expect at most one in-place Storage change, or no change if Azure already has equivalent live ACLs. Stop on any create/delete/replacement or unrelated drift. Inspect public network access, default ACL action, bypass and allowed lists after apply. Revalidate private access with an existing approved client or a separately approved short-lived validation client; do not create new compute automatically.
- For state logging, check cost approval and the actual existing Security workspace and diagnostic settings first. Enable the optional input and expect one diagnostic setting addition only (or review import if already present). Verify configuration, trigger a harmless read of existing state metadata without displaying content, and verify fresh matching Blob log ingestion scoped to the state account. Do not modify or delete state to generate a test event. Review ingestion costs and retain or disable the setting based on the approved window.

## References

- [Azure Storage firewall limitations](https://learn.microsoft.com/azure/storage/common/storage-network-security-limitations)
- [Azure Storage infrastructure encryption](https://learn.microsoft.com/en-us/azure/storage/common/infrastructure-encryption-enable)
- [Azure Monitor diagnostic settings](https://learn.microsoft.com/en-us/azure/azure-monitor/platform/diagnostic-settings)
- [Azure Monitor Logs cost](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/cost-logs)
- [Trivy resource-scoped inline ignores and expiration](https://trivy.dev/docs/latest/scanner/misconfiguration/config/config/)
