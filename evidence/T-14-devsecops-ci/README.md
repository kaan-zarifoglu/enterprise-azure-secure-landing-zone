# T-14 - DevSecOps Static CI and Repository Security

**Controls:** CTRL-08, CTRL-09  
**Status (2026-12-22):** Pass for static CI and verified default-branch rule scope. All six Terraform roots validated; the reviewed main CI passed all eleven jobs including the real HIGH/CRITICAL gate and negative regression. The operator-provided live workload ACL readback passed on 2026-12-21. The active ruleset requires pull requests and ten CI checks, with no configured bypass actors. Eight medium/low advisory findings remain. State telemetry, independent reviewer/deployment approval and independent deployment/state permissions remain unverified or design-only.

The dated sections below preserve the original verification sequence; intermediate pending items describe their historical stage, not the current repository status.

## Local checks - 2026-12-21

Using the installed Terraform 1.14.5 and previously initialised provider binaries, the recursive formatting check initially identified whitespace differences in bootstrap and Management files. Only Terraform formatting was applied; no deployment or state operation was performed. The repeat formatting check returned exit code 0. `terraform validate -no-color` succeeded independently in bootstrap and all five operational roots. The current lock files contain registry package hashes and are intended to be committed. Local validation did not authenticate to Azure, plan a deployment or execute the hosted Linux runner.

Independently reviewed the operator's [local validation capture](01-terraform-validation.png): `Test-Terraform.ps1 -SkipInit` confirms successful validation of bootstrap, governance, management, security, connectivity and Corp workload, followed by the completion message. No sensitive identifiers or local paths appear. This is local evidence only; see the first hosted execution record below for later results.

## CI design

The validation-only GitHub workflow runs on pull requests, push to main and manual dispatch, including documentation changes so committed source can be checked for secrets. It uses read-only repository permissions, no Azure credentials or OIDC token, no remote backend access, no plan/apply and no persisted checkout credentials. Action references use verified upstream commit SHAs and pinned tool versions. Each Terraform root uses its committed lock file in read-only mode; Linux runner/provider checksum compatibility remains to be verified on a first hosted run.

| Job | Purpose | Initial behavior |
|---|---|---|
| format | Terraform formatting | Fail on mismatch |
| validate | Offline Terraform syntax/configuration with backend disabled | Fail on error |
| lint | TFLint recursive configuration checks | Fail on lint issue |
| iac-security-review | Trivy misconfiguration finding inventory | Advisory on findings until baseline review; tool errors remain failures |
| secrets | Trivy filesystem secret detection | Fail on detected secrets |

The secret scan inspects checked-out files, not historical Git commits or screenshot pixels. Review image redaction and Git history separately before public sharing. Static findings are not proof of deployed security or compliance. Review actual IaC findings individually, remediate meaningful risks and document any narrowly justified lab exceptions with owner, scope, compensating control and review date before enabling an enforced severity gate. No global exclusion or suppression has been added. Do not introduce cloud deployment credentials into the PR workflow; separately design OIDC and protected deployment approvals.

## Verification

- Run `./scripts/Test-Terraform.ps1 -SkipInit` from the repository root for already-initialised local roots, and capture the output.
- On the first approved GitHub repository push, capture the workflow job results and inspect the IaC findings; verify failed lint/secret issues block the appropriate checks. A successful advisory job does not mean no findings exist.
- Verify remote branch rules and required checks separately before claiming an enforced merge gate.
- Review GitHub Action/tool pins and dependency updates periodically; use trusted upstream releases and avoid adding long-lived deployment credentials.

## First hosted execution - 2026-12-21

[Terraform CI run 1](https://github.com/kaan-zarifoglu/enterprise-azure-secure-landing-zone/actions/runs/50858187742), push to `main`, commit `1f7e5cc`: overall failure. Reviewed all ten job results and their logs through GitHub. Sanitised summary (not raw logs):

| Check | Observed result |
|---|---|
| Format | Pass |
| Validate (all six roots) | Fail; backend-disabled init succeeded with provider lock warnings, but validate rejected installed Linux provider package checksums (AzureRM; Governance provider plugins also reported missing/corrupted). |
| TFLint | Fail; missing Terraform version constraints in Bootstrap, Governance and Management; unused Governance `location` input. |
| Trivy configuration scan | Advisory execution passed; 10 findings (1 critical, 1 high, 6 medium, 2 low). |
| Trivy filesystem secret gate | Pass for checked-out files; does not establish historical or screenshot sanitisation. |

### Remediation in progress

- Retain `-lockfile=readonly` in CI. Generate provider lock hashes for both `windows_amd64` and `linux_amd64` from the official registry in all six roots using `terraform providers lock -platform=windows_amd64 -platform=linux_amd64`. Confirm provider versions are unchanged; do not edit or fabricate checksums. The first local attempt could not resolve the registry hostname in the execution environment. The operator subsequently completed cross-platform locking successfully for all six roots on 2026-12-21, with packages reported as signed by HashiCorp. Independent review of the working-tree diffs confirmed exactly seven additional h1 checksums (six AzureRM entries and one AzureAD entry), no removed checksums, and unchanged provider versions (AzureRM 5.0.0, AzureAD 3.10.0). Hosted revalidation passed in run 2.
- Added the existing repository's Terraform version constraint to the three roots missing it. The Governance location input now supplies the Allowed Locations policy parameter and is explicitly constrained to the already approved `westeurope` region. Existing local input matches; expected same deployed policy parameters; no Azure plan/apply executed. After these edits, `terraform fmt -check -recursive terraform` and `./scripts/Test-Terraform.ps1 -SkipInit` both passed locally for all six roots. Hosted lint and validation subsequently passed in run 2; the initial findings are closed.
- The setup action also emitted a Node runtime deprecation warning. Review a trusted compatible action revision separately; no unverified pin changes.

### Finding triage (proposed dispositions; no suppressions yet)

| Finding | Target | Assessment / follow-up |
|---|---|---|
| AZU-0010 High | State storage | Intentional deny-by-default and no trusted-service bypass; broad bypass would weaken state network isolation. Confirm service requirements and record a scoped exception. |
| AZU-0012 Critical | Workload storage | Contextual finding: public network disabled, private endpoint deployed, T-04 verifies the tested path. Review explicit deny-by-default network ACL as defence in depth, including provider behaviour and exceptions, before any apply. |
| AZU-0057 Medium | State storage | Genuine logging coverage gap in bootstrap IaC. Assess Blob diagnostic settings to existing Security workspace, cost and dependency direction; verify ingestion if approved. |
| AZU-0057 Medium | Workload storage | Scanner does not account for separate Blob service diagnostic setting in `diagnostics.tf`; T-12 verified OAuth list and denied-write logs. Scope any exception to this resource/check. |
| AZU-0058 Low (2) | Both accounts | LRS selected for lab cost; regional outage risk remains. Review RPO/RTO and production replication requirements. |
| AZU-0060 Medium (2) | Both accounts | Microsoft-managed encryption is not absence of encryption; CMK provides additional ownership/revocation control. Defer pending key lifecycle, recovery, cost and requirement review. |
| AZU-0061 Medium (2) | Both accounts | Double encryption not configured. Account-level infrastructure encryption must be chosen at creation; do not replace existing state or workload storage to satisfy a scanner. Review for future accounts if required. |

Owners: platform/security project owner. Review dispositions before enforcing the baseline or publication; record approval, scope, compensating controls and expiry for each accepted exception. No blanket ignores, no Azure resource changes, no costs approved, and no claim that the advisory scan is clean.

References: [Terraform provider lock command](https://developer.hashicorp.com/terraform/cli/commands/providers/lock), [Azure storage network security](https://learn.microsoft.com/en-us/troubleshoot/azure/azure-storage/blobs/networking/best-practices-for-storage-network-security), [Infrastructure encryption](https://learn.microsoft.com/en-us/azure/storage/common/infrastructure-encryption-enable).

## Second hosted execution - 2026-12-21

[Terraform CI run 2](https://github.com/kaan-zarifoglu/enterprise-azure-secure-landing-zone/actions/runs/50859722535), push to `main`, commit `19f999b`: overall success. Independently reviewed all ten GitHub job results and validation/lint/scan logs. Formatting passed, all six Linux backend-disabled initialisations and validations passed with the read-only lock files, TFLint passed without findings and the filesystem secret gate passed. No provider checksum failure recurred. The advisory Trivy configuration scan still reports the same 10 findings (1 critical, 1 high, 6 medium, 2 low); a green job is not evidence that these risks are resolved. The setup action Node runtime deprecation warning remains. No Azure operations or deployments were performed by this workflow. The hosted format, validation, lint and current-source secret checks are verified; IaC remediation, scoped exception review, enforcement and merge protection remain pending.

Independently reviewed the operator's [hosted pipeline screenshot](02-github-actions-success.png): run 2 shows the successful overall conclusion and all ten job indicators, including the advisory IaC job. Only the intended repository identity, public action revision references and job names are visible; no Azure identifiers, secrets, tokens or local paths are visible. The annotation count is consistent with the previously reviewed setup-action runtime deprecation warning.

## Risk-based IaC hardening preparation - 2026-12-21

Prepared [ADR-0006](../../docs/decisions/0006-iac-security-gate.md), an explicit workload default-deny network ACL and an independent HIGH/CRITICAL Trivy gate while retaining the all-severity advisory inventory. Two resource-specific, expiring AZU-0010 exceptions are proposed for owner review because the intended designs prohibit trusted-service bypass; no broad ignores. Bootstrap Blob diagnostic settings are prepared as opt-in (default null) pending cost approval. All six local Terraform format/validate checks passed after these changes. No live plan/apply, hosted enforcement run, negative gate test, state telemetry proof or merge protection verification has yet occurred. The existing run 2 evidence establishes only the previous CI configuration.

## Third hosted execution - 2026-12-21

[Terraform CI run 3](https://github.com/kaan-zarifoglu/enterprise-azure-secure-landing-zone/actions/runs/50862680887), commit `e00b3cd`, completed successfully. All eleven job conclusions verified; independently reviewed lint, secret and both Trivy logs. The new gate ran Trivy config with severity HIGH,CRITICAL and exit code 1, and passed. The full advisory scan returned exactly eight remaining issues: AZU-0057, AZU-0058, AZU-0060 and AZU-0061 on each Storage account (six Medium, two Low). AZU-0012 no longer appears after the Terraform ACL change. AZU-0010 is covered by the two time-limited, resource-specific exceptions in ADR-0006; the absence of a reported finding is not equivalent to removal of an underlying exception. The operator committed and pushed the reviewed baseline; no cloud changes were made by CI. Live ACL verification, negative gate test, required check/merge protection and state telemetry approval remain pending.

## Workload ACL plan review - 2026-12-21

Operator generated the saved `hardening-acl.tfplan` in the Corp workload root. Independently inspected the saved plan JSON locally without exposing identifiers or sensitive values. Exactly one proposed in-place update (`azurerm_storage_account.workload_data`); zero additions or deletions. Public network access remains false before and after. Planned network rules set default action Deny, bypass None, no IP or virtual-network allow rules and no private-link resource instance exceptions. No other resource actions. The saved plan is gitignored. Live apply, configuration readback and repeat plan remain pending; plan review is not evidence of deployment.

Operator reported a post-change Terraform plan with `No changes. Your infrastructure matches the configuration.` This establishes reported Terraform reconciliation after the reviewed ACL plan. The independent Azure CLI readback attempt did not complete because the example used an incorrect Terraform output name. The correct output is `workload_storage_account_id`; pass it to `az storage account show --ids` to avoid ambiguity about the current CLI subscription. The apply summary was not supplied, and direct ARM configuration readback and renewed private data-plane access tests are still pending. No new Azure compute is required merely to capture the management-plane readback.

## Negative gate regression preparation

Added a scanner-only fixture outside the Terraform deployment roots and a second step in the existing `iac-security-gate` job. The step uses the installed pinned Trivy CLI with the gate's HIGH/CRITICAL severity and exit code 1, and verifies both the exact failure status and the expected AZU-0012 critical finding. The fixture has no Azure credentials or identifiers and is never applied. Local formatting of the fixture and all actual roots passed. Hosted regression execution is pending; Trivy is not installed in the local execution environment. This test is intentionally independent of live resource deployment and does not verify protected-branch merge enforcement.

## Fourth hosted execution - 2026-12-21

[Terraform CI run 4](https://github.com/kaan-zarifoglu/enterprise-azure-secure-landing-zone/actions/runs/50865936400), commit `06e0dfc`: all eleven jobs passed. Independently reviewed the actual `iac-security-gate` job log. The real gate succeeded; its subsequent isolated fixture was scanned by Trivy 0.77.0 and returned one Critical failure, AZU-0012, with exit code 1. The script verified the status and exact finding and emitted `PASS: negative canary was rejected by the HIGH/CRITICAL gate (AZU-0012, exit code 1)`. Green CI is expected because rejection was the test's acceptance criterion. No Terraform plan/apply or Azure authentication occurred. This verifies scanner enforcement for the tested fixture, not repository merge protection or live cloud denial. Hosted T-14 static CI scope passed.

Independently reviewed the operator's [negative gate screenshot](03-iac-security-gate-success.png). The successful job list, Critical AZU-0012 report and expected exit-code-1 PASS message are visible. Displayed resource names are synthetic fixture values; no actual Azure identifiers, secrets, tokens or local paths are visible. This is a scanner-only result, not a live Azure deployment test.

## Final configuration readback preparation

The read-only `scripts/Get-CorpSecurityConfiguration.ps1` checks the current
workload storage security settings and ACLs plus T-06 subnet/NSG configuration
against the tracked baseline. Local mocked expected, drift and failed-query
scenarios passed; live execution and sanitised output remain pending.
Run it from the repository root in an authenticated operator session.
Do not treat an inconclusive or failed check as a successful readback.
No traffic is generated, no state is accessed and no Azure resource changes.

## Live workload Storage configuration readback - 2026-12-21

The operator supplied the [sanitised combined T-06/T-14 transcript](../T-06-network-segmentation/11-corp-security-configuration.txt).
All 21 checks passed, including all seven Storage configuration checks:
disabled public network access, disabled anonymous Blob and shared-key access,
HTTPS-only with minimum TLS 1.2, default ACL Deny, bypass None and no returned
IP/VNet/resource allow exceptions. The read-only script queried the specific
project account via ARM. The sanitised supplied output was reviewed against the tracked baseline;
the live Azure CLI command was executed by the operator. The result
closes the pending workload ACL configuration readback for ADR-0006, not a
renewed private data-plane test, state telemetry test, or merge protection test.
No state access or Azure resource changes occurred during readback.

## Public repository rule and static CI verification - 2026-12-22

| Check | Observed outcome |
|---|---|
| Reviewed default-branch commit | `f9e5790`; [Terraform CI](https://github.com/kaan-zarifoglu/enterprise-azure-secure-landing-zone/actions/runs/51001601669) reported success, all eleven jobs passed |
| Required gate | Real HIGH/CRITICAL gate succeeded; the isolated AZU-0012 Critical fixture returned exit code 1 and the expected PASS marker |
| Advisory findings | Six Medium and two Low; zero High/Critical reported by the current real configuration scan, subject to the two documented expiring exceptions |
| Secret scan | Current-source filesystem secret job passed |
| Branch rules | [main-branch-protection](https://github.com/kaan-zarifoglu/enterprise-azure-secure-landing-zone/rules/30160518) active on the default branch; PR required; deletion and non-fast-forward updates restricted; no configured bypass actors |
| Required checks | format, lint, six root validations, iac-security-gate and secrets (ten checks); strict status-check policy |
| Reviewer and deployer boundaries | Zero required approving reviewers in this solo lab. The all-severity advisory scan is informative, not a required merge check. No independent deployment approval or hosted apply verified. |

Repository metadata, the ruleset and actual job logs were inspected. The preceding
documentation PRs were merged only after their CI completed. This establishes
the configured rules and successful permitted merge path, not a separately
attempted prohibited direct push or failed-check merge test. GitHub environment
branch policy and live Azure role-assignment state were not reinspected in this
review. No Azure authentication, Terraform plan/apply or state access was performed.
