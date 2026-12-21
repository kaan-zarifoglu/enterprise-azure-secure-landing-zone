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
