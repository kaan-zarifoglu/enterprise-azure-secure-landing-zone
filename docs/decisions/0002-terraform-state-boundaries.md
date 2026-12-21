# ADR-0002: Independent Terraform roots and state

**Status:** Accepted; implementation in progress  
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

Dependencies and deployment order need documentation. State access must be restricted; state and plans may contain sensitive values. Plan to use Entra-authenticated storage, with local CLI initially and federated CI authentication after a separate setup.

## Validation

T-08: validate roots independently, review plans and perform repeat plan verification.

## Reference

- [Terraform AzureRM backend](https://developer.hashicorp.com/terraform/language/backend/azurerm)
