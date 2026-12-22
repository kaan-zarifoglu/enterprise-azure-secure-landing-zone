# T-02 - Workload Storage Security Baseline

**Control:** CTRL-02  
**Requirement:** SEC-02  
**Date:** 2026-12-18  
**Status:** Pass - initiative and assignment independently verified, compliant storage provisioning succeeded and both negative enforcement tests passed. Earlier disposable test group absent in later T-17 inventory; T-02-specific repeat plan not separately captured.

## Architecture and design

Create a reusable custom policy set definition at the Enterprise management group and assign it to Workload Landing Zones. Microsoft publishes and maintains the referenced built-in policy definitions; this project creates a custom initiative and assignment, not duplicate definitions. Defining the initiative at Enterprise permits reuse by descendants without enforcing it until assigned.

| Policy reference | Built-in policy | Effect |
|---|---|---|
| `require-secure-transfer` | Secure transfer to storage accounts should be enabled | Deny |
| `deny-public-access` | Storage account public access should be disallowed | Deny |

The operator inspected the built-in definitions and found both default to Audit. Terraform explicitly sets each referenced policy effect to Deny. Anonymous blob access is distinct from public network access; private endpoint and network access controls will be addressed separately.

## Implementation and plan review

- Terraform root: `terraform/stacks/01-governance`.
- Source: `initiative.tf`, using `azurerm_management_group_policy_set_definition` and `azurerm_management_group_policy_assignment`.
- Local Terraform validation and format checks passed during code review. The assignment scope was corrected from Enterprise to Workload Landing Zones.
- The operator supplied the subsequent unsaved plan; the two planned additions, scopes and effects match the design. Sanitised plan summary:

```text
Plan: 2 to add, 0 to change, 0 to destroy.
```

| Planned resource | Scope |
|---|---|
| Custom initiative `storage-security-baseline` | Enterprise |
| Assignment `storage-baseline` | Workload Landing Zones |

Review a fresh saved plan before applying. Its raw output includes real tenant/subscription identifiers from refresh; do not publish those identifiers or the binary plan.

## Enforcement test design

Use a unique disposable resource group in the corporate workload subscription. Test all three storage accounts in West Europe so the existing region guardrail is satisfied. Disable public network access on every canary and do not upload any data or create public containers. Use unique storage account names, Standard LRS and StorageV2. Change only one policy-controlled setting for each negative test.

| Test | Secure transfer | Allow anonymous blob access | Expected result |
|---|---|---|---|
| Compliant | Enabled | Disabled | Succeeded |
| Negative 1 | Disabled | Disabled | `RequestDisallowedByPolicy`, require-secure-transfer |
| Negative 2 | Enabled | Enabled | `RequestDisallowedByPolicy`, deny-public-access |

An RBAC, regional availability, storage name collision or resource-provider registration error is not proof of enforcement. If a disallowed account is unexpectedly created, do not use it; record the unexpected result and remove it during cleanup.

## Observed results - 2026-12-18

| Check | Result | Evidence |
|---|---|---|
| Initiative definition | Custom initiative at Enterprise, version 1.0.0, both references set to Deny | [Definition](01-initiative-definition.png) |
| Initiative assignment | Workload Storage Security Baseline at Workload Landing Zones alongside the existing region guardrail | [Assignment](02-initiative-assignment.png) |
| Compliant storage request | Resource query confirms West Europe, HTTPS-only enabled, anonymous access disabled, public network access disabled, provisioning state `Succeeded` | [Compliant storage](03-compliant-storage.png) |
| Negative 1: HTTP permitted | `RequestDisallowedByPolicy` identifies Secure transfer to storage accounts should be enabled (version 2.0.0) within the intended initiative assignment | [HTTPS deny](04-https-denied.png) |
| Negative 2: anonymous access enabled | `RequestDisallowedByPolicy` identifies Storage account public access should be disallowed (version 3.1.1) within the intended initiative assignment | [Anonymous access deny](05-anonymous-access-denied.png) |

The operator's first compliant deployment attempt returned `SubscriptionNotFound`, despite successful resource-group creation in the same subscription. Per-subscription Microsoft.Storage provider registration was investigated and the subsequent storage creation returned a successful response. Registration status was not separately captured, so the exact initial cause is not asserted. This initial error was not counted as a policy denial. The TLS minimum was explicitly set to TLS 1.2 for the compliant request.

Both negative captures identify the Workload Landing Zones assignment and Enterprise scope of the initiative definition, demonstrating inherited policy enforcement. The reviewed screenshots contain no subscription or tenant GUIDs, account keys, tokens, or public IP addresses. Built-in policy GUIDs are public; the denied target names are synthetic test resource names.

## Follow-up and limitations

The later [T-17 inventory](../T-17-cost-governance/README.md) found the earlier disposable test group absent. A T-02-specific repeat Terraform plan was not separately captured; later T-10/T-11 no-change plans do not establish that earlier outcome.
