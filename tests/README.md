# Security Validation Plan

**Status:** Laboratory validation plan; executed results, partial outcomes and limitations are tracked in the [evidence register](../evidence/README.md). Use dedicated owned lab resources, non-sensitive test data and approved test identities.

| Test | Control | Procedure | Expected result |
|---|---|---|---|
| T-01 | CTRL-01 | Inspect management group membership and intended subscription placement. | Each subscription has expected parent and scope. |
| T-02 | CTRL-02 | Attempt a deliberately disallowed resource deployment under a reviewed deny assignment. | Policy blocks the noncompliant deployment and identifies the assignment. |
| T-03 | CTRL-03 | Test one approved and one prohibited action using a delegated test identity. | Approved action succeeds; unauthorised action denied. |
| T-04 | CTRL-04 | Resolve and access the protected resource from an authorised private client, then test public access externally. | Private authenticated access succeeds; public access denied. |
| T-05 | CTRL-05 | Generate harmless control-plane activity and query the intended central workspace. | Event is queryable with expected subscription and timestamp. |
| T-06 | CTRL-06 | Test allowed and blocked flows, inspect routes and NSGs; verify optional firewall path and logs if deployed. | Intended flows succeed, prohibited flows fail; inspection evidenced only if deployed. |
| T-07 | CTRL-07 | Attempt a supported regional resource deployment in a denied region. | Policy denies deployment in prohibited location. |
| T-08 | CTRL-08 | Run format/validate; review and deploy an approved plan, then run a repeat plan. | Checks pass and repeat plan has no unexpected changes. |
| T-09 | CTRL-09 | Reconcile implemented requirements, controls, tests and evidence. | Each implemented control is traceable to an actual result and evidence. |
| T-10 | CTRL-02, CTRL-03, CTRL-04 | Stage enhanced storage policies in Audit; review compliance, promote network/shared-key controls to Deny and test isolated compliant/noncompliant canaries. | Each new Deny rule blocks its prohibited setting; compliant provisioning succeeds; private endpoint existence audited separately. |
| T-11 | CTRL-02, CTRL-06 | Deny creation of an unassociated Public IP in Corp; Audit and remediate approved project tag on Corp resource groups, then test tag enforcement after promotion. | Intended Public IP and tag violations denied; correctly tagged resource group allowed; temporary resources removed. |
| T-12 | CTRL-02, CTRL-05 | Audit required Blob diagnostics, route data-plane logs to Security workspace, generate allowed list and denied write, and query fresh events. | The intended diagnostic configuration becomes compliant, both data-plane outcomes are observable in `StorageBlobLogs`, and a scoped detection query identifies the denied write. |
| T-13 | CTRL-03, CTRL-05 | Verify SOC group-based workspace-scoped log access with an authorised test user and confirm no broader management access. | Approved queries succeed under the narrow workspace role; unrelated workspace access/configuration write permissions are not granted; temporary membership removed. |
| T-14 | CTRL-08, CTRL-09 | Validate every Terraform root, run lint and static security scans in credential-free CI, review actual findings and merge controls. | Format/validation and required gates pass; security findings individually evaluated, with documented scoped exceptions where necessary. |
| T-15 | CTRL-03, CTRL-08 | Establish optional GitHub OIDC read-only federation, verify intended ARM resource-group read and authorization-specific denial at adjacent scope. | Approved workflow authenticates without a client secret and only queries its assigned RG; outside scope denied; no backend/data-plane grant or deployment. |
| T-16 | CTRL-03, CTRL-09 | Inventory operator privileges; review recovery paths, remove only temporary root elevation and verify retained project/state access. | Root elevation removed; required scoped access retained. No unrelated role changes; residual privilege risks documented. |
| T-17 | CTRL-08, CTRL-09 | Inventory resource groups, visible ARM resources, disks and budgets; review actual costs and approved budget thresholds and narrowly scoped cleanup. | Known resources and candidate residues identified, budget scope and alerts verified if configured, cleanup or explicit retention documented; no automatic deletion or claim of a hard cap. |

For negative tests, use a harmless canary in an explicitly scoped disposable lab resource group, and clean it up promptly if a deployment unexpectedly succeeds.

Static checks run in [Terraform CI](../.github/workflows/terraform-ci.yml); scoped live/configuration tests and inventory checks are documented in [engineering scripts](../scripts/README.md). Static checks do not replace runtime or effective-access evidence. Record additional results using the [evidence template](../evidence/test-result-template.md).

### T-14 negative static gate test

`fixtures/trivy-negative/main.tf` is a synthetic, deliberately noncompliant Terraform-only input outside all deployment roots. Never initialise, plan or apply this fixture. The `iac-security-gate` job first checks real infrastructure code, then scans the isolated fixture with the installed pinned Trivy version, HIGH/CRITICAL severity and exit code 1. The test only passes when the scanner returns exactly 1 and reports AZU-0012 (CRITICAL); a setup failure or unrelated finding alone is not sufficient. No Azure credentials or resources are used.
