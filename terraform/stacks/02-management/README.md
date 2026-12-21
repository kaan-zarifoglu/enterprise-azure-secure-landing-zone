# Management

**Status:** Operational workspace, four subscription diagnostic settings and end-to-end Activity Log ingestion verified on 2026-12-19 (T-05). Separate management remote-state blob confirmed.

**Provider scope:** sub-platform-management.

## Current operating boundary

Maintain the operational monitoring workspace and four approved subscription
diagnostic settings. Use the existing workspace output for reviewed sources;
do not include private Sandbox or add chargeable telemetry without approval.

## Proposed implementation - 2026-12-19

Use the management subscription, region `westeurope`, a dedicated resource group `rg-alz-management-weu` and Log Analytics workspace `law-alz-management-weu`. Configure pay-as-you-go `PerGB2018`, 30-day workspace retention and disable local authentication in the pinned AzureRM 5.0.0 provider (`local_authentication_enabled = false`). Retain the lab's initial public query/ingestion connectivity until an appropriate private monitoring architecture is implemented; do not claim private network isolation. Review ingestion costs and access before enabling sources.

This root was initialised against the existing restricted state backend with the unique key `02-management.terraform.tfstate`. Local metadata review confirmed distinct governance and management state keys, matching bootstrap storage, Entra authentication and the intended management subscription context. After registering Microsoft.OperationalInsights in the management subscription, the reviewed plan successfully created two resources with no updates or deletions; the workspace ARM resource ID was returned as an output. Do not export keys. End-to-end log ingestion is not yet verified.

## Files

- `versions.tf`: Terraform and AzureRM constraints.
- `providers.tf`: Explicit tenant and subscription context.
- `variables.tf`: Starter inputs, extend once design is confirmed.
- `main.tf`: Resource composition to implement.
- `outputs.tf`: Add non-secret outputs when needed.
- `terraform.tfvars.example`: Placeholder inputs, not real identifiers.
- `backend.tf` and `backend.hcl.example`: Partial backend configuration; use after bootstrap.

See the [deployment guide](../../../docs/deployment-and-cleanup.md) before planning or applying.
