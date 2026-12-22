# Centralised Monitoring Architecture

**Status:** Operational monitoring verified on 2026-12-19; separate security workspace and Defender recommendation ingestion verified on 2026-12-20 (T-05). Sentinel and additional security sources remain optional extensions.

**Detailed architecture:** [Central security monitoring and SOC trust boundaries](diagrams/04-central-security-monitoring.png), including the T-12 Blob telemetry and T-13 scoped SOC access.

```mermaid
flowchart TD
    P["Platform subscriptions"] --> A["Activity Log export"]
    C["Corporate workload"] --> A
    A --> M["Management Log Analytics"]
    D["Defender and security sources"] --> S["Security Log Analytics"]
    S --> T["Optional Sentinel"]
```

| Destination | Subscription | Intended responsibility |
|---|---|---|
| `law-alz-management-weu` | `sub-platform-management` | Central operational Azure Activity Log and approved diagnostic sources |
| `law-alz-security-weu` | `sub-platform-security` | Verified Corp Defender recommendation export; additional security telemetry and Sentinel optional |

The dedicated platform and corporate workload subscriptions are the initial Activity Log export scope; Sandbox is excluded until intentionally approved. Subscription-level Activity Log records control-plane operations and does not replace resource-level or guest logging. Use separate workspaces when justified by distinct operational/security access, data lifecycle or costs; avoid duplicating ingestion by default. Define explicit access and retention before enabling security data sources. The lab starts with West Europe, pay-as-you-go workspace pricing and 30-day operational retention. Longer retention, central private monitoring connectivity and production SOC operations are enterprise extensions.

## Blob data-plane telemetry (Phase 07)

Implemented: a custom Corp `AuditIfNotExists` guardrail checks the configured Security workspace destination and three enabled categories on Blob service diagnostics. The Workload stack owns the actual diagnostic setting, targets the Blob service child resource and sends `StorageRead`, `StorageWrite` and `StorageDelete` to the Security workspace as resource-specific `StorageBlobLogs`. Pass the already deployed Security workspace ARM ID into both roots as an explicit input; do not grant full cross-root state access. The workspace-dependent governance assignment is deferred when the input is null during initial bootstrap. This design does not enable a competing policy remediation identity, extra metrics export, a new workspace or premium Defender plans. Logs can incur export and ingestion charges; ingestion and KQL detection are verified separately under [T-12](../../evidence/T-12-blob-security-logging/README.md).

Both workspace resources set `allow_resource_only_permissions = false` in the tracked Terraform configuration. The Security workspace's Require workspace permissions setting was verified in the portal. Scoped SOC log-reader access and the observed post-membership-removal denial are recorded under [T-13](../../evidence/T-13-security-workspace-rbac/README.md); this is not comprehensive effective-access or table-level verification.

## Verification

T-05 / CTRL-05 verified all four subscription diagnostic settings and retrieved eight Activity Log records associated with four uniquely named test resource groups in the central management workspace. The separate security workspace subsequently returned 28 SecurityRecommendation records from the configured Corp streaming export, and the post-import plan showed no changes. Blob data-plane logs and scoped manual detection were separately verified under T-12. Sandbox is excluded; guest, application, paid security alert and other resource-level logs are not verified. See [T-05 evidence](../../evidence/T-05-centralised-monitoring/README.md).
