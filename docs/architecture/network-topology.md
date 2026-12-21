# Network and Private Connectivity

**Status:** Hub/spoke networking and private Blob access implemented. See the
[as-built network and private PaaS view](diagrams/03-secure-network-private-paas.png)
for the 2026-12-21 snapshot and historical test path. The earlier conceptual
planning material below is retained for design context; optional services are not deployed.

The [operator-provided live configuration readback](../../evidence/T-06-network-segmentation/11-corp-security-configuration.txt)
confirmed both subnet NSG associations, exact custom rules, endpoint network
policies, disabled default outbound access and workload Storage ACLs (21/21
combined checks). This does not constitute a renewed traffic or effective-route test.

## Proposed IP plan and initial deployment - 2026-12-20

| Network or subnet | CIDR | Role |
|---|---|---|
| Hub VNet `vnet-alz-hub-weu` | `10.10.0.0/16` | Central connectivity, Security and DNS infrastructure |
| Hub shared-services subnet `snet-shared-services` | `10.10.1.0/24` | Initial shared-services network boundary; no services deployed yet |
| Reserved AzureFirewallSubnet | `10.10.0.0/26` | Optional future Azure Firewall; do not deploy Firewall without cost and routing review |
| Corp spoke `vnet-alz-corp-prod-weu` | `10.20.0.0/16` | Corporate workload network |
| Corp workload subnet | `10.20.1.0/24` | Workload compute/application connectivity |
| Corp private endpoint subnet | `10.20.2.0/24` | Private PaaS endpoints |

The address ranges do not overlap within this lab design. Validate against existing and future connected networks before deployment. First deploy the hub VNet and shared-services subnet; create peering, NSGs, private DNS and private endpoint resources in subsequent reviewed steps. A hub VNet and peering alone do not provide traffic inspection or automatic microsegmentation.

## Proposed subnet security matrix - 2026-12-20

The Hub and Corp Spoke and their bidirectional Connected peerings are evidenced in T-06. The example workload is initially a client of a private HTTPS PaaS dependency, with no inbound application service or explicit Internet egress. Introduce two subnet-level NSGs, using the declared Corp workload and private-endpoint CIDR inputs rather than broad `VirtualNetwork` allow rules. Custom rules override default VNet allowances. NSGs are stateful, so permitted HTTPS response traffic does not require opening an additional initiation path.

| NSG | Priority | Direction | Source | Destination | Protocol/port | Action |
|---|---:|---|---|---|---|---|
| Workload | 100 | Outbound | Workload subnet | Private endpoint subnet | TCP/443 | Allow |
| Workload | 4096 | Outbound | Any | Any | Any | Deny |
| Workload | 4096 | Inbound | Any | Any | Any | Deny |
| Private endpoints | 100 | Inbound | Workload subnet | Private endpoint subnet | TCP/443 | Allow |
| Private endpoints | 4096 | Inbound | Any | Any | Any | Deny |

Enable NSG-specific private endpoint network policies (`NetworkSecurityGroupEnabled`) on the dedicated endpoint subnet before testing endpoint traffic. No UDR-specific policy or firewall inspection is claimed. This initial client-only allowlist intentionally excludes arbitrary lateral access and Internet egress. Add reviewed explicit platform/deployment-management connectivity only if needed by the selected workload; verify DNS, identity/token access and workload operations rather than assuming this minimal rule set supports all future application services. Traffic enforcement must be tested with actual endpoints and authorised lab clients.

```mermaid
flowchart TD
    subgraph C["Connectivity subscription"]
        H["Hub VNet"]
        DNS["Private DNS zones"]
        FW["Azure Firewall (optional)"]
        H --- FW
    end
    subgraph W["Corporate workload subscription"]
        Spoke["Spoke VNet"]
        App["Example workload"]
        PE["Private endpoint"]
        Data["Storage or Key Vault"]
        Spoke --- App
        App --> PE
        PE --> Data
    end
    H <-->|VNet peering| Spoke
    DNS -.->|VNet link| Spoke
    FW -.->|Optional inspected egress via UDR| Spoke
```

| Flow | Planned control |
|---|---|
| Workload to protected PaaS | Private endpoint, private DNS, authenticated data-plane access |
| Hub to spoke | Peering and deliberate network rules |
| Workload egress | Reviewed NSG/routing baseline; optional Azure Firewall and UDR |
| Public access to protected PaaS | Disabled, tested from an unauthorised external vantage point |

See the [architecture pack](diagrams/README.md) for the editable source and
exported views of network boundaries, service choices, security controls and logged flows.
