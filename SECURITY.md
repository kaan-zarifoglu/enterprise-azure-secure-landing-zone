# Security and Responsible Use

This repository is a learning portfolio for an authorised, isolated Azure lab,
not validated production infrastructure.

## Responsible operation

- Review target tenant, subscription scope, role assignments, policy changes and Terraform plans before deployment.
- Use dedicated test identities, non-sensitive sample data and least privilege.
- Keep credentials, tokens, private variables, Terraform state/plan artifacts and raw evidence outside Git.
- Sanitise screenshots and logs before sharing. A successful current-source secret scan is not an exhaustive review of image pixels, Git history or prior workflow logs.
- Review scoped laboratory risks and limitations in the [risk register](docs/architecture/threat-and-risk-register.md); standing operator elevation is a documented limitation, not a production recommendation.

## Repository security

Terraform CI performs backend-disabled validation, lint, IaC security scanning
and current-source secret detection. It does not authenticate to Azure or deploy
infrastructure. The separate manually dispatched OIDC workflow is limited to the
tested read-only ARM scope. Default-branch pull requests and required status
checks are documented under [T-14](evidence/T-14-devsecops-ci/README.md).

## Reporting

For a suspected vulnerability or leaked identifier, use private GitHub
vulnerability reporting if available, or contact the repository owner privately.
Do not post credentials, tenant IDs, state content or raw logs in public issues.
If a credential is exposed, revoke or rotate it promptly and assess affected
access. This lab has no production vulnerability-response SLA.

The [MIT licence](LICENSE) covers author-owned code and original documentation;
third-party material is described in the [notice](NOTICE.md).
