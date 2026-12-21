# T-07 - Allowed Workload Locations

**Control:** CTRL-07  
**Requirement:** SEC-07  
**Date:** 2026-12-18  
**Status:** Pass - positive and negative deployment tests and inherited enforcement verified. Earlier disposable project test group absent in later T-17 inventory.

## Design and scope

| Setting | Intended configuration |
|---|---|
| Definition | Azure built-in Allowed locations |
| Terraform implementation | `terraform/stacks/01-governance/policy.tf` |
| Assignment | `allowed-locations` / Allowed workload locations |
| Scope | Workload Landing Zones (`workloads`) |
| Effect | Deny, enforcement enabled |
| Permitted locations | `westeurope` |

The operator implemented the Terraform resource and the configuration passed local validation. The Azure portal subsequently showed the assignment at the intended management group, with evaluation not started and zero evaluated resources. This verifies assignment presence, not enforcement. The parent scope supplies guardrails to descendant corporate workload subscriptions without applying them to Platform or Sandbox. The built-in definition does not restrict resource group locations or global resources.

## Test procedure

In the dedicated `sub-workload-corp-prod` subscription only, use a disposable, uniquely named test resource group in West Europe. Verify Microsoft.Network is registered and the identity has appropriate NSG creation permissions. Do not deploy public IPs, compute or business resources for the canary test.

1. Capture assignment scope, effect and approved location from the portal.
2. Create an unattached NSG in West Europe and verify successful deployment.
3. Attempt to create an equivalent unattached NSG in North Europe in the same resource group. Expect `RequestDisallowedByPolicy` identifying the intended assignment. A registration, RBAC or service availability error is not evidence of policy enforcement.
4. Confirm the denied canary was not created. If it unexpectedly succeeds, record a failed or inconclusive test, investigate assignment propagation/scope, and clean it up.
5. Remove only the reviewed disposable test resources and group. Confirm cleanup and record the result.

## Evidence to capture

| File | Expected content |
|---|---|
| [01-policy-assignment.png](01-policy-assignment.png) | Captured and reviewed: assignment name and Workload Landing Zones scope. Parameters are recorded in the Terraform configuration. |
| [02-allowed-deployment.png](02-allowed-deployment.png) | Captured and reviewed: `nsg-allowed`, `westeurope`, provisioning state `Succeeded`. |
| [03-denied-deployment.png](03-denied-deployment.png) | Captured and reviewed: North Europe NSG blocked by the intended policy. |
| `04-cleanup.png` (optional) | Confirmation of disposable test resources removed. |

Redact tenant and subscription IDs, personal identifiers and sensitive values. Do not publish raw diagnostic logs or state files.

## Actual result

The operator attempted both NSG deployments in `sub-workload-corp-prod`. The allowed West Europe request succeeded after the Microsoft.Network provider was automatically registered; the resource query confirmed location `westeurope` and provisioning state `Succeeded`. The North Europe request returned `RequestDisallowedByPolicy`. The screenshot identifies the `allowed-locations` assignment at management group `workloads`, the Microsoft built-in Allowed locations definition, and definition version 1.1.0. This verifies enforcement and inheritance from the parent management group to its descendant subscription. No tenant/subscription GUID, credentials or public IP addresses were visible in the reviewed deny screenshot; the built-in policy definition GUID is public.

## Remaining verification

- Confirm removal of the disposable test resource group using `az group exists --name rg-policy-test-weu --subscription sub-workload-corp-prod` (expected `false`). Cleanup was instructed but has not been independently evidenced.

No claim is made about overall resource compliance or production/regulatory compliance.
