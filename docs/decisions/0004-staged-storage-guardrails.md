# ADR-0004: Staged extension of workload storage guardrails

**Status:** Accepted and verified through Audit compliance, both live Deny canary tests and no-change follow-up plan (T-10).
**Date:** 2026-12-20  
**Requirements:** SEC-02, SEC-03, SEC-04

## Context

The existing workload Storage Security Baseline enforces HTTPS transport and prevents anonymous Blob access. The demonstrated Corp workload also disables public network access and shared-key authentication and uses an approved Blob private endpoint. These settings need governance-level coverage for future onboarded workloads, not just resource-specific Terraform configuration.

## Decision

Extend the existing custom initiative definition at Enterprise without creating a duplicate assignment; retain assignment at Workload Landing Zones and both existing Deny controls. Start new public-network and shared-key rules in Audit. Independently promote each to Deny only after reviewing policy compliance, service compatibility and approved exceptions. Audit approved Private Link connection existence using AuditIfNotExists because the endpoint connection is created as a separate resource. Do not assign these controls tenant-wide or to the platform state backend, whose reviewed lab design uses IP-restricted public access.

| Policy reference | Initial effect | Target effect |
|---|---|---|
| `require-secure-transfer` | Deny (unchanged) | Deny |
| `deny-public-access` (anonymous Blob access) | Deny (unchanged) | Deny |
| `restrict-public-network` | Audit | Deny |
| `restrict-shared-key` | Audit | Deny |
| `audit-private-link` | AuditIfNotExists | AuditIfNotExists |

Public network access and anonymous Blob permissions are separate controls. Microsoft's public-network policy also treats `SecuredByPerimeter` as compliant; the lab's intended design specifically uses `Disabled` and an approved private endpoint. The built-in private-link check confirms an approved connection, not correct DNS, target subresource or effective traffic enforcement. The T-04 runtime test establishes the specific Blob path independently.

## Alternatives and trade-offs

- Immediate Deny: fewer rollout stages but creates avoidable compatibility and deployment risk without reviewing existing accounts.
- Assignment at Enterprise: wider scope, conflicts with the deliberately IP-restricted platform state backend design. Rejected for this workload-specific control.
- DeployIfNotExists for private endpoints: requires ownership, DNS/subnet parameters and remediation identity design. Deferred rather than deploying unreviewed connections.

## Verification

Follow the [T-10 extended storage baseline test record](../../evidence/T-10-extended-storage-baseline/README.md). No new enforcement is claimed before deployment and tests. Review the live policy catalog before applying and document any approved exception with a narrow scope, owner, justification, expiry and compensating control.

## References

- [Azure Storage built-in policy reference](https://learn.microsoft.com/en-us/azure/storage/common/policy-reference)
- [Public network access policy definition](https://github.com/Azure/azure-policy/blob/master/built-in-policies/policyDefinitions/Storage/StoragePublicNetworkAccess_AuditDeny.json)
- [Shared-key authorization prevention](https://learn.microsoft.com/en-us/azure/storage/common/shared-key-authorization-prevent)
- [Private endpoint policy definition](https://github.com/Azure/azure-policy/blob/master/built-in-policies/policyDefinitions/Storage/StorageAccountPrivateEndpointEnabled_Audit.json)
