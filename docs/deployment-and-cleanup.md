# Deployment and Cleanup Guide

**Status:** Lab runbook, reviewed against the implemented six-root baseline on
2026-12-21. Bootstrap, governance, management, security, connectivity and
Corp workload are implemented; verification scope is recorded in the
[evidence register](../evidence/README.md). Do not apply unreviewed plans.

## Prerequisites

- Azure CLI, Git, Terraform 1.14.x.
- Approved lab tenant and subscription IDs, appropriate scoped permissions.
- Confirm licensing, supported regional services and expected pricing.
- Configure budget alerts; alerts are not spending caps.
- Review existing resources and inherited access before subscription moves.

## Deployment sequence

| Order | Root | Purpose |
|---|---|---|
| 0 | bootstrap | State storage and restricted data-plane access |
| 1 | 01-governance | Hierarchy, subscription placement, basic RBAC and policies |
| 2 | 02-management | Operational monitoring destination |
| 3 | 03-security | Security log destination and posture settings |
| 4 | 04-connectivity | Hub networking and shared DNS |
| 5 | 05-workload-corp-prod | Corporate workload and private connectivity |

Workspace-dependent remediation and diagnostic settings may require a later governance pass. Avoid inter-stack dependency cycles.

## Validation and planning

From an implemented root, use local validation before deployment:

```powershell
terraform fmt -check
terraform init -backend=false
terraform validate
```

After the backend exists and provider scopes are confirmed, copy the example configuration files to ignored local files, replace placeholders, authenticate to the intended tenant and initialise the real backend:

```powershell
terraform init -reconfigure "-backend-config=backend.hcl"
terraform plan "-out=deployment.tfplan"
# Review scopes, resource changes, policy impact and cost before apply.
```

Quote combined option arguments containing a filename in Windows PowerShell 5.1. For interactive lab deployment, `terraform plan` followed by `terraform apply` is also supported; inspect the new plan at the approval prompt before confirming.

The bootstrap root initially has no remote backend declaration. Protect its initial local state and deliberately plan state migration if appropriate.

### State backend access troubleshooting

If an operational root reports `403 AuthorizationFailure` before its resource plan is produced, first distinguish backend network/data-plane access from Azure resource-management permissions using `terraform state list`. Check the approved client public IPv4 against the account's network rules. If the workstation IP has changed, update the ignored bootstrap `terraform.tfvars`, review a bootstrap plan containing only the expected IP rule update, and apply that reviewed change before retrying the operational root. Do not enable unrestricted public access or shared-key authentication as a workaround. See the [operational incident record](../evidence/T-08-terraform-governance-adoption/bootstrap-deployment-and-backend.md).

## Cleanup

The 2026-12-21 [cost and residue inventory](../evidence/T-17-cost-governance/README.md)
found no expected validation compute/disk residues and reviewed the four
dedicated project subscription costs. The baseline stays in place for now;
private Sandbox is excluded and no teardown approval is inferred.

- Enable optional paid services only for an agreed test window and collect evidence before teardown.
- Review destroy plans in reverse dependency order; remove locks and dependencies deliberately. The adopted governance hierarchy and membership are protected by `prevent_destroy`; do not treat them as ordinary throwaway workload resources.
- Verify resources against the intended lab subscription scopes. Never delete shared/pre-existing resources.
- Check for residual disks, public IPs, storage, workspaces and paid security plans.
- Remove project-specific role assignments, policies and hierarchy only after dependents are handled.
- Retain the state backend until all dependent stacks have been cleaned up and state is securely retired or archived. If the optional state Blob diagnostic setting was enabled, disable it through a reviewed bootstrap plan before deleting the Security workspace; do not destroy the backend.
- Verify remaining charges and inventories. Do not cancel a subscription as a substitute for a controlled teardown.
