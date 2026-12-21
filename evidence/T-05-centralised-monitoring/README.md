# T-05 - Centralised Monitoring

**Control:** CTRL-05  
**Requirement:** SEC-05  
**Status:** Pass - operational Activity Log pipeline across four approved subscriptions and Defender for Cloud recommendation export to the separate Security workspace verified. Earlier disposable test groups absent in later T-17 inventory; extended Blob logging verified in T-12. Additional security monitoring extensions remain design-only.

## Operational monitoring foundation - 2026-12-19

The operator implemented a dedicated management resource group and Log Analytics workspace using AzureRM 5.0.0. Terraform successfully initialised the management root. Local validation and formatting checks passed, and local backend metadata was reviewed without publishing identifiers.

| Check | Result |
|---|---|
| Subscription context | Matches the intended platform management subscription |
| Backend | Existing Entra-authenticated state storage |
| State key | `02-management.terraform.tfstate`, distinct from governance |
| Workspace ARM resource ID | Defined as a Terraform output for dependent diagnostic settings |
| Initial plan | 2 to add, 0 to change, 0 to destroy |

| Planned setting | Value |
|---|---|
| Resource group | `rg-alz-management-weu` |
| Workspace | `law-alz-management-weu` |
| Location | West Europe |
| SKU / workspace retention | PerGB2018 / 30 days |
| Local authentication | Disabled |
| Public ingestion and query access | Enabled for initial lab; no private connectivity claim |
| Daily quota | `-1` (no daily quota); review ingestion sources and costs before enabling logs |

## Deployment result - 2026-12-19

Microsoft.OperationalInsights was initially `NotRegistered` in the management subscription. The operator registered only that namespace with `--wait`, reviewed the interactive plan and applied it. The supplied terminal transcript reports successful creation of the resource group and workspace and the intended workspace ARM resource ID output. Sanitised summary:

```text
Apply complete! Resources: 2 added, 0 changed, 0 destroyed.
```

The operator must not publish the unredacted ARM ID or shared keys. Capture workspace configuration and management remote-state blob metadata for independent visual verification.

## Cross-subscription Activity Log plan review - 2026-12-19

The operator implemented a map of four approved subscriptions and a Terraform `for_each` producing one diagnostic setting per subscription. All four local inputs matched the previously verified governance associations. The `target_resource_id` uses `/subscriptions/${each.value}` and each setting refers to the same operational workspace ARM resource ID. A dynamic `enabled_log` block selects Administrative, Security, ServiceHealth, Alert, Recommendation, Policy, Autoscale and ResourceHealth. Sandbox is excluded intentionally.

The operator also renamed the existing workspace Terraform address from `azurerm_log_analytics_workspace.example` to `azurerm_log_analytics_workspace.law-alz-management`. A `moved` block preserves the existing Azure resource and updates its Terraform state address rather than recreating it; the output and diagnostic-setting references were updated. The reviewed preview explicitly shows the move with no physical workspace changes.

```text
Plan: 4 to add, 0 to change, 0 to destroy.
```

The preview shows only the four intended diagnostic-setting creations, one address move and the same workspace destination. Local format and configuration validation passed.

## First diagnostic-settings apply attempt - 2026-12-19

The operator attempted apply. All four diagnostic-setting create operations returned HTTP 409 `Conflict`, explicitly stating that the respective subscription was not registered to use `Microsoft.Insights`. The workspace address move was present in the reviewed plan; its persisted state address must be checked on the next plan. No diagnostic-setting creation success was reported. This is a per-subscription resource-provider prerequisite, not a policy, network or workspace configuration failure.

Remediation: register only `Microsoft.Insights` in the four intended platform/workload subscriptions, wait for their registration to complete, then generate and review a fresh plan from the current state before retrying. Do not remove or recreate the workspace. Do not publish real subscription IDs or raw error output.

The operator reported successful apply after remediation. Capture independently verified diagnostic settings and actual telemetry to confirm the outcome.

## Proposed end-to-end test

Create uniquely named disposable resource groups in the four approved source subscriptions in West Europe. Generate one control-plane write operation per source and query successful group writes in `AzureActivity` at `law-alz-management-weu`. Verify the four distinct source subscription IDs internally, but publish only aliases/resource-group names and aggregate subscription counts. Activity Log export may take time to begin; do not conclude failure before allowing ingestion propagation. Clean up the disposable groups after capture.

The operator supplied the CLI creation output for four uniquely named groups in the connectivity, management, security and corporate workload subscriptions. All four report `provisioningState: Succeeded` in West Europe. The source events have therefore been generated; KQL ingestion verification in the Log Analytics workspace is still pending. Raw subscription IDs are omitted.

The operator subsequently reported that an unfiltered `AzureActivity` query returned records in the operational workspace. This indicates ingestion is active, but the filtered canary results and distinct source count remain to be captured. Avoid screenshots of raw records containing caller, IP address or subscription identifiers; use projected or aggregated KQL results.

| File | Expected content |
|---|---|
| [01-management-workspace.png](01-management-workspace.png) | Captured and reviewed: active management workspace in West Europe, pay-as-you-go; real IDs redacted. |
| [02-management-state-blob.png](02-management-state-blob.png) | Captured and reviewed: management and governance state blobs are separate; Entra authentication; no state contents exposed. |
| [03-diagnostic-settings.png](03-diagnostic-settings.png) | Updated and reviewed: each of the four expected settings exists, has eight enabled categories and targets the intended central workspace. |
| [04-activity-log-query.png](04-activity-log-query.png) | Final capture reviewed: Connectivity, Corp, Management and Security each have two events in the central workspace (eight records total). |

## Initial evidence review - 2026-12-19

The operational workspace and persisted management state are independently verified. Initial KQL results appeared progressively: first Management and Security, then Corp. A corrected CLI screenshot confirms all four expected diagnostic settings have eight enabled categories and the intended workspace destination. Connectivity was initially absent; after a harmless tag-update retry on its disposable test resource group, the operator reported success. The final KQL capture shows all four named canary groups, two events each (eight Activity Log records total). The CLI creation transcript maps the canary names to their respective source subscriptions. The final aggregate does not expose subscription IDs or caller details; it demonstrates end-to-end Activity Log ingestion from the four approved sources, not collection of guest or resource-level logs.

## Pending verification

- Completed: capture the deployed workspace and persisted management state independently.
- Completed: verify all four subscription Activity Log diagnostic settings and their intended destination.
- Completed: retrieve events from all four disposable source groups in the central workspace using KQL; capture sanitised aggregated results.
- Confirm cleanup of the four disposable Activity Log test groups; review billing and follow-up security telemetry configuration.
- Validate billing exposure and avoid publishing identifiers, workspace keys, raw logs or state contents.

Workspace provisioning alone does not satisfy SEC-05. End-to-end telemetry ingestion is required.

## Security workspace extension - 2026-12-19

The operator implemented a second, dedicated Log Analytics workspace in the security subscription, using AzureRM 5.0.0, state key `03-security.terraform.tfstate`, 30-day retention, local authentication disabled and workspace permissions required. Local backend metadata confirmed separation from the management key and the intended shared storage. An initial partial apply created the resource group but failed on missing Microsoft.OperationalInsights registration. The operator reported successful workspace deployment after registration.

## Defender for Cloud export extension - 2026-12-19

The Corp subscription pricing inventory showed CloudPosture and listed workload plans at Free, with FoundationalCspm and Discovery reporting Standard as distinct plan entries. No paid Defender plan was intentionally enabled. A streaming recommendations-only export was designed from Corp to the separate Security workspace via a scoped AzureRM provider alias. Multiple direct automation creation attempts reached Azure but failed with destination workspace validation errors. The operator successfully created `ExportToWorkspace` through the Azure portal, then reconciled its lowercase destination resource ID and assessment rule into Terraform. The corrected import-only plan passed and the operator supplied the successful apply summary: one imported, zero added, changed or destroyed. See the [security stack troubleshooting history](../../terraform/stacks/03-security/README.md). The exact cause of the initial validation failure is not established.

| File | Expected evidence |
|---|---|
| [05-security-workspace.png](05-security-workspace.png) | Captured and reviewed: active Security workspace, West Europe, pay-as-you-go, Require workspace permissions; IDs redacted. |
| [06-security-state-blob.png](06-security-state-blob.png) | Captured and reviewed: three distinct governance, management and security state blobs; Microsoft Entra authentication; no state contents exposed. |
| [07-defender-plans.png](07-defender-plans.png) | Captured and reviewed: Corp inventory; CloudPosture and listed workload plans Free, FoundationalCspm and Discovery Standard. |
| [08-defender-continuous-export.png](08-defender-continuous-export.png) | Captured and reviewed: recommendations-only streaming enabled, findings and snapshots disabled, Corp source, intended Security workspace destination. |
| [09-defender-import-no-changes.png](09-defender-import-no-changes.png) | Captured and reviewed: No changes after the import. |
| [10-security-recommendations-query.png](10-security-recommendations-query.png) | Captured and reviewed: 28 SecurityRecommendation records in the last 24 hours, latest timestamp 2026-12-20, 10:55:51 UTC. |

## Security extension verification - 2026-12-20

All six security evidence screenshots were independently reviewed. The destination workspace, distinct persisted state, pricing inventory and export settings match the intended design. The post-import plan reported no changes. The `SecurityRecommendation` aggregate returned 28 records during the last 24 hours, establishing actual security recommendation ingestion (not 28 distinct findings). No tenant, subscription or workspace IDs, caller details or secret keys are exposed in these screenshots. Streaming assessment export is event-driven; this test does not claim SecurityAlert ingestion, paid workload protection, Sentinel or workspace-level effective access testing. Review ingestion costs and retain only approved sources.
