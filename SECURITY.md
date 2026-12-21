# Security and Responsible Use

This repository is a learning portfolio for an authorised, isolated Azure lab, not validated production infrastructure.

- Never commit credentials, tokens, private variables, state or plan artifacts.
- Review subscription scope, role assignments, policy changes and plans before deployment.
- Use dedicated test identities, non-sensitive sample data and least privilege.
- Sanitize evidence before publication. Do not expose personal or real tenant details.
- If a credential is exposed, revoke or rotate it immediately and review affected access.

Before external publication, choose an appropriate licence and establish a suitable vulnerability reporting channel.

## Private repository release gate

The initial repository is intended for private review. On 2026-12-21, the candidate text files were checked for known lab identifiers and credential patterns, and the 57 evidence screenshots were visually reviewed. Additional identifying details were masked; original screenshots remain local in the ignored `evidence/raw/` directory. Automated image OCR was not successful, so the visual review is not an exhaustive secret-detection guarantee.

Before public release:

- Confirm the staged file list excludes state, real variable files, backend configuration, private keys and raw evidence.
- Review hosted CI and secret-scanner results, recheck all new evidence and the complete Git history.
- Review the temporary tenant-level elevated access warning visible in some historical IAM screenshots; determine whether elevated access is still required and remove it when safe. The screenshots do not prove that elevated access has been removed.
- Reconcile diagrams, remaining validation tasks, lab cost/cleanup and licensing with the roadmap.
