# Security and Responsible Use

This repository is a learning portfolio for an authorised, isolated Azure lab, not validated production infrastructure.

- Never commit credentials, tokens, private variables, state or plan artifacts.
- Review subscription scope, role assignments, policy changes and plans before deployment.
- Use dedicated test identities, non-sensitive sample data and least privilege.
- Sanitize evidence before publication. Do not expose personal or real tenant details.
- If a credential is exposed, revoke or rotate it immediately and review affected access.

The [MIT licence](LICENSE) covers author-owned code and original documentation;
third-party material is described in the [notice](NOTICE.md).
For a suspected vulnerability or leaked identifier, use the repository owner's
private GitHub vulnerability reporting feature if available, or contact the
owner privately. Do not post credentials, tenant IDs, state content or raw
logs in public issues. This lab has no production vulnerability-response SLA.

## Private repository release gate

The original publication candidate was reviewed before public release. On 2026-12-21 the
candidate text, seven local commits, 61 evidence screenshots, six diagram
exports and 67 discovered GitHub Actions job logs were reviewed with the
scoped pattern checks, visual inspection and manual review.
Original/raw evidence stays outside Git. Offline OCR complemented visual
review and manual inspection of flagged or unreadable files. Pattern-based
checks do not guarantee the absence of all secrets or private information.

Before public release:

- Confirm the staged file list excludes state, real variable files, backend configuration, private keys and raw evidence.
- Run hosted CI and secret scanning after the final private commit. Recheck
  changed evidence, history, available workflow logs and repository settings.
- The lab owner explicitly retained the elevated operator grants; their
  risk remains documented in T-16 and R-01. No privilege remediation or
  production-ready identity claim is made.
- Confirm final diagrams, validation limits, cost/cleanup decision, licence and
  publication content against the documented scope and evidence. Public visibility requires a separate
  owner decision.
