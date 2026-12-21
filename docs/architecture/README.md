# Architecture Overview

**Status:** Hierarchy verified, Terraform state foundation deployed and governance backend initialised. Other architecture views remain proposed; update diagrams as implementation progresses.

## Architecture views

- [Management group and subscription hierarchy](management-groups.md)
- [Network and private connectivity architecture](network-topology.md)
- [Terraform state backend architecture](state-backend.md)
- [Centralised monitoring architecture](monitoring.md)
- [Architecture decision records](../decisions/README.md)
- [Threat and risk register](threat-and-risk-register.md)
- [Editable diagram assets](diagrams/README.md)

## Lab versus enterprise design

| Capability | Proposed lab implementation | Enterprise extension |
|---|---|---|
| Resource organisation | Verified project hierarchy with four platform/workload subscriptions plus Sandbox | Automated subscription vending, additional archetypes |
| Governance | Scoped management-group policies and RBAC | Policy lifecycle, exemptions, control reporting |
| Connectivity | Hub/spoke, peering, NSGs, private DNS and private endpoints | Resilient hybrid connectivity, private DNS resolver, central inspection |
| Management | Central operational monitoring workspace | Retention standards, multiregion operating model |
| Security | Security subscription and log destination, selected posture features | SOC model, Sentinel automation, additional paid protection |
| Workload | Private corporate workload with managed identity | Production and non-production subscriptions per workload |
| Automation | Independent Terraform roots and validation-only CI | Federated deployment identity and approval-gated CI/CD |
| Terraform state | Deployed state storage in the management subscription; governance backend initialised using Entra ID and IP-restricted access | Private endpoint, private runner and separate identity-level state boundaries |

## Preliminary IP address plan

| Network | Proposed range |
|---|---|
| Hub VNet | 10.10.0.0/16 |
| Corp spoke VNet | 10.20.0.0/16 |
| Firewall subnet (optional) | 10.10.0.0/26 |
| Workload subnet | 10.20.1.0/24 |
| Private endpoint subnet | 10.20.2.0/24 |

Validate overlap, sizing and service requirements before deployment.

## Design constraints

- Avoid new tenant-root assignments; scope policies and RBAC to dedicated project hierarchy.
- Platform operators own central services; application access is separately delegated.
- Private endpoint DNS must resolve from intended workload networks.
- Document operational and security log destinations, retention and costs.
- VNet peering alone does not prove controlled egress; firewall inspection claims require explicit routing and testing.
