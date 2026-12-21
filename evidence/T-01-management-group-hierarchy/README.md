# T-01 — Management Group Hierarchy and Subscription Placement

**Control:** CTRL-01  
**Requirement:** SEC-01  
**Status:** Pass — portal hierarchy and subscription placement verified from the two supplied screenshots.  
**Verification date:** 2026-12-17 (screenshot capture timestamps not independently established)

## Objective

Verify that the project-specific management group hierarchy separates platform services from workload landing zones and that the intended lab subscriptions are placed beneath their correct management groups.

## Evidence to collect

| File | Portal view | Expected evidence |
|---|---|---|
| [01-management-group-hierarchy.png](01-management-group-hierarchy.png) | Azure portal → Management groups → expanded project hierarchy | Enterprise, Platform Landing Zones, Workload Landing Zones, Sandbox and child groups. |
| [02-subscription-placement.png](02-subscription-placement.png) | Management groups → expanded populated hierarchy | All five subscription display names and their parent management groups. |

Capture the hierarchy first. If subscription placement cannot be captured in one readable screenshot, use numbered additional screenshots named `02a-connectivity-subscription.png`, `02b-management-subscription.png`, `02c-security-subscription.png`, and `02d-workload-subscription.png` as appropriate. Do not duplicate screenshots unnecessarily.

Redact tenant/subscription IDs, personal email addresses, account details and unrelated resources. Preserve the fictional display names, parent/child relationships and relevant subscription display names. Store only sanitised screenshots here; temporary raw captures belong outside public evidence.

## Expected placement

| Management group | Intended subscription | Observed placement |
|---|---|---|
| Connectivity | sub-platform-connectivity | Verified |
| Management | sub-platform-management | Verified |
| Security | sub-platform-security | Verified |
| Corp | sub-workload-corp-prod | Verified |
| Sandbox | sandbox-dev | Verified — additional sandbox subscription |

## Actual result

Both sanitised screenshots show the expected hierarchy and the placement of the four original planned subscriptions plus sandbox-dev. T-01 is passed for resource organisation and subscription placement. The screenshots do not prove RBAC, network isolation, policy enforcement or Terraform ownership; these require separate checks.

## Terraform adoption

The groups were created manually before the governance stack was implemented. Adopt existing project groups into Terraform state rather than attempting to create them again; review the plan for unexpected changes before applying anything. Record the adoption separately from this portal verification.

## Findings and limitations

Terraform adoption was subsequently verified in [T-08](../T-08-terraform-governance-adoption/README.md). Identity and Online management groups are not present in the observed implementation and are future extensions only.
