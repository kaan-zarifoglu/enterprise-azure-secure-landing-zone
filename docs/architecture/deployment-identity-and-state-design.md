# Enterprise Deployment Identity and State Isolation Design

**Status:** Reviewed design against current Terraform resources on 2026-12-21; not implemented or verified as a hosted deployment path.
**Related controls:** CTRL-03, CTRL-08; [ADR-0005](../decisions/0005-federated-ci-and-state-boundaries.md), [T-15](../../evidence/T-15-github-oidc/README.md).

**Diagram:** [Enterprise target – deployment and state isolation](diagrams/06-enterprise-target.png) (design only); compare the [current lab boundaries](diagrams/05-devsecops-oidc-state.png).

## Current lab versus future boundary

The existing six roots are operated locally by the lab owner. Five operational state keys share one Blob container. The verified GitHub OIDC Reader has no backend role and is not a deployment identity. GitHub static CI must remain credential-free. The owner explicitly retained main-user administrative privileges at T-16; this is a lab limitation, not the enterprise model.

## Deployment responsibility review

The following scopes and operations are derived from the tracked resources; they are role-design candidates, not an executable role grant or an assertion that any single built-in role is sufficient. Pre-provision resource groups through a separate platform onboarding process where feasible: a resource-group-scoped Contributor cannot create that group in the first place. Review provider read/registration operations and cross-scope actions using actual plans and approved canaries before assigning production permissions.

| Root / identity | Resource operations and owning scope | Cross-boundary or privileged operation to separate |
|---|---|---|
| Bootstrap / state administrator (local, one-time) | Management state resource group, Storage account, container and recovery/network configuration | Scoped state-container RBAC assignment is separately approved; do not make a routine runner a state administrator. Optional diagnostics target existing Security workspace. |
| 01-governance / governance deployer | Enterprise management-group subtree, hierarchy and subscription associations; policy definitions, initiatives and assignments | Initial hierarchy placement or subscription moves need separately approved source/destination rights. Separate Entra group provisioning (`azuread_group`) and approved Corp/SOC RBAC assignments; do not transfer tenant-wide directory or Root Owner permissions to CI. |
| 02-management / monitoring deployer | Management workspace and its resource group | Activity Log diagnostic settings target multiple subscriptions; delegate only approved diagnostic-setting read/write operations at the source subscription and required destination workspace access. |
| 03-security / security deployer | Security workspace and solution in platform Security | Corp Defender Continuous Export automation is in a separate Corp RG; security team owns this source scope and required cross-subscription export permissions. No blanket Corp Owner role. |
| 04-connectivity / network deployer | Connectivity RG, hub VNet, subnets, private DNS zone and link | Own hub-side peering and central DNS operations; delegate explicit approved cross-scope reads/join operations instead of a broad platform grant. |
| 05-workload-corp-prod / workload deployer | Corp workload RG, spoke, NSGs, storage, private endpoint, identity resources and optional compute | Existing root also manages hub-side peering and private DNS link through the connectivity provider alias. Split those platform-owned changes or use separately approved precise permissions. The Blob Data Reader and optional GitHub Reader assignments are privileged access-management operations; separate them or constrain RBAC administration to the approved roles/principals/scopes. Security workspace diagnostic destination requires approved access. |

Use a scoped resource-management role appropriate to each root; where a scoped Contributor is appropriate it still does not grant role assignment write/delete. For controlled RBAC administration, prefer separate role owners or narrowly conditioned Role Based Access Control Administrator assignments that allow only reviewed roles and principals. Do not solve authorisation errors with Owner at subscription, management-group or tenant-root scope. Directory roles and Graph application permissions must be governed separately from Azure RBAC. No role definitions, identities or conditions are added by this design review.

## Target state boundary

| Identity | Proposed state container | Other state permissions |
|---|---|---|
| Governance deployer | `tfstate-governance` | None |
| Management deployer | `tfstate-management` | None |
| Security deployer | `tfstate-security` | None |
| Connectivity deployer | `tfstate-connectivity` | None |
| Workload deployer | `tfstate-workload-corp-prod` | None |
| GitHub OIDC Reader (verified lab) | None | None planned |

Use distinct identities and `Storage Blob Data Contributor` at each corresponding container only, with Entra/OIDC-enabled backend auth; Storage account Reader is necessary only for applicable endpoint lookup configuration. Account-level administration still needs its separately protected identity. For stronger security domains consider separate storage accounts rather than merely containers. Pass approved non-secret inputs between stacks instead of granting rights to read another root's state. Separate keys alone do not provide this authorization isolation.

## Hosted execution gate and network prerequisites

1. Keep PR/static checks read-only, without Azure credentials or remote-state access. Keep the existing read-only proof independent.
2. Before a deployment identity exists, approve its exact immutable GitHub subject, issuer and audience and verify trusted repository/ref/environment restrictions; confirm plan availability for enforced branch rules and required human approval. A manually selected workflow is not an approval gate. Use reviewed code and independent plan/apply authorization; no unreviewed deployment from a fork or PR.
3. Provision a controlled, private, ephemeral runner or explicitly approved static egress solution with network reachability to the state backend; prefer private endpoint and DNS for the production backend. Do not widen the current lab IP allowlist to all GitHub-hosted clients, enable shared keys or expose a persistent self-hosted runner to untrusted public PRs.
4. Review the saved plan, protect state/plan artifacts, use per-root concurrency and verify audited deployment/rollback. Exact resource-provider actions, approval enforcement and negative access tests are preconditions to claiming the path verified.

## Safe migration outline (not scheduled)

- Agree a maintenance window, freeze applies, inventory existing state keys and verify secure backups/recovery while keeping old versions intact.
- Prepare target containers and exact scoped identities with access to the intended destination only. Use a separately approved, temporary migration operator with source and destination access; validate both network paths and revoke temporary cross-container access afterward.
- Migrate one root at a time through the reviewed Terraform backend migration procedure, never by casually deleting or copying active state. Verify resource addresses/count and state lineage privately with no public state output. Run a no-change plan including backend authentication and locking. Stop on any drift, missing state or unexpected resource action; retain old state until validated and use a separately reviewed rollback if necessary.
- Negatively test each deployment identity against an adjacent state container; no permission or data disclosure should occur. Verify each identity can lock/read its own state and approved control-plane operations only. Verify approval and runner reachability separately. No migration or runner deployment is approved by this document.

## Residual risk and decision

The design is adequate as a portfolio enterprise extension, not a production deployment claim. No new cost, hosted apply credentials, role assignment, migration or network changes are needed for the verified lab scope. Treat shared state-container access and broad main-user roles as explicit limitations. Do not reuse the T-15 Reader identity for an apply. Reassess the existing read-only federation before publishing the repository and retire it under a separately reviewed cleanup plan if not operationally required.

## References

- [Terraform AzureRM backend and recommended roles](https://developer.hashicorp.com/terraform/language/backend/azurerm)
- [Azure RBAC best practices](https://learn.microsoft.com/en-us/azure/role-based-access-control/best-practices)
- [Constrained delegation of role assignments](https://learn.microsoft.com/en-us/azure/role-based-access-control/delegate-role-assignments-overview)
- [GitHub environment protection and plan availability](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments)
