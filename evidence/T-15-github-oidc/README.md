# T-15 - Secretless GitHub Azure Authentication and Scope Validation

**Controls:** CTRL-03, CTRL-08  
**Status:** Optional Terraform and workflow prepared; not deployed or executed.

This test demonstrates a separate GitHub federated workflow identity with no client secret and only Reader at the Corp workload resource group. It does not deploy infrastructure, use the existing Terraform backend or grant access to data-plane Blob Storage. See [ADR-0005](../../docs/decisions/0005-federated-ci-and-state-boundaries.md).

## Prerequisites and procedure

1. Review the repository content for sensitive source, screenshot pixels and ignored state/plan files before any external push. Create or choose the actual GitHub repository; a private staging repository is appropriate before public publication if desired and approved by the owner.
2. Configure GitHub environment `oidc-readonly`, restrict deployment branches to `main`, and configure an approval/reviewer control if supported by the repository plan. The workflow is manually triggered and additionally restricts execution to main. Do not run untrusted PR code with OIDC credentials. Do not claim environment approval if unavailable.
3. Set `github_oidc_repository` to the exact GitHub `owner/repository` in the ignored Corp `terraform.tfvars`. With the temporary VM disabled, review a plan for three additions only: the identity, federated credential and RG Reader role. Apply after review. The subject is `repo:<owner>/<repository>:environment:oidc-readonly`, issuer GitHub's token service, audience `api://AzureADTokenExchange`.
4. Configure environment secrets `AZURE_CLIENT_ID` (from `terraform output -raw github_oidc_reader_client_id`), `AZURE_TENANT_ID`, and `AZURE_SUBSCRIPTION_ID` for Corp. These three values are identifiers, not a long-lived Azure client secret. Do not paste them into tracked workflow files, chat screenshots or Git history. Do not configure `AZURE_CREDENTIALS` or a client secret.
5. Dispatch `Azure OIDC read-only validation` on main. Verify Azure federated login, allowed read of the Corp workload resource group, and authorization-specific denial of the known adjacent Security export resource group in the same subscription. An arbitrary CLI failure is inconclusive, not a pass. Inspect the identity's Azure IAM assignment and ensure there are no other grants or state-container roles.
6. Capture sanitised workflow output and scoped assignment evidence; remove the optional federation identity after the demonstration if it is not operationally required (reset input to null, review the three intended deletes, and confirm cleanup). No remote state is moved by these changes.

## Expected outcome

The approved ARM resource-group query succeeds without a client secret; excluded resource-group access fails due to authorization. No workflow token or role can modify resources through the assigned Reader role. No deployment, state access, private runner or branch approval is claimed verified before a separate test.

## Repository prerequisites review - 2026-12-21

The actual repository is private and its default branch is `main`. GitHub private-repository environment configuration/deployment branch restrictions require an eligible GitHub plan; verify availability before configuring an environment-bound trust. Do not incur subscription costs or make the repository public to enable it. If environments are unavailable, review an exact main-branch-bound subject with repository-level identifiers as a separate narrow lab design; it does not prove environment protection. GitHub's updated default subject format for newly created repositories includes immutable owner and repository IDs. Verify the actual `sub` claim (without logging the JWT or access token) in the selected workflow context before creating the Azure federated credential. The original name-only subject in the prepared code is not yet a verified match for this repository. No federation has been enabled.

References: [GitHub environments and plan availability](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments), [GitHub OIDC reference](https://docs.github.com/en/actions/reference/security/oidc).

## Subject-only workflow preflight

Added a manual dispatch mode `subject-only` (default) to the existing GitHub OIDC workflow. It requests a token for the Azure exchange audience from the GitHub-hosted runner, locally interprets only the known claims, verifies issuer, audience, exact repository, main ref, manual event and `oidc-readonly` environment, and logs only the matching subject and a PASS message. Neither the JWT nor the runner request token is printed. The Azure login and ARM operations run only if `azure-read` is intentionally selected. Local mocked preflight tests passed for legacy and immutable subject formats and failed closed on a wrong branch or unknown format. This is diagnostic claim inspection, not proof of token signature validation, environment restrictions or Azure authentication. The local GitHub CLI session could not authenticate to inspect environment settings; verify the environment and its actual deployment branch policy separately. Hosted subject-only execution and exact federation trust configuration are pending.
