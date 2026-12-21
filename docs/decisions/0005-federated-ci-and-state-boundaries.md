# ADR-0005: Separate credential-free static CI, scoped federation and state access

**Status:** Accepted for tested lab proof; immutable subject preflight, OIDC login and scoped positive/negative ARM reads verified; deployment/state access not implemented
**Date:** 2026-12-21  
**Requirements:** SEC-03, SEC-08, BR-05

## Decision

Keep PR/static CI credential-free with read-only repository permissions and Terraform backend disabled. The optional GitHub OIDC proof uses a distinct user-assigned managed identity, an exact immutable repository/environment federated subject verified by the GitHub preflight and Reader limited to the Corp workload resource group. Only the manually dispatched main-branch environment job requests an OIDC token. The Azure identity is not the workload managed identity and receives no blob data roles or Terraform state permissions. Do not configure federation until the actual repository, approved environment, main-branch restriction and available protection/approval controls have been reviewed. Do not claim a protected deployment approval unless the GitHub plan supports it and it has been configured and tested.

The current state Storage account is IP-restricted to the operator's approved public IP. Entra federation solves authentication, not network reachability. Do not add all GitHub-hosted runner IP ranges, open the backend, enable shared keys or grant the OIDC reader state access to make this test pass. The proof uses ARM resource reads only, independent of the remote backend. Azure state files remain in the existing protected shared container with separate keys; these are lifecycle but not RBAC isolation boundaries.

## Production extension

For a true deployment path, design separate credentials per deployment root/team/environment and matching state containers or storage account boundaries. Grant each deployment identity Storage Blob Data Contributor only at its state container and expressly scoped control-plane actions for its own resources and approved cross-stack operations. A simple Reader/Contributor role at the Corp RG cannot manage all of the current workload root: it owns cross-subscription Hub peering, central DNS link and a container-scoped role assignment. Split platform-owned operations or delegate those permissions explicitly; never resolve missing permissions by granting Owner at subscription or tenant scope.

Use a private, controlled runner with approved state endpoint/Private DNS connectivity, or a separately reviewed static-egress design. Restrict its trusted code, credentials and environment, use approval-gated plan/apply and monitor execution. Avoid persistent self-hosted runners exposed to untrusted public pull requests. A state migration would require a maintenance window, reviewed target containers and RBAC, verified backup/recovery, checked state migration, no-change plans and rollback procedures. No existing state key is moved by the read-only lab proof.

See the [reviewed per-root deployment identity and state isolation design](../architecture/deployment-identity-and-state-design.md) for the actual resource ownership, cross-scope requirements and migration/approval prerequisites.

## Verification

See [T-15](../../evidence/T-15-github-oidc/README.md). OIDC auth to a scoped ARM read operation is an authentication/least-privilege demonstration, not production deployment CI/CD, state isolation or private-runner verification.

## References

- [Azure Login with OIDC](https://learn.microsoft.com/en-us/azure/developer/github/connect-from-azure-openid-connect)
- [Federated credentials for user-assigned managed identities](https://learn.microsoft.com/en-us/entra/workload-id/workload-identity-federation-create-trust-user-assigned-managed-identity)
