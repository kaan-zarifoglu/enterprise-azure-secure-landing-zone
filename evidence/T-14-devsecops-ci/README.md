# T-14 - DevSecOps Static CI and Repository Security

**Controls:** CTRL-08, CTRL-09  
**Status:** Local formatting and validation passed for all six Terraform roots. First hosted CI run completed with failures; findings triaged below. Remediation and enforcing IaC baseline remain pending.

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

- Retain `-lockfile=readonly` in CI. Generate provider lock hashes for both `windows_amd64` and `linux_amd64` from the official registry in all six roots using `terraform providers lock -platform=windows_amd64 -platform=linux_amd64`. Confirm provider versions are unchanged; do not edit or fabricate checksums. The first local attempt could not resolve the registry hostname in the execution environment. The operator subsequently completed cross-platform locking successfully for all six roots on 2026-12-21, with packages reported as signed by HashiCorp. Independent review of the working-tree diffs confirmed exactly seven additional h1 checksums (six AzureRM entries and one AzureAD entry), no removed checksums, and unchanged provider versions (AzureRM 5.0.0, AzureAD 3.10.0). Hosted revalidation remains pending.
- Added the existing repository's Terraform version constraint to the three roots missing it. The Governance location input now supplies the Allowed Locations policy parameter and is explicitly constrained to the already approved `westeurope` region. Existing local input matches; expected same deployed policy parameters; no Azure plan/apply executed. After these edits, `terraform fmt -check -recursive terraform` and `./scripts/Test-Terraform.ps1 -SkipInit` both passed locally for all six roots. Hosted lint and validation must still be rerun before closing findings.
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
