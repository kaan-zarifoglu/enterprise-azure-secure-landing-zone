# Connectivity

**Status:** Hub, shared-services subnet, Blob Private DNS and Hub link are
implemented. Bidirectional Corp peering and private Blob DNS resolution were
verified in T-06/T-04. The hub's shared-services subnet is intentionally
empty; Terraform does not deploy Firewall, Gateway, or DNS resolver.

**Provider scope:** sub-platform-connectivity.

## Current operating boundary

Maintain the hub network, shared Private DNS and reviewed peering. Optional
Firewall requires explicit routing, cost approval and a controlled test window.
See [network topology](../../../docs/architecture/network-topology.md).

## Initial implementation plan - 2026-12-20

Use the existing management state-storage backend with distinct `04-connectivity.terraform.tfstate` key and the Connectivity subscription as the AzureRM provider target. Align the provider constraint with AzureRM 5.0.0; register Microsoft.Network in the Connectivity subscription when needed. Create `rg-alz-connectivity-weu`, `vnet-alz-hub-weu` (`10.10.0.0/16`) and standalone subnet `snet-shared-services` (`10.10.1.0/24`), using descriptive Terraform labels. Export Hub VNet ARM ID, name and resource group for later peering. This proposed first plan should create three resources and no paid firewall, gateway or resolver. See the [network design](../../../docs/architecture/network-topology.md).

## Code review and input design

The operator's initial implementation separated the resource group, VNet and subnet and exposed CIDR inputs. The review corrected the subnet's `virtual_network_name` reference to the actual Hub VNet. Address inputs now use `list(string)` to match the provider interfaces without wrapping scalar values, and validate IPv4 CIDR syntax; containment and overlap are checked by the reviewed IP plan and Azure, not asserted by that validation. Subscription/tenant inputs reject malformed or placeholder GUIDs. Common lab tags are defined once and used on taggable resources. Outputs expose the VNet and subnet identifiers without exporting secrets. The required provider is pinned consistently to AzureRM 5.0.0, example inputs match the declared variables, and local inputs and backend configuration remain ignored by Git.

Keep the reserved firewall CIDR in the architecture IP plan until the firewall option is reviewed; its required Azure subnet name is `AzureFirewallSubnet`. Spoke network inputs belong to the separate workload root rather than unused inputs in this root. An isolated offline provider initialisation and `terraform validate` succeeded using the already installed AzureRM 5.0.0 binary, and formatting passed. No remote backend connection, Azure deployment or runtime network test is claimed from those checks.

## Initial plan review

The operator successfully initialised the remote backend, resolved AzureRM 5.0.0 and validated the configuration. The preview showed three intended additions with correct names, address ranges, references, tags and outputs; zero updates/deletions. It also exposed the provider default `default_outbound_access_enabled = true` on the shared-services subnet. Set this explicitly to false before deployment to require deliberate outbound connectivity rather than relying on implicit default egress. This does not itself block all outbound traffic; NSGs, routes and any explicit egress service require separate design and testing.

The operator corrected the subnet setting and supplied the successful apply summary (`3 added, 0 changed, 0 destroyed`). The local source, formatting and validation were checked again, and the initial backend metadata confirms the intended separate state key and Entra authentication. The outputs identify the Hub VNet, resource group and shared-services subnet; the raw identifiers are not included in the repository evidence. The next step is the corporate spoke network and cross-subscription peering.

## Proposed central private DNS - 2026-12-20

The Corp Spoke and bidirectional peering have been verified. Create the Azure Blob private DNS zone `privatelink.blob.core.windows.net` in the Connectivity resource group and link it to the existing Hub VNet. The Corp workload root will manage the spoke's VNet link using its Connectivity provider alias, then attach the private endpoint's DNS zone group to this shared zone. Disable VM auto-registration on these links; the endpoint DNS zone group supplies the storage record. DNS resolution does not grant network or data-plane access. No DNS resolver, Firewall or duplicated private zone is needed in this initial lab.

The operator's partial `dns.tf` was completed with the Connectivity resource-group reference, both intended resources and shared user-defined tags. The zone ARM ID is exposed in `outputs.tf`. Formatting and local Terraform validation passed. Expect two new resources in the next plan; deployment, spoke link and DNS resolution remain pending.

The operator supplied the reviewed preview: `2 to add, 0 to change, 0 to destroy`, correct Connectivity resource group, Hub VNet link, `registration_enabled = false`, tags and output. Apply pending.

The operator supplied the successful two-resource apply summary and Blob private DNS zone ID output. The central DNS zone and Hub link are deployed per operator; the Corp root now references this zone for its spoke link and private storage dependency.

## Files

- `versions.tf`: Terraform and AzureRM constraints.
- `providers.tf`: Explicit tenant and subscription context.
- `variables.tf`: Starter inputs, extend once design is confirmed.
- `main.tf`: Resource composition to implement.
- `outputs.tf`: Add non-secret outputs when needed.
- `terraform.tfvars.example`: Placeholder inputs, not real identifiers.
- `backend.tf` and `backend.hcl.example`: Partial backend configuration; use after bootstrap.

See the [deployment guide](../../../docs/deployment-and-cleanup.md) before planning or applying.
