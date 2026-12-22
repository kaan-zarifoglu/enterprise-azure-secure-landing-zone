# Security

**Status:** Dedicated security workspace, Corp Defender export, persisted
remote state, post-import no-change plan and actual recommendation ingestion
verified on 2026-12-20 ([T-05](../../../evidence/T-05-centralised-monitoring/README.md)).
Blob telemetry and delegated SOC log access were subsequently verified in
[T-12](../../../evidence/T-12-blob-security-logging/README.md) and
[T-13](../../../evidence/T-13-security-workspace-rbac/README.md).

**Provider scope:** `sub-platform-security` with an explicit Corp provider alias.
**State key:** `03-security.terraform.tfstate`.

## Purpose and implemented resources

Separate security telemetry from the operational monitoring destination and
restrict security-log access.

| Resource | Configuration |
|---|---|
| Resource group and workspace | `rg-alz-security-weu`, `law-alz-security-weu`, West Europe; PerGB2018; 30-day retention |
| Workspace access | Local authentication disabled; Require workspace permissions configured and verified |
| Supporting solution | `SecurityCenterFree` Log Analytics solution |
| Defender export | Corp-side `ExportToWorkspace` automation in `rg-alz-corp-security-export-weu`; streaming assessments/recommendations directed to the security workspace |

The governance and workload roots own the scoped SOC role assignment and Blob diagnostic settings respectively. The security root exports the workspace ARM ID for those consumers; it does not duplicate their resources.

## Dependencies and brownfield adoption

- Governance and approved security/Corp subscription scopes.
- Management state backend with a distinct key, not another root's state.
- Register required Azure resource-provider namespaces at the relevant subscription scopes before reviewing plans and accessing the workspace.
- The Corp provider alias owns the source automation; the default provider owns the destination workspace.

Initial direct automation creation reached Azure but failed with workspace validation errors. The export was successfully created through the Defender portal and subsequently adopted using `imports.tf`. The resource definition preserves the observed assessment filter and lowercased destination ARM ID. The corrected import-only plan reported one import and no resource changes; the follow-up plan reported no changes. The precise cause of the earlier API failures was not established. Do not create a duplicate export or weaken authentication as a workaround.

For a new environment, review the existing automation and declarative import prerequisite before planning.

## Validation and limitations

[T-05](../../../evidence/T-05-centralised-monitoring/README.md) records 28 observed SecurityRecommendation records, not 28 distinct findings. The workspace and export configuration were verified; separate Blob telemetry and SOC tests cover only their documented scope. Paid Defender workload plans, Microsoft Sentinel, automated incidents, broader source coverage and private monitoring connectivity remain extensions. Review ingestion costs and access privileges before enabling new sources.

## Deployment and source

See the [deployment and cleanup guide](../../../docs/deployment-and-cleanup.md) and [monitoring architecture](../../../docs/architecture/monitoring.md).

- `main.tf`: Workspace, resource group and supporting solution.
- `defender.tf`, `imports.tf`: Corp export resources and reviewed brownfield adoption.
- `providers.tf`, `versions.tf`, `variables.tf`: Subscription contexts, constraints and inputs.
- `outputs.tf`: Workspace resource ID.
- `terraform.tfvars.example`, `backend.hcl.example`: Non-sensitive input and backend templates.
