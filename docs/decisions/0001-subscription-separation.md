# ADR-0001: Separate platform and workload subscriptions

**Status:** Accepted; four project subscription boundaries implemented (T-01)  
**Date:** 2026-12-16  
**Requirements:** BR-02, SEC-01, SEC-03

## Context

Shared services and workload teams require distinct ownership, permissions and billing visibility.

## Decision

Use dedicated connectivity, management, security and corporate workload subscriptions in one Entra tenant within the project hierarchy. The existing Sandbox is represented in hierarchy placement only and excluded from operational scope.

## Alternatives considered

- Single subscription with resource groups: simpler but weaker demonstration of subscription-level isolation.
- Additional identity/non-production subscriptions: useful later but not required for the first scope.

## Consequences

Requires scoped cross-subscription access and safe management group association. Shared platform services can be governed independently of the workload. Confirm billing and subscription availability before deployment.

## Validation

T-01 and T-03 verify subscription placement and delegated access.

## Reference

- [Microsoft CAF – subscriptions](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/landing-zone/design-area/resource-org-subscriptions)
