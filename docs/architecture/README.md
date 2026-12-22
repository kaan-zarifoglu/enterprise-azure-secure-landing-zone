# Architecture Overview

**Status:** Lab architecture snapshot as of 2026-12-21. The hierarchy, networking,
monitoring, private workload, static CI and scoped OIDC proof are implemented;
individual verification scope and limitations are tracked in the evidence register.
The enterprise deployment and state-isolation target remains design only.

![Platform overview](diagrams/01-platform-overview.png)

The [Azure Architecture Pack](diagrams/README.md) contains six editable Lucid
views with repository-native PNG exports, including explicit lab/target separation.

## Architecture views

- [Management group and subscription hierarchy](management-groups.md)
- [Network and private connectivity architecture](network-topology.md)
- [Terraform state backend architecture](state-backend.md)
- [Enterprise deployment identity and state isolation design](deployment-identity-and-state-design.md)
- [Enterprise extensions and cost/acceptance review](enterprise-extensions-review.md)
- [Azure Policy lifecycle and exception governance](policy-lifecycle.md)
- [Centralised monitoring architecture](monitoring.md)
- [Architecture decision records](../decisions/README.md)
- [Threat and risk register](threat-and-risk-register.md)
- [Architecture pack and editable diagram source](diagrams/README.md)

## Lab versus enterprise design

| Capability | Lab implementation / configuration | Enterprise extension |
|---|---|---|
| Resource organisation | Verified hierarchy with four in-scope platform/workload subscriptions plus an out-of-scope private Sandbox subscription (placement only) | Automated subscription vending, additional archetypes |
| Governance | Scoped management-group policies and RBAC; staged policy rollout verified | Production exception approval and continuous control reporting (documented operating model) |
| Connectivity | Hub/spoke, peering, NSGs, private DNS and private endpoints | Resilient hybrid connectivity, private DNS resolver, central inspection |
| Management | Central operational monitoring workspace | Retention standards, multiregion operating model |
| Security | Security subscription and log destination, selected posture features | SOC model, Sentinel automation, additional paid protection |
| Workload | Private corporate workload with managed identity | Production and non-production subscriptions per workload |
| Automation | Six Terraform roots, enforced static CI gates and independently scoped read-only OIDC validation | Federated deployment identity and approval-gated CI/CD |
| Terraform state | Deployed state storage in the management subscription; five operational remote state keys using Entra ID and IP-restricted access, sharing one private container | Private endpoint, private runner and separate identity-level state boundaries |

## Lab IP address plan

| Network | Range (firewall reserved only) |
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
