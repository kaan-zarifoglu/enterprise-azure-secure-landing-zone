# T-16 - Privileged Administrative Access Review

**Controls:** CTRL-03, CTRL-09
**Status:** Access inventory and risk review completed. Owner explicitly retains all existing main-user assignments for the lab; revocation and post-revocation validation not performed.
**Date:** 2026-12-21

## Baseline and observed evidence

The T-08 and T-15 IAM screenshots showed an elevated-access warning. The operator executed `scripts/Get-OperatorAccessReview.ps1`. The first run exposed a Windows PowerShell 5.1 JSON-array enumeration issue; the revised parser explicitly normalises JSON arrays and validates five distinct subscription GUIDs. Mocked tests passed in PowerShell 5.1 and 7, and the subsequent live inventory completed without inconclusive queries. The following is a sanitised summary of the operator-provided output, not raw CLI logs.

| Scope | Observed assignment for the current operator | Assessment |
|---|---|---|
| ARM tenant root `/` | Exactly one root assignment; direct User Access Administrator belongs to current operator | Broad privilege elevation; remove after recovery-path review |
| Enterprise management group | Direct Owner | Retained for current lab administration; inherited by descendants |
| Platform, workloads and leaf management groups | Additional direct Owner assignments | Overlapping grants; review after root removal rather than grant new access or delete blindly |
| Four in-scope project subscriptions | Direct Owner on each, plus inherited Owner and root UAA | Overlapping grants; inventory confirms alternative lab management access |
| Management resource | Direct Storage Blob Data Contributor (identifier omitted) | Retain until state container scope and data-plane requirements are reviewed |
| Private Sandbox | Out of scope; resource-level roles deliberately omitted | Do not inventory or modify private resources as part of this project |

`Direct` describes a role assignment to the operator principal, including assignments inherited from a parent scope when listed at a descendant. This inventory does not establish effective authorization for every action, Azure deny assignments, conditions, PIM eligibility, Entra directory roles or the privileges of unrelated principals.

## Proposed enterprise remediation and recovery prerequisites (not executed)

1. Confirm the current interactive operator is in the intended lab tenant and has confirmed privileged Entra recovery access (e.g. active Global Administrator and an independently accessible emergency administrator). Microsoft enterprise guidance recommends two cloud-only emergency access accounts, securely protected and monitored; the lab has not established those accounts by this test. Never remove the last recovery path or change Entra Global Administrator/Conditional Access by inference.
2. Retain the observed lab Enterprise and subscription Owner assignments during this change, and preserve the state data role. Scope this operation to the current operator's own temporary ARM root User Access Administrator elevation. Use the same user in Entra ID > Properties > Access management for Azure resources, change Yes to No, and save. Do not remove any other role assignment or touch existing Sandbox data roles.
3. Refresh the interactive authentication context and re-run the inventory. After removal, the root list query may legitimately return an authorization error; an inconclusive list is not proof of revocation. Independently confirm the operator's elevation toggle is No and the root assignment does not appear inherited in readable lab scopes. Confirm the direct Enterprise and four in-scope subscription Owner assignments remain. Verify normal Terraform state read and plan access without applying changes; review any unexpected failure before changing RBAC again.
4. Capture only sanitised before/after evidence and verify routine work remains possible. Document duplication and a target group/JIT model before reviewing individual overlapping assignments. No current role is deleted by the inventory script.

PIM is an enterprise extension requiring appropriate Microsoft Entra ID P2 or ID Governance licensing; standard Conditional Access requires Entra ID P1 (risk-based policies require P2). Verify actual tenant licensing, emergency access and rollout plan before any changes. No paid features or policies are enabled by this test.

## Original remediation acceptance criterion (not met by owner decision)

Only the current operator's temporary root elevation is removed, with existing project administration and state access retained. Record actual post-change outcomes and limitations before claiming the control verified.

## References

- [Elevate and remove Azure access](https://learn.microsoft.com/en-us/azure/role-based-access-control/elevate-access-global-admin)
- [Azure scope inheritance](https://learn.microsoft.com/en-us/azure/role-based-access-control/role-assignments-steps)
- [Secure administrator access](https://learn.microsoft.com/en-us/entra/identity/role-based-access-control/best-practices)
- [PIM prerequisites](https://learn.microsoft.com/en-us/entra/id-governance/privileged-identity-management/pim-getting-started)
- [Emergency access accounts](https://learn.microsoft.com/en-us/entra/identity/role-based-access-control/security-emergency-access)

## Lab owner decision - 2026-12-21

The project owner confirmed all identified assignments belong to the main interactive operator and explicitly chose to retain them. No root elevation, Owner assignment, data-plane role, directory role or tenant setting has been removed or changed. The operator inventory and risk identification subtest is complete; the original root-revocation acceptance criterion is not met and is not claimed as passed. Retained root UAA and overlapping Owner grants are an accepted lab limitation, not a least-privilege production configuration. The separately tested workload, SOC and OIDC identities remain scoped according to their respective evidence. The owner should reassess the privileged main-user assignments before production use or any transition to shared administration; directory recovery, licensed PIM/JIT and role separation remain unimplemented enterprise recommendations. This records the lab owner's decision, not formal organisational risk acceptance or a new Azure Policy exemption.
