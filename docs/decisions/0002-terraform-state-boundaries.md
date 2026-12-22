# ADR-0002: Independent Terraform roots and state

**Status:** Accepted; six roots and five operational remote state keys implemented; permission isolation is design-only  
**Date:** 2026-12-16  
**Requirements:** SEC-03, SEC-08

## Context

A monolithic state combines components with different owners, permissions and lifecycles.

## Decision

Use a bootstrap root and separate governance, management, security, connectivity and workload roots. Store each operational stack state in its own Azure Blob key after bootstrapping. Pass necessary non-secret outputs as explicit inputs initially rather than granting broad remote-state access.

## Alternatives considered

- One root: convenient but poor lifecycle separation.
- Fully independent component pipelines: appropriate at greater scale, deferred here.

## Consequences

Dependencies and deployment order need documentation. State access must be restricted; state and plans may contain sensitive values. Entra-authenticated storage and local CLI access are implemented. The five operational keys share one container and operator boundary; the optional federated GitHub Reader is a separate ARM read-only proof, not a backend or deployment identity.

## Validation

T-08: validate roots independently, review plans and perform repeat plan verification.

## Reference

- [Terraform AzureRM backend](https://developer.hashicorp.com/terraform/language/backend/azurerm)
