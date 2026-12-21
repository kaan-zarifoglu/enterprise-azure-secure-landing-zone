# T-11 - Corp Network and Resource Group Governance Guardrails

**Controls:** CTRL-02, CTRL-06  
**Status:** Passed - initial tag Audit findings, project-owned RG remediation, exact tag-assignment exclusion, missing/incorrect/correct tag canaries, Public IP Deny, disposable group cleanup and no-change follow-up plan verified.

## Pre-deployment inventory - 2026-12-20

The operator supplied a no-change governance plan after T-10 and an empty Public IP list for `sub-workload-corp-prod`. A resource-group tag query returned array-valued output (PowerShell enumeration issue) with one untagged entry and one entry bearing the project, lab environment and workload-team tags. Re-run the group inventory with explicit array enumeration to confirm the exact group names before remediating. Terraform shows the workload RG uses project tags and the independently managed Defender export RG currently lacks explicit tags; live confirmation is required before claiming that this is the untagged group.

## Design and rollout

Both assignments target Corp only (`/providers/Microsoft.Management/managementGroups/corp`). The built-in `Not allowed resource types` policy (6c112d4e-5bc7-47ae-a041-ea2d9dccd749) denies `Microsoft.Network/publicIPAddresses`. This intentionally prevents standalone Public IP resources in the private workload zone without affecting platform connectivity, where approved ingress/egress services may require them. It is not a universal control over every possible public PaaS or application endpoint. Existing storage policies and NSG controls remain independent.

A custom policy definition at Enterprise checks only `Microsoft.Resources/subscriptions/resourceGroups` (All mode) for the approved `project` tag value. The Corp assignment begins with Audit to identify missing or incorrect tags without blocking operations. Remediate managed groups in their owning Terraform root, not via a persistent manual portal edit. Review compliance before changing the tag policy to Deny. The exact project value is intentionally specific to this lab; cost ownership tags in production should come from the approved enterprise taxonomy.

## Initial rollout - 2026-12-20

Local Terraform validation passed, and the operator reported a successful apply (`3 added, 0 changed, 0 destroyed`) for the custom definition and two assignments. The existing management group hierarchy remained present in the outputs. The intended Public IP effect is Deny, and the custom project-tag assignment begins in Audit. Verify live effects, scope and compliance findings before remediation; a successful apply alone is not proof of enforcement.

## Audit findings and remediation design - 2026-12-20

The operator supplied the corrected live Corp group inventory and the [tag Audit compliance capture](01-tag-audit-compliance.png). The custom policy at Corp reports 33% compliance (one of three evaluated resource groups): `rg-alz-corp-prod-weu` compliant, `rg-alz-corp-security-export-weu` and `NetworkWatcherRG` noncompliant. The screenshot confirms Audit effect, the exact scope and the recorded evaluation time.

- The Defender export RG is project-owned by the Security stack. Its Terraform definition now includes the approved project, environment, fictional security-team owner, purpose and managed-by tags; review an in-place tag-only update rather than making an unmanaged portal edit.
- `NetworkWatcherRG` is automatically created for Network Watcher resources and outside this project's managed resource-group lifecycle. The design uses one exact `not_scopes` entry for this Corp subscription's `NetworkWatcherRG` **only on the project-tag assignment**, not on the Public IP deny, Storage baseline or any other security policy. This is a scope exclusion, not a remediation or exemption. Retain the service and its resources; do not delete, move or adopt it solely to change compliance. Owner: platform team; review at final architecture/assurance review and if Network Watcher ownership changes. An excluded resource is omitted from evaluation, so a subsequent percentage must be described as compliance of the in-scope project RGs, not all three Corp RGs.

Both changes are prepared, not deployed. The tag effect remains Audit until the live update and excluded scope are verified. See [Network Watcher FAQ](https://learn.microsoft.com/en-us/azure/network-watcher/frequently-asked-questions) and [Azure Policy scope exclusion terminology](https://learn.microsoft.com/en-us/azure/governance/policy/policy-glossary).

The operator then reported a successful Security stack apply (`0 added, 1 changed, 0 destroyed`) for the prepared Defender export RG tagging remediation. The security workspace output remains present. Live tag compliance still needs a fresh evaluation. The governance assignment's exact NetworkWatcherRG exclusion remains pending deployment per the available operator evidence.

## Remediation compliance review - 2026-12-20

The operator reported deployment of the governance change and supplied [the post-remediation compliance capture](02-tag-remediation-compliance.png). Both project-owned groups now show Compliant with a newer evaluation time, confirming that the Defender export tag remediation worked. The dashboard still displays 67% (2 out of 3), including a stale/noncompliant `NetworkWatcherRG` entry whose last-evaluated timestamp predates the two newer project group evaluations. The screenshot does not establish that the exclusion is absent or present in the live assignment, nor does it demonstrate 100% evaluated-scope compliance. Verify the actual assignment's `notScopes` property and re-evaluate/refresh before promoting the effect to Deny. No additional policy exclusion or broad scope change is warranted from the stale entry alone.

The operator then directly queried the live Corp assignment via `az policy assignment show` and printed the final component of its `notScopes` entries: `NetworkWatcherRG`. This confirms the configured narrow exclusion, together with the previously reviewed compliant state of both project-owned RGs. The portal's earlier stale 67% capture remains valid as a record of remediation, not a 100% compliance report. The Terraform default for the Corp project-tag effect is now prepared as Deny; Azure enforcement still requires a reviewed apply and separate positive/negative tests. A new brownfield rollout may explicitly select Audit first.

## Enforcement rollout

The operator reported a successful apply (`0 added, 1 changed, 0 destroyed`) after the tag assignment effect was promoted to Deny. The exact Network Watcher exclusion remains part of the Terraform assignment, alongside the separate Corp Public IP deny. The live [Corp guardrail canary script](../../scripts/Test-CorpGuardrails.ps1) checks missing and wrong project tags, creates a correctly tagged disposable RG, attempts an unassociated Public IP in that RG, and verifies all attempted disposable groups are absent afterward. An observed denial must name the intended policy assignment and definition; an unrelated failure is not a pass. No existing groups are touched. Live enforcement tests remain pending.

## Live enforcement verification - 2026-12-20

Independently reviewed the operator's [live validation output](03-enforcement-validation.png) from the Corp workload subscription in West Europe. Every expected policy-specific result and the final COMPLETE marker are present:

| Check | Observed result |
|---|---|
| Missing project tag | PASS - `RequestDisallowedByPolicy`, `corp-rg-project-tag`, `require-rg-project-tag` |
| Incorrect project tag | PASS - identical assignment and custom definition |
| Correct project tag | PASS - disposable resource group created and its actual project tag verified |
| Public IP provisioning in correctly tagged RG | PASS - `RequestDisallowedByPolicy`, `corp-deny-public-ip`, built-in definition `6c112d4e-5bc7-47ae-a041-ea2d9dccd749` |
| Disposable group cleanup | PASS - all attempted groups absent |

The screenshot contains a public Microsoft built-in policy ID, descriptive lab names and a random test run suffix; no tenant/subscription identifier or credential is shown. These results validate ARM resource-group tag enforcement and the Corp public IP resource-type restriction, not all forms of public exposure or tenant-wide compliance. The narrow NetworkWatcherRG tag exclusion does not exempt any other security policy. The screenshot confirms cleanup of canaries and not an independent full subscription inventory. Run a no-change governance plan after the tests.

The operator subsequently supplied a no-change governance plan, confirming no detected drift after T-11 before preparation of the telemetry controls.

## Verification

- Review a plan for two policy assignments and one custom policy definition, with no hierarchy or workload modifications.
- Confirm Public IP policy assignment and attempt creation of a disposable, unassociated Public IP in a uniquely named Corp test group; require RequestDisallowedByPolicy from the intended assignment and remove any unexpected canary immediately. Verify no remaining Public IP resources.
- Confirm the tag audit identifies missing or incorrect values; remediate the intended existing project groups through Terraform and recheck compliance. Promote tag effect to Deny only after review; test untagged/incorrect and correctly tagged disposable resource groups separately, with cleanup.
- Capture sanitised evidence of assignment effect, scope, tested results and no unexpected changes. Do not claim comprehensive public exposure prevention from an ARM resource-type deny alone.

## References

- [Disallow resource types in your cloud environment](https://learn.microsoft.com/en-us/azure/governance/policy/tutorials/disallowed-resources)
- [Microsoft built-in Not allowed resource types](https://github.com/Azure/azure-policy/blob/master/built-in-policies/policyDefinitions/General/InvalidResourceTypes_Deny.json)
