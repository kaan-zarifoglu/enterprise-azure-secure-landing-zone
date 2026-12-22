# Connectivity

**Status:** Hub VNet, shared-services subnet, Blob Private DNS and Hub link are
implemented. Bidirectional Corp peering and private Blob DNS resolution were
verified under [T-06](../../../evidence/T-06-network-segmentation/README.md) and
[T-04](../../../evidence/T-04-private-paas-access/README.md).

**Provider scope:** `sub-platform-connectivity`. **State key:** `04-connectivity.terraform.tfstate`.

## Purpose and implemented resources

Provide the shared network and DNS foundation for private workload connectivity.

| Resource | Configuration |
|---|---|
| Resource group | `rg-alz-connectivity-weu` |
| Hub VNet | `vnet-alz-hub-weu`, 10.10.0.0/16 |
| Shared-services subnet | `snet-shared-services`, 10.10.1.0/24; default outbound access disabled |
| Shared Blob private DNS zone | `privatelink.blob.core.windows.net` |
| Hub DNS link | VM auto-registration disabled; Blob endpoint records are supplied through the DNS zone group in the workload root |

## Dependencies and operating boundary

Use the approved management-state backend, the Connectivity provider target and
the reviewed network address plan. Verify required Microsoft.Network provider
registration. Tenant/subscription and CIDR inputs are validated; address
containment and overlap are also checked in the [network design](../../../docs/architecture/network-topology.md).

The workload root consumes the existing Hub and shared DNS using an explicit
Connectivity provider alias, and owns both peerings and the spoke DNS link.
Do not duplicate the zone or grant the workload broad remote-state access.

## Validation and limitations

The Hub and separate state metadata, connected bidirectional peerings and historical
private Blob DNS/HTTPS path are evidenced in T-06/T-04. The shared-services subnet
is intentionally empty. Disabling default outbound access is not a substitute
for an NSG, routing or egress inspection. Firewall, Gateway, DNS resolver and
central egress inspection are design-only extensions; no such resources are deployed.

## Deployment and source

See the [deployment guide](../../../docs/deployment-and-cleanup.md) and
[network topology](../../../docs/architecture/network-topology.md).

- `main.tf`: Hub and shared-services subnet.
- `dns.tf`: Shared private DNS zone and Hub link.
- `outputs.tf`: Hub, subnet and DNS resource references.
- `providers.tf`, `versions.tf`, `variables.tf`: Provider context, constraints and typed inputs.
- `terraform.tfvars.example`, `backend.hcl.example`: Non-sensitive input and backend templates.
