# Corporate Workload

**Status:** Spoke, connected peerings, subnet NSGs, Private DNS, private Blob
Storage, container-scoped managed identity and Blob diagnostics implemented.
Historical private HTTPS/Blob list, write denial and workload NSG decisions
verified (T-04/T-06/T-12); current Storage ACL and subnet/NSG configuration
confirmed by operator-provided 21-check ARM readback. The temporary validation
client was removed and T-17 confirmed expected compute/disk residue absence.
Separate read-only GitHub OIDC identity and allowed/denied ARM reads verified
(T-15); deployment/state authorisation was not tested.

**Provider scope:** sub-workload-corp-prod.

## Current operating boundary

Retain the private PaaS and scoped identities; use reviewed IaC changes and
approved tests. Do not redeploy the temporary validation client or a paid
network service simply to repeat historical evidence.

## Proposed first deployment - 2026-12-20

Use the existing management storage backend with `05-workload-corp-prod.terraform.tfstate` and the Corp workload subscription as provider target. Pin AzureRM 5.0.0. Deploy `rg-alz-corp-prod-weu`, `vnet-alz-corp-prod-weu` (`10.20.0.0/16`), `snet-workload` (`10.20.1.0/24`) and `snet-private-endpoints` (`10.20.2.0/24`). Disable default outbound access explicitly for both subnets. Use declared CIDR inputs, consistent tags on taggable resources and descriptive resource labels. The first plan should create four resources. Configure the cross-subscription peering, NSGs, endpoint network policies and private DNS as subsequent reviewed steps; do not claim microsegmentation or private access from the VNet/subnet creation alone.

## Code review

The operator implemented the resource group, spoke VNet, two subnets and CIDR validations independently. The review corrected duplicate subnet resource addresses and names, changed the quoted literal `"var.tags"` to the typed map reference `var.tags`, standardised variable labels to snake_case, added matching example inputs, validated tenant and subscription GUIDs, and defined the project tags for RG/VNet (subnets do not support tags). Both subnet definitions explicitly disable implicit default outbound access. Outputs expose VNet and subnet references needed by subsequent peering and workload resources; no credentials are exported. The local Corp inputs were verified against the governance associations and a unique backend key was prepared. An isolated offline provider initialisation and validation using the installed AzureRM 5.0.0 binary passed. No cloud changes were made by the review.

Initial plan reviewed: four additions, zero changes/deletions; the spoke and both subnet CIDRs match the IP plan, both subnets explicitly disable default outbound access, and tags/outputs match the intended design. Private endpoint network policies remain disabled in this foundation plan and will be deliberately configured when implementing endpoint-subnet security. No NSG, route enforcement or workload access is yet implied. Apply pending.

The operator supplied the successful apply summary (`4 added, 0 changed, 0 destroyed`) and the intended VNet/subnet outputs. Next manage both peering directions in this workload root, using the default Corp provider and an explicitly scoped Connectivity provider alias. Resolve the existing hub using an AzureRM VNet data source rather than granting the workload root access to another stack's entire state. Allow direct virtual-network traffic, but initially disable forwarded traffic, gateway transit and remote gateways; no firewall or gateway exists in this design stage. Serialise peering operations and verify Connected on both sides. Peering supplies connectivity, not segmentation; NSG and traffic tests follow.

## Peering plan review

The operator implemented both cross-subscription peerings, the Connectivity provider alias and the Hub data source. The connectivity subscription input matched the verified governance association, and the variable validation correctly checks its own input. Local format and configuration validation passed. The preview successfully read the existing Hub and refreshed the Corp Spoke, then proposed exactly two peering additions, zero changes or deletions. The local and remote VNet references are correct in both directions. Direct VNet access is enabled, full-VNet peering is selected, forwarded traffic and gateway sharing are disabled, and the second peering explicitly depends on the first. The public input example includes the additional Connectivity subscription placeholder. Apply and Connected-state/runtime evidence remain pending.

The operator reported successful apply (`2 added, 0 changed, 0 destroyed`). Both peering resources were created without replacing either VNet. Independent CLI captures verify both directions report Connected. Next implement the two subnet NSGs and endpoint-specific NSG policies according to the [subnet security matrix](../../../docs/architecture/network-topology.md). No actual traffic flow or segmentation has yet been verified.

## NSG implementation review - 2026-12-20

The operator attempted the NSG implementation; the review corrected duplicate NSG resource labels, duplicated rule names and invalid access casing, then implemented the approved traffic matrix in `nsg.tf`. The workload NSG permits TCP/443 only to the private-endpoint CIDRs before explicit deny rules for other initiation paths. The endpoint NSG permits TCP/443 from the workload CIDRs and denies other inbound initiation. Each NSG has its own subnet association, and `main.tf` explicitly enables NSG-only private endpoint network policies. Tags are reused on both NSGs. Terraform formatting and local validation passed. Expect four additions (two NSGs and two associations) and one in-place endpoint-subnet policy change. No cloud changes or runtime allow/deny tests have yet occurred.

The reviewed plan matched the matrix and the operator supplied successful apply (`4 added, 1 changed, 0 destroyed`). Runtime traffic verification remains pending. Next consume the centrally managed Blob private DNS zone from the Connectivity subscription and create the private Storage dependency in Corp; do not duplicate the DNS zone inside the spoke.

## Private storage implementation - 2026-12-20

After the operator deployed the centrally owned Blob private DNS zone and Hub link, `private_storage.tf` was implemented in the Corp workload root. It reads the zone via the Connectivity alias, creates the spoke link without VM auto-registration, creates a Standard LRS StorageV2 account using a stable subscription-derived name suffix, creates a private container through its ARM storage account ID, and creates a Blob private endpoint in the NSG-protected endpoint subnet. The endpoint DNS zone group references the central zone. Public network access, anonymous blob access and shared-key access are disabled; HTTPS/TLS 1.2 and Entra portal authentication are configured. The account name, container name, ARM ID and endpoint private IP are exported without keys. Formatting and `terraform validate` passed. Expect four additions and no destructive changes; no workload data, identity grants or runtime evidence yet. Storage/Private Link/DNS billing must be reviewed separately.

The operator supplied successful apply (`4 added, 0 changed, 0 destroyed`) and endpoint private address `10.20.2.4`. `identity.tf` was then prepared with a user-assigned identity and a container-scoped Storage Blob Data Reader role assignment. It uses the managed identity principal ID and the existing container ARM ID; credentials are not embedded. Local validation passed. Two new resources are expected. Verify actual identity and network controls with a short-lived, cost-reviewed private workload/client rather than claiming success from resource deployment alone.

The operator successfully registered Microsoft.ManagedIdentity in Corp after an initial registration failure and reported two additions with no changes or deletions. The workload identity and scoped Reader assignment are deployed per operator.

## Optional private validation client

`validation_vm.tf` defines a short-lived Ubuntu Linux VM and one private NIC; `enable_validation_vm` is false by default. Review VM SKU, disk and diagnostics costs before enabling. Supply only an OpenSSH public key in ignored inputs; the VM has password authentication disabled, no public IP and no inbound SSH allowance. The pre-created user-assigned managed identity is attached after its container-scoped Reader role assignment. A cloud-init script uses Azure-provided DNS, IMDS and HTTPS Blob REST requests, without downloading packages or requiring Internet egress. It waits for RBAC propagation, emits only sanitised outcome lines to boot diagnostics and never logs an access token. The port-80 timeout is consistent with the deny rule but should be corroborated by Network Watcher for rule attribution. A write unexpectedly succeeding is a failed test and may leave a harmless non-overwriting canary blob; clean it up with separately authorised access. At preparation time, Terraform formatting, configuration validation and Python syntax checks passed. The subsequently deployed temporary client demonstrated the private path and scoped identity outcomes (T-04/T-06/T-12); current T-17 inventory confirms expected residues are absent. Disable the optional VM after collecting evidence and review only VM/NIC deletion; retain the landing zone resources.

## Files

- `versions.tf`: Terraform and AzureRM constraints.
- `providers.tf`: Explicit tenant and subscription context.
- `variables.tf`: Starter inputs, extend once design is confirmed.
- `main.tf`: Resource composition to implement.
- `outputs.tf`: Add non-secret outputs when needed.
- `terraform.tfvars.example`: Placeholder inputs, not real identifiers.
- `backend.tf` and `backend.hcl.example`: Partial backend configuration; use after bootstrap.

See the [deployment guide](../../../docs/deployment-and-cleanup.md) before planning or applying.
