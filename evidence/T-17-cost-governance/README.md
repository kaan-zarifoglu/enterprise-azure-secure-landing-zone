# T-17 - Cost Governance and Cleanup Inventory

**Controls:** CTRL-08, CTRL-09; BR-05
**Status:** Pass for tested inventory and budget-configuration scope: four project subscriptions inventoried, expected validation residues absent, four owner-approved monthly budgets created, and a separate read-only configuration verification passed per operator. Sanitised transcripts captured, and the displayed December-to-date project costs reviewed from the operator's screenshot. Final invoiced expenditure and notification delivery not verified; private Sandbox excluded.
**Date:** 2026-12-21

## Procedure

Run `./scripts/Get-LabCostInventory.ps1` from the repository root using the intended lab operator. The script confirms four distinct enabled project subscriptions in the active tenant, lists groups and visible ARM resources, independently lists managed disks and attachment indicators, and queries existing subscription budgets. Windows PowerShell 5.1/PowerShell 7 mocked tests passed; the script normalises JSON arrays and omits actual tenant/subscription/principal identifiers, unrelated resource names and budget notification recipients. No resource or budget mutation occurs. A failed or unsupported query is marked inconclusive; do not treat it as an empty resource list. ARM inventory is not a billing report and does not establish zero cost, all child-resource activity, or ownership merely from a tag/name.

## Review and acceptance criteria

1. Review group scope and actual ownership. Verify earlier T-02, T-05 and T-07 disposable groups and T-10/T-11 canaries; never delete from a prefix alone. Unknown/unclassified resources are outside this cleanup scope until the owner identifies them. The private Sandbox subscription is explicitly excluded from all resource, disk and budget queries and its resources are not recorded or managed by the project. `NetworkWatcherRG` is service-managed, not a disposable project canary.
2. Verify named Corp validation NIC/VM are absent and evaluate any residual managed OS disk, attachment state and ownership before a deletion decision. Verify Terraform `enable_validation_vm = false` and a reviewed follow-up plan if any resources remain. Do not remove sibling deployment resources or state.
3. Review private endpoints, storage, workspaces/ingestion, compute, disks, public IPs, networking appliances and any paid Defender plans in their actual subscription cost views. Storage and monitoring may still cost money even when compute is absent. This script reports inventory, not live price estimates or complete billing usage.
4. Review Cost Management cost analysis for each in-scope subscription, actual billing currency, credits/offer and recent usage. Obtain owner approval for monthly amount and recipient before creating or modifying budgets. Set actual thresholds (e.g. 50/80/100 percent) and optionally forecast alerts where supported. Avoid duplicate budgets or recipients. Subscription budgets are separate scopes, not a single combined tenant limit.
5. Verify budget scope, period, amount and configured/enabled notification thresholds without publishing recipient addresses or billing identifiers. Azure budget alerts are notifications, not a hard spending cap; data and evaluation lag resource usage. Do not claim alert delivery unless a legitimate threshold event was observed.
6. Any deletion requires identified project ownership, reviewed dependencies, explicit narrow scope, and confirmation. Terraform-managed resources should be removed through a reviewed plan. Re-run the inventory and inspect Cost Management after cleanup. Keep the protected state backend until all dependent stacks are retired and state is securely archived.

## Evidence to collect

- Sanitised initial resource/disks/budget inventory, with failed queries called out.
- Approved monthly budget configuration and thresholds (redact contact details and billing IDs); actual usage separately from inventory.
- Targeted cleanup records and post-cleanup inventory or explicit owner decision to retain project resources with residual cost.

## References

- [Create and manage Azure budgets](https://learn.microsoft.com/en-us/azure/cost-management-billing/costs/tutorial-acm-create-budgets)
- [Budgets list REST API](https://learn.microsoft.com/en-us/rest/api/consumption/budgets/list)
- [Azure CLI resource inventory](https://learn.microsoft.com/en-us/cli/azure/resource)

## Initial live inventory and scope clarification - 2026-12-21

Operator-provided output for the four project subscriptions showed the following visible ARM inventory; private Sandbox results were intentionally omitted at the owner's request. Sandbox remains represented only in hierarchy/association evidence and is not part of project resource, cost or cleanup assessment.

| Project subscription | Resource groups | Visible ARM resources | Named validation VM/NIC | Subscription budgets returned |
|---|---:|---:|---:|---:|
| Connectivity | 2 | 5 | 0 | 0 |
| Management | 2 | 2 | 0 | 0 |
| Security | 1 | 2 | 0 | 0 |
| Corp workload | 3 | 10 | 0 | 0 |

Only expected project and service-managed groups were visible. No disposable test group, VM, named validation NIC, or disk appeared in the generic ARM inventory. The initial dedicated disk CLI command failed on the installed CLI's required RG argument, making that check inconclusive; it was replaced with the documented subscription-wide Compute ARM disk list API and the known Corp private endpoint NIC mapping was added. The updated four-subscription script passed mocked PowerShell 5.1/7 tests including Sandbox exclusion. Live disk/interface recheck remains pending. Do not delete the remaining Corp NIC merely because its name is not the former validation NIC. No budget or resource was created or changed.

## Corrected live inventory and approved budget design - 2026-12-21

The operator reran the corrected four-subscription inventory without inconclusive results. Connectivity (5 visible ARM resources), Management (2), Security (2) and Corp (10) contained only expected project and service-managed groups; no managed disks or named validation VM/NIC were returned by the independent checks. Corp reported exactly one NIC linked to the known private endpoint and zero other visible Corp workload NICs. No historical disposable groups remained visible in the four project subscription inventories. This establishes current absence of the expected test residues, not the method/time of historical removal or zero ongoing charges. Sandbox was excluded explicitly. No deletion was needed or performed. All four budget queries returned zero.

Owner approved monthly EUR thresholds of 5 (Connectivity), 5 (Management), 5 (Security), and 10 (Corp), summing nominally to 25 across separate subscription scopes. Proposed actual notifications 50/80/100 percent, monthly reset, 12-month validity beginning in the current month. These are alert thresholds, not a cost prediction, automatic shutdown or hard combined tenant cap. Confirm each billing currency is EUR separately before apply. Prepared `scripts/New-LabCostBudgets.ps1` with review-only default, explicit apply, local recipient entry/confirmation, pre-existing budget detection, restricted four-subscription targets and configuration readback. Mocked review and creation/readback passed in PowerShell 5.1 and 7; no real budget creation was performed by the preparation. Live budget creation and alert configuration proof remain pending. No notification delivery test is claimed.

## Live budget creation and readback - 2026-12-21

Operator confirmed billing currency and explicitly approved the four-budget creation. The executed script reported all four subscription budgets initially empty, successful creation and matching readback of amount, monthly period and enabled actual 50/80/100 percent email notification thresholds for each approved scope. Connectivity 5, Management 5, Security 5, Corp 10 (EUR nominal monthly total 25, separate budgets); start 2026-12-01, expiry 2027-11-30. Recipient address deliberately omitted. The script reported completion with no compute/storage/network changes; Sandbox remained excluded. This is operator-provided configuration evidence, not evidence that notification delivery has occurred or that spending is capped. Actual usage and future invoices are not inferred from the budget configuration.

Added the read-only `-VerifyOnly` mode to `New-LabCostBudgets.ps1` for compact visual evidence without recipients or Azure identifiers. Mocked in PowerShell 5.1 and 7; live evidence screenshot pending.

## Final budget verification - 2026-12-21

The operator ran `./scripts/New-LabCostBudgets.ps1 -VerifyOnly` and supplied the
[sanitised live transcript](01-budget-verification.txt). All four expected
subscriptions returned PASS. The amounts (EUR 5/5/5/10), reported EUR currency,
monthly period, enabled actual 50/80/100 percent email notification thresholds,
and displayed expiry of 2027-11-30 match the approved design. The nominal sum
is EUR 25 per month across separate scopes. The sanitised supplied output was reviewed; the live Azure CLI execution
was operator-performed, not independently repeated. The transcript
constitutes the configuration evidence; a screenshot is not needed to duplicate
the same proof. The recipient addresses were omitted and private Sandbox
resources were excluded. No changes were made. Delivery, actual spend and
cost-control enforcement were not tested.

## Final Cost Analysis review - 2026-12-21

The operator supplied a billing-account subscription view for December 2026
and confirmed the private Sandbox is outside the project. The
[sanitised Cost Analysis summary](02-cost-analysis-summary.txt) records only
the four project rows. Their displayed, rounded subtotal is approximately
EUR 0.31 to date, substantially below the nominal EUR 25 monthly budget
threshold sum. The exact unrounded project total and final month charges
are not established. The screenshot itself contains personal and
subscription identifiers and private Sandbox billing information; it is
deliberately not included in the repository.

No expected validation compute/disk residues remain in the earlier scoped
inventory. Retain the existing baseline (including the private endpoint,
state/workload storage and monitoring workspaces); no additional resources
or deletion are proposed from the cost snapshot. This maintains the
existing lab state, not an authorisation for further paid services.
Monitor future billed charges and budget alerts. Any teardown or new paid
deployment must undergo a separate scope, dependency and cost review with
explicit owner approval. No resource changes were performed for this review.
