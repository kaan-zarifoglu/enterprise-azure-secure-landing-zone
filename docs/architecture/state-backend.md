# Terraform State Backend Architecture

**Status:** Bootstrap deployed; all five operational stack state keys verified. State keys share the existing private container and operator role; independent deployment identity/state authorization boundaries are not yet implemented.

**Detailed architecture:** [Current DevSecOps, OIDC and state boundaries](diagrams/05-devsecops-oidc-state.png) and [enterprise target (not deployed)](diagrams/06-enterprise-target.png).

## State and access boundaries

```mermaid
flowchart TD
    Bootstrap["Bootstrap Terraform root"] --> Local["Protected local bootstrap state"]
    Bootstrap --> Storage["State storage account"]
    subgraph Management["Management subscription"]
        Storage --> Container["Private tfstate container"]
    end
    Stacks["Operational Terraform roots"] -->|Entra ID and approved IP| Container
```

The bootstrap root uses local state initially, since the backend does not yet exist. Each operational root uses its own remote state blob key after the backend has been provisioned and validated.

| Operational root | Remote state key |
|---|---|
| Governance | `01-governance.terraform.tfstate` |
| Management | `02-management.terraform.tfstate` |
| Security | `03-security.terraform.tfstate` |
| Connectivity | `04-connectivity.terraform.tfstate` |
| Corporate workload | `05-workload-corp-prod.terraform.tfstate` |

## Security design

- Account-level anonymous blob access and shared-key authorisation disabled.
- Entra ID-enabled backend, with container-scoped Storage Blob Data Contributor for the lab deployment identity.
- HTTPS-only, minimum TLS 1.2 and deny-by-default network rules. The selected operator public IPv4 is permitted; its value is not published.
- Blob versioning and seven-day blob/container soft-delete retention for recovery.
- Separate keys provide lifecycle separation, **not isolation between identities that share the same container-level role**. Truly independent security boundaries may need separate containers and deployment identities.
- A private endpoint and private CI runner are a future enterprise extension. The initial lab public endpoint is IP-restricted, not private.

The operational backends use explicit tenant/subscription context and the approved Azure CLI identity. Governance adoption and persistent remote state were verified through a no-change plan and the [container listing](../../evidence/T-08-terraform-governance-adoption/03-remote-state-blob.png); all five keys were subsequently evidenced in [T-06](../../evidence/T-06-network-segmentation/03-connectivity-state-blob.png). The optional GitHub OIDC lab identity has intentionally no state permissions and is not a deployment identity. See [ADR-0005](../decisions/0005-federated-ci-and-state-boundaries.md) for a future state-container, RBAC and runner-network separation design. No state migration is undertaken by the OIDC proof.

See [ADR-0003](../decisions/0003-bootstrap-provider-and-state-security.md) and [T-08 deployment and backend verification](../../evidence/T-08-terraform-governance-adoption/bootstrap-deployment-and-backend.md).
