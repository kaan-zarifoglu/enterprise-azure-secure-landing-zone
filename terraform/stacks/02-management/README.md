# Management

**Status:** Operational workspace, four subscription diagnostic settings and
end-to-end Activity Log ingestion verified on 2026-12-19 ([T-05](../../../evidence/T-05-centralised-monitoring/README.md)).

**Provider scope:** `sub-platform-management`. **State key:** `02-management.terraform.tfstate`.

## Purpose and implemented resources

Centralise approved Azure control-plane Activity Logs in a dedicated operational workspace.

| Resource | Configuration |
|---|---|
| Resource group | `rg-alz-management-weu`, West Europe |
| Log Analytics workspace | `law-alz-management-weu`, PerGB2018, 30-day retention; local authentication disabled and workspace permissions required in tracked configuration |
| Subscription diagnostic settings | One per approved source (Connectivity, Management, Security and Corp); eight Activity Log categories |

The private Sandbox is outside the operational logging scope. The workspace is not configured as a private-network-only monitoring service.

## Dependencies and operation

- Governance: four approved source subscriptions and their hierarchy placement.
- Bootstrap: restricted Entra-authenticated state backend in the management subscription.
- Scoped AzureRM credentials for workspace operations and each approved diagnostic-setting source; the current operator's broader standing grants are a lab limitation.
- Register `Microsoft.OperationalInsights` in the workspace subscription and `Microsoft.Insights` in each monitored source subscription when required.
- The workspace ARM ID is the output for approved downstream diagnostic settings. Do not copy workspace keys or state content.

The `moved` block in `main.tf` preserves the deployed workspace across the resource-address rename. Review any plan for unexpected recreation or removal.

## Validation and limitations

[T-05](../../../evidence/T-05-centralised-monitoring/README.md) records the verified
diagnostic-setting destination and eight aggregated Activity Log events from four
distinct source subscriptions. Activity Logs do not replace guest, application or
resource-level telemetry. Ingestion costs, long-term retention and private
monitoring connectivity are separate design decisions.

## Deployment and source

See the [deployment and cleanup guide](../../../docs/deployment-and-cleanup.md)
for backend initialisation, plan review and safe operations.

- `main.tf`: Resource group, workspace and state-address move.
- `diagnostics.tf`: Subscription-scoped log exports.
- `providers.tf`, `versions.tf`, `variables.tf`: Provider scope, constraints and inputs.
- `outputs.tf`: Workspace resource ID.
- `terraform.tfvars.example`, `backend.hcl.example`: Non-sensitive input and backend templates.
