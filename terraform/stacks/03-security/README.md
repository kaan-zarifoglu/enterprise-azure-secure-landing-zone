# Security

**Status:** Security workspace, separate state, Corp Defender export, post-import no-change plan and actual recommendation ingestion verified on 2026-12-20 (T-05).

**Provider scope:** sub-platform-security.

## Current operating boundary

Maintain the dedicated security workspace, Corp Defender export, workload Blob
telemetry and workspace-scoped SOC access (T-05/T-12/T-13). Sentinel and additional
paid Defender workload protection remain optional design extensions requiring
explicit cost and test approval.

## Proposed security workspace - 2026-12-19

Create a dedicated resource group `rg-alz-security-weu` and Log Analytics workspace `law-alz-security-weu` in `sub-platform-security`, West Europe, using PerGB2018 and 30-day workspace retention for the initial lab. Disable local authentication. Unlike the operational workspace, set `allow_resource_only_permissions = false` to require workspace permissions for security log access, rather than automatically allowing resource-context access based only on workload resource permissions. This is a proposed access-control boundary, not a verified effective-access test.

The provider targets the security subscription; the backend still resides in the management subscription and uses the distinct state key `03-security.terraform.tfstate`. Do not switch the backend storage subscription or reuse another stack's key. Register Microsoft.OperationalInsights in the security subscription when needed. Export only the workspace ARM resource ID. No paid Defender plan or Sentinel integration is enabled at this stage.

## First implementation attempt - 2026-12-19

Terraform initialisation resolved AzureRM 5.0.0, local configuration validation and formatting passed, and backend metadata confirmed the distinct security state key, same management storage and Entra authentication. The reviewed plan proposed two additions with the intended security workspace settings. Apply created `rg-alz-security-weu`; workspace creation failed with HTTP 409 `MissingSubscriptionRegistration` for Microsoft.OperationalInsights. Register that namespace specifically in `sub-platform-security`, then review the remaining plan. Do not remove the existing resource group or state. Expected remaining change: one workspace creation.

The operator subsequently reported successful apply. Next capture the workspace overview (including Require workspace permissions) and separate security state blob. Review the existing Defender for Cloud pricing tiers on the corporate workload subscription before making any changes. Start with Foundational CSPM and explicitly review costs before enabling paid Defender CSPM, workload protection plans or Sentinel. Continuous export of posture recommendations to the security workspace is the proposed next telemetry design; ingestion and retention costs still require review.

## Defender for Cloud baseline inventory - 2026-12-19

The operator registered Microsoft.Security on the Corp subscription and inspected its existing pricing plans. CloudPosture and all listed resource workload protection plans reported `Free`; FoundationalCspm and Discovery reported `Standard`. Foundational CSPM is a distinct free offering from paid Defender CSPM (CloudPosture). Do not infer the billing impact of the separate Discovery flag solely from its tier label or modify it without review. No paid Defender plan was intentionally enabled by the project. Preserve the observed configuration and review actual costs separately.

## Proposed continuous export

Use an explicitly scoped AzureRM provider alias for the Corp subscription, a dedicated source-side resource group and a Microsoft.Security automation scoped to that subscription. Export streaming security assessments (recommendations) to the existing security workspace in the Security subscription. Keep the workspace resource and the automation under the security Terraform root while retaining distinct source and destination subscription contexts. Do not duplicate the operational Activity Log export or enable paid Defender plans as a prerequisite. Recommendation export is event-driven; an empty initial workspace is not proof of failure. Actual security telemetry remains to be evidenced after deployment.

Initial configuration review confirmed correct default Security and aliased Corp provider contexts, matching Corp subscription input, source scope and workspace reference. The first plan rejected the older action type `loganalytics`; the installed AzureRM 5.0.0 diagnostic requires `Workspace` for the Log Analytics destination. Correct the enum and review a new plan before applying.

After correcting the action type, apply created the Corp-side export resource group but Microsoft.Security rejected the automation with HTTP 400, indicating the input workspace resource ID could not be found. The returned ID matches the intended cross-subscription security workspace reference; cross-subscription destinations are supported by Defender continuous export. Verify the destination workspace through Azure Resource Manager and check resource-provider registration, workspace solution and permission prerequisites before retrying. Do not delete the partially created resource group or weaken the workspace's authentication settings as an unverified workaround. The precise cause remains under investigation.

The operator confirmed Microsoft.OperationsManagement was `NotRegistered` in the destination Security subscription. Register only this required namespace and retry after registration; whether this resolves the workspace-validation error remains to be verified.

A subsequent reviewed plan showed one automation addition and refreshed both existing resource groups and the destination workspace successfully. Apply still returned the same workspace-validation HTTP 400. Provider registration alone did not resolve it. Next check whether the documented `SecurityCenterFree` Log Analytics solution exists at the destination and whether the operator has the required solution permissions. If absent, consider managing the free solution explicitly with Terraform and make export depend on its provisioning; do not enable paid plans or local authentication simply to troubleshoot.

The operator confirmed the destination had no solution and implemented `azurerm_log_analytics_solution.defender_free` with product `OMSGallery/SecurityCenterFree` and the export dependency. Apply successfully created the solution, but the automation still returned the identical HTTP 400. The workspace and solution therefore exist. Next compare behaviour with the official Defender portal Continuous Export workflow, using the exact same source, destination and recommendations-only scope. If it succeeds, adopt the portal-created automation into Terraform rather than deploying a duplicate. If it fails, retain the Azure tracking details privately and investigate platform/permission prerequisites. Neither solution creation nor provider registration has been established as the original root cause.

The operator used the official portal workflow; the security workspace was selectable in the separate destination subscription. A subsequent CLI inventory confirmed an automation named `ExportToWorkspace` in the intended Corp resource group `rg-alz-corp-security-export-weu`. This establishes successful resource creation through the portal, but not the exact cause of the earlier Terraform API failures or actual delivery of recommendations. Update the Terraform name to the observed Azure name, use a declarative import block referencing the full automation ARM ID, and independently review the import-only plan. Reconcile any portal-generated filters or fields explicitly; do not create a duplicate export or apply unreviewed changes.

Initial import preview: one import, zero additions/deletions and one in-place change. The portal-created action stores the destination ARM ID entirely in lowercase, whereas the Log Analytics workspace provider returns mixed casing. The portal also created an explicit `Assessments` rule set (`type`, `String`, `Contains`, `Microsoft.Security/assessments`). Preserve both observed properties in Terraform using `lower()` on the workspace ID and an equivalent `rule_set` block before rerunning the import-only plan. The casing discrepancy is an observed difference, not a proven cause of the prior Azure validation failures.

Corrected import preview reviewed: `1 to import, 0 to add, 0 to change, 0 to destroy`. The target ID and assessment rule now match the deployed automation. The operator supplied the successful apply summary: one imported, zero added, changed or destroyed. The portal-created Continuous Export configuration is now managed by Terraform. On 2026-12-20, screenshots independently confirmed the persisted security state blob, active workspace, intended continuous export configuration and no-change follow-up plan. The SecurityRecommendation query returned 28 records, verifying actual delivery. See [T-05](../../../evidence/T-05-centralised-monitoring/README.md).

## Files

- `versions.tf`: Terraform and AzureRM constraints.
- `providers.tf`: Explicit tenant and subscription context.
- `variables.tf`: Starter inputs, extend once design is confirmed.
- `main.tf`: Resource composition to implement.
- `outputs.tf`: Add non-secret outputs when needed.
- `terraform.tfvars.example`: Placeholder inputs, not real identifiers.
- `backend.tf` and `backend.hcl.example`: Partial backend configuration; use after bootstrap.

See the [deployment guide](../../../docs/deployment-and-cleanup.md) before planning or applying.
