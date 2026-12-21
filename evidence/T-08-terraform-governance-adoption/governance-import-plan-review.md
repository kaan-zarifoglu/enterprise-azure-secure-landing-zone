# T-08 Governance Subtest - Import Plan Review

**Date:** 2026-12-17  
**Control:** CTRL-08  
**Result:** Pass for governance brownfield adoption and post-import verification after correcting the initial import-ID error.

## First plan attempt

The operator executed `terraform plan "-out=governance-import.tfplan"` from the initialised governance root. The output showed acquisition and release of the remote-state lock and successful refresh of all eight existing management groups. The five subscription-association imports failed during resource-ID parsing.

Sanitised partial summary (not a successful plan):

```text
Terraform planned the following actions, but then encountered a problem:
Plan: 8 to import, 0 to add, 0 to change, 0 to destroy.
```

The saved plan was independently inspected using `terraform show -json` without publishing its contents:

| Check | Result |
|---|---|
| Plan applyable | False |
| Plan errored | True |
| Plan complete | False |
| Planned imports | 8 management groups |
| Planned resource create/update/delete | 0 |
| Subscription association import | Failed for all five associations |

No apply was performed. The failed binary plan was renamed to ignored `governance-import.failed.tfplan` to prevent confusion with a fresh reviewed plan. Do not commit or apply it.

## Root cause and correction

The AzureRM 5.0.0 diagnostic explicitly required the six-segment management-group subscription ARM identifier. The previous import expression used a shorter identifier that the installed provider rejected.

| | Identifier template |
|---|---|
| Rejected | `/managementGroup/<group-id>/subscription/<subscription-id>` |
| Required | `/providers/Microsoft.Management/managementGroups/<group-id>/subscriptions/<subscription-id>` |

The subscription-association import block in `terraform/stacks/01-governance/imports.tf` was updated to construct the required full identifier. No actual subscription IDs or tenant identifiers are included here. The declared resource memberships and management-group hierarchy were not changed.

After the correction, `terraform fmt -check` and `terraform validate` passed locally. These checks do not prove the subsequent Azure import will succeed.

## Successful retry and independent plan review

After the corrected import identifiers were deployed to the local configuration, the operator reran `terraform plan "-out=governance-import.tfplan"`. Terraform successfully saved the plan and released the remote-state lock.

Sanitised summary:

```text
Plan: 13 to import, 0 to add, 0 to change, 0 to destroy.
```

The saved plan was independently inspected using `terraform show -json`, with only non-sensitive verification results retained:

| Check | Result |
|---|---|
| Applyable / complete | True / true |
| Errored | False |
| Management groups to import | 8 |
| Subscription associations to import | 5 |
| Association import identifiers | All five match the approved local association inputs |
| Create, update or delete actions | 0 |
| Resource moves | 0 |
| Tenant Root Group | Not imported |

The reviewed plan satisfies the import-only acceptance criteria. The existing physical infrastructure and subscription placement are not intended to change. Apply the exact saved, reviewed plan, not an unreviewed fresh plan. Never publish the saved binary plan or its raw JSON.

## Post-apply verification - 2026-12-17

The operator confirmed completion of the reviewed import and supplied three screenshots. The screenshots were independently reviewed and confirm the plan, subsequent reconciliation and persisted governance state.

| Check | Observed result | Evidence |
|---|---|---|
| Reviewed import-only plan | 13 to import, 0 to add, 0 to change, 0 to destroy | [Plan summary](01-import-only-plan.png) |
| Post-import plan | `No changes. Your infrastructure matches the configuration.` | [No-change plan](02-governance-no-changes.png) |
| Remote state persistence | `01-governance.terraform.tfstate` exists in the `tfstate` container; blob size 15.5 KiB, lease available | [Container listing](03-remote-state-blob.png) |
| Authorised storage access | Portal shows Microsoft Entra user account authentication | [Container listing](03-remote-state-blob.png) |

The apply transcript and numeric detailed exit code were not captured separately; the reviewed plan, operator confirmation, post-import no-change message and persisted blob together establish the adoption outcome. State contents were not opened, copied or published. The broader CTRL-08 remains in progress pending CI and remaining stack/state permission validation.
