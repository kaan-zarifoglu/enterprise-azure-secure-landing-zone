# T-03 - Group-Based Azure RBAC

**Control:** CTRL-03  
**Requirement:** SEC-03  
**Status:** Pass for the demonstrated group-based Reader delegation, inherited read access and portal write-permission denial. Group membership and role assignment captured. Direct ARM write denial and direct cross-scope access denial were not exercised separately.

## Business scenario and design

A corporate audit or support identity requires read-only visibility into corporate workload Azure resources, without control-plane write access or access to unrelated platform and sandbox subscriptions. Create an Entra security group `sg-azure-corp-readers` and assign Azure RBAC Reader at the Corp management group. The group is intended to inherit read access to corporate workload subscriptions. Do not assign the group an Entra administrator role or an Azure role at the Enterprise or tenant-root scope.

Manage the security group with the AzureAD Terraform provider (Microsoft Graph / tenant data) and the Azure role assignment with AzureRM (Azure Resource Manager / resource scope). Use a dedicated test identity without privileged or inherited alternative access; do not store usernames, passwords or credentials in the public configuration or evidence. Manage membership deliberately and review test access after validation.

## Implementation review - 2026-12-19

The operator added the AzureAD provider to the governance root with explicit tenant context. Terraform initialisation selected AzureAD 3.10.0 (constraint `~> 3.0`) while retaining AzureRM 5.0.0. The dependency lock file records both resolved versions. The initial group configuration, formatting and schema validation passed, but the code review identified incorrect role-assignment scope and principal references. Correct these references and review a plan before deployment; schema validation alone does not establish least privilege or semantic correctness.

The operator corrected the role assignment to use the Entra group object ID as principal and `azurerm_management_group.corp.id` as scope. The corrected configuration passed local validation and the operator's preview showed `2 to add, 0 to change, 0 to destroy`, with `Reader`, `Group` and the Corp management-group ARM ID. The group object ID is appropriately unknown until creation. The operator subsequently reported successful apply; independent evidence and delegated-identity testing remain pending.

## Acceptance criteria

1. Security group exists and the Reader role is assigned to the group at Corp scope.
2. The delegated test identity can read a corporate workload resource or resource-group listing through inherited access.
3. An equivalent write operation against a disposable lab target is denied by Azure RBAC (`AuthorizationFailed`), not Azure Policy.
4. The test identity does not receive unintended access to the Platform subscriptions through this assignment; verify effective permissions and distinguish insufficient scope from unrelated login or availability errors.
5. Evidence is sanitised, and test membership/access is removed or reviewed after the test.

Reader is a control-plane read role, not a grant of storage blob content permissions. This design verifies a read-only delegation, not every future organisation role or effective access across the tenant.

## Evidence plan

| File | Expected content |
|---|---|
| [01-security-group.png](01-security-group.png) | Captured and reviewed: direct test-user membership in `sg-azure-corp-readers`. |
| [02-corp-reader-assignment.png](02-corp-reader-assignment.png) | Captured and reviewed: the Corp management-group IAM page lists `sg-azure-corp-readers` (Group) with Reader role. The reviewed Terraform plan establishes the assignment scope as Corp. |
| [03-read-allowed.png](03-read-allowed.png) | Captured and reviewed: dedicated test identity can open corporate subscription overview; effective role displayed as Reader. |
| [04-write-denied.png](04-write-denied.png) | Captured and reviewed: portal prevents resource-group creation because the identity lacks permissions in the corporate subscription; account/domain and subscription identifiers redacted. |
| [05-platform-scope-denied.png](05-platform-scope-denied.png) | Captured and reviewed: subscription list shows only Corp (1 of 1); a direct access denial to a known Platform subscription would be stronger scope-isolation evidence. |

## Observed effective access - 2026-12-19

The operator signed in as the dedicated test identity. The portal displayed the Corp subscription with role Reader. A resource-group creation attempt in West Europe was blocked by the portal's permission check. This demonstrates that the UI detected insufficient write permissions; an actual ARM `AuthorizationFailed` response was not captured. The subscriptions list contained only the corporate workload subscription. No direct Platform subscription request was captured, so this is visibility evidence rather than a direct negative access test.

Administrator-session screenshots subsequently confirmed direct group membership and the Reader group role shown in Corp IAM. Together with the reviewed plan and test-user subscription overview, these establish the demonstrated access chain. The updated write-denial capture redacts the remaining account/domain information. The IAM screenshot also displays the previously recorded tenant elevated-access warning, which should be reviewed separately (R-01). Review test membership when it is no longer needed. No claim is made that every direct ARM operation or every unrelated scope was independently tested.
