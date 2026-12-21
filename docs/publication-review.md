# Portfolio Publication Review

**Review date:** 2026-12-21.

**Status:** Local release candidate prepared; repository remains private.
Final private commit/push, fresh hosted CI, owner review and explicit public
visibility approval remain separate release gates.

## Scope and evidence review

Review the candidate working tree, locally reachable Git history, intended
evidence, published diagram exports and discovered remote GitHub Actions
history before a visibility change. The owned lab is not a production
environment and the private Sandbox is outside the operational scope.

| Review | Result and boundary |
|---|---|
| Current candidate text | Pattern review for credential-shaped strings, absolute user paths, email-like values, UUIDs and Storage hostnames. No credential-shaped matches or real personal paths/emails were identified by the tested patterns. UUID matches were public policy/role definitions, placeholders or the private Lucid reference (now removed from the tracked candidate); Storage hostname matches were the shared Private DNS suffix. |
| Local Git history | Seven reachable commits and 168 historical text blobs inspected by pattern checks, with no credential-shaped matches. Historical sensitive-filename inventory found no state, saved plan, private input, raw-evidence or private-key candidates. Historical commit-author email is GitHub noreply. This is a scoped local-history review, not a forensic guarantee. |
| Evidence images | The initial 57 screenshots had documented visual review; four subsequently added CI/OIDC screenshots were individually rechecked. The current 61 evidence PNGs match the historical committed image content; there are no alternate historical screenshot versions in the reviewed local history. Earlier four reported redaction concerns were visually rechecked: personal paths/host, IAM operator identification and directory/error identifiers are covered in the current images. |
| Diagram and image checks | Six architecture PNGs were previously visually checked against the code, evidence and design scope. All 67 evidence/diagram PNGs decoded successfully. Offline Windows OCR processed 65/67: two GitHub screenshots were flagged for the intentional repository-owner handle and manually confirmed; two small cropped plan-output screenshots were inspected manually after OCR yielded no text. No identifying text metadata was identified in the image metadata fields reviewed. OCR is a supplemental pattern check, not an exhaustive visual or secret scan. |
| Private editable architecture source | The native Lucid master remains access-controlled. Its reference is retained in the locally ignored `docs/architecture/diagrams/source.local.md`; public-facing documents contain only repository PNGs. No sharing permissions were changed. |
| Azure cost screenshot | Operator's billing-account image included private/account identifiers and unrelated Sandbox information. Only its four in-scope cost rows were transcribed into [T-17 Cost Analysis summary](../evidence/T-17-cost-governance/02-cost-analysis-summary.txt). The original screenshot is not included. |
| GitHub repository and branches | GitHub metadata confirmed private visibility and default branch `main`. Remote branch enumeration returned `main` only. No visibility, branch rule, environment or repository setting was modified. |
| Hosted workflow history | Nine runs discovered for the seven known local commits using push, manual dispatch and pull-request event filters. All 67 returned job logs were read and checked for tested lab identifier, credential-shaped, email and Azure-labelled UUID patterns; no flagged matches. All nine artifact listings returned no artifacts. Initial historical CI failure and subsequent passes remain part of the honest development history. This does not cover inaccessible/deleted runs, unknown refs, untested patterns or future logs. |
| Risk and cost | [Risk assessment](architecture/threat-and-risk-register.md), [MCSB mapping](mcsb-control-mapping.md), [T-09](../evidence/T-09-assurance-review/README.md) and [T-17](../evidence/T-17-cost-governance/README.md) document scoped outcomes and limitations. The existing lab remains in place. |
| Licence | Owner selected [MIT](../LICENSE) for author-owned code and original documentation. [Third-party notice](../NOTICE.md) excludes third-party rights; screenshots/icons are not relicensed. |
| Final local candidate validation | All 54 intended Terraform source files passed format checks and all six roots passed local `terraform validate` with the already initialised providers, without backend init, plan or apply. The unrestricted recursive local format check flagged only an ignored/private `terraform.tfvars`; the private input was deliberately left unchanged and excluded from the publication candidate. All 425 relative Markdown links across 65 candidate Markdown files resolved; no sensitive filename candidates in the 226-file candidate inventory. |

This review did not use Azure credentials, access state contents, deploy resources,
remove administrative access, alter remote repository settings or publish the
repository. It complements the existing Trivy gate, not a substitute for a fresh
CI run on the final release candidate.

## Final release gates

- [x] Reconcile tested scope with the control matrix, architecture PNGs, MCSB
  mapping, risk register and latest read-only configuration results.
- [x] Review current/historical evidence and discovered hosted logs using the
  stated scope and limitations; exclude raw billing screenshot and native
  private diagram link.
- [x] Review costs and retained-resource inventory; no new spend or teardown.
- [x] Select licence and document third-party materials.
- [x] Review local candidate file inventory, verify relative links, Terraform
  source formatting and local six-root configuration validation.
- [ ] Review final Git staged file list; confirm ignored state/plan/inputs,
  raw evidence, local diagram source and credentials are absent.
- [ ] Commit and push the approved final candidate while still private;
  verify the new hosted Terraform CI result, including format, six root
  validations, lint, secret check and HIGH/CRITICAL gate/negative regression.
- [ ] Review GitHub repository rules/workflow permissions and OIDC environment
  protections before and after a visibility change. Required merge protection
  is not currently verified; do not claim it or enable a paid plan silently.
- [ ] Obtain explicit owner approval for publishing the intended GitHub
  repository. Public visibility also exposes available Actions history and
  logs and permits forking. Recheck rulesets after the change; no Azure
  credential/deployment permissions may be broadened for publication.
- [ ] Verify public README, diagrams/evidence links and CI status as a reader
  without privileged access, after approved publication.

The last four release actions do not follow automatically from a successful
technical review. A failed gate, discrepancy or new sensitive detail must be
resolved before public publication.

## References

- [GitHub: setting repository visibility](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/managing-repository-settings/setting-repository-visibility)
- [GitHub: licensing a repository](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/licensing-a-repository)
- [SPDX: MIT License](https://spdx.org/licenses/MIT.html)
- [Security and Responsible Use](../SECURITY.md)
