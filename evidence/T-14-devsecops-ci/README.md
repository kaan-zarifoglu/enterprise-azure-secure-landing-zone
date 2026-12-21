# T-14 - DevSecOps Static CI and Repository Security

**Controls:** CTRL-08, CTRL-09  
**Status:** Local formatting and validation passed for all six Terraform roots. Hosted GitHub CI is configured but has not yet been executed; no IaC or secret-scan finding is claimed to be resolved.

## Local checks - 2026-12-21

Using the installed Terraform 1.14.5 and previously initialised provider binaries, the recursive formatting check initially identified whitespace differences in bootstrap and Management files. Only Terraform formatting was applied; no deployment or state operation was performed. The repeat formatting check returned exit code 0. `terraform validate -no-color` succeeded independently in bootstrap and all five operational roots. The current lock files contain registry package hashes and are intended to be committed. Local validation did not authenticate to Azure, plan a deployment or execute the hosted Linux runner.

Independently reviewed the operator's [local validation capture](01-terraform-validation.png): `Test-Terraform.ps1 -SkipInit` confirms successful validation of bootstrap, governance, management, security, connectivity and Corp workload, followed by the completion message. No sensitive identifiers or local paths appear. This is local evidence only; hosted CI and all scanner results remain pending.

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
