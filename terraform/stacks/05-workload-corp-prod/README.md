# Corporate Workload

**Status:** Private Blob dependency, spoke, connected peerings, subnet NSGs,
Private DNS, scoped managed identities and Blob diagnostics implemented.
Historical runtime tests and current-at-2026-12-21 configuration readback
are separately recorded in the evidence below. The temporary validation
client was removed.

**Provider scope:** `sub-workload-corp-prod`; explicit Connectivity alias for
cross-subscription network/DNS operations. **State key:** `05-workload-corp-prod.terraform.tfstate`.

## Purpose and implemented resources

Demonstrate a protected internal workload dependency and least-privilege
data access within a governed corporate landing zone.

| Resource | Configuration |
|---|---|
| Resource group and spoke | `rg-alz-corp-prod-weu`, `vnet-alz-corp-prod-weu`, 10.20.0.0/16 |
| Workload subnet | 10.20.1.0/24; default outbound access disabled; workload NSG |
| Private-endpoint subnet | 10.20.2.0/24; default outbound access disabled; endpoint NSG and NSG-only private endpoint network policies |
| Cross-subscription network | Bidirectional Hub/Spoke peering; central Blob DNS link without VM auto-registration |
| Blob dependency | Standard LRS StorageV2, private container and Blob private endpoint; public network, anonymous and shared-key access disabled; HTTPS/TLS 1.2; default-deny network ACL with no service bypass |
| Workload identity | Dedicated user-assigned managed identity with Storage Blob Data Reader at container scope |
| Security telemetry | Blob read, write and delete logs to the dedicated Security workspace |
| GitHub OIDC proof | Optional separate environment-bound managed identity with Reader at workload RG scope; no backend/data-plane grant |

## Dependencies and security model

- Approve the Corp and Connectivity provider scopes and the dedicated management-state key.
- Consume the existing Hub and central Blob private DNS zone through data sources and the explicit Connectivity alias; do not copy another root's state or duplicate the shared zone.
- Pass the Security workspace resource ID explicitly for Blob diagnostics; review source/destination permissions and cost.
- Restrict workload-initiated outbound traffic to HTTPS towards the endpoint-subnet CIDR with explicit deny rules; endpoint inbound policy permits the workload CIDR on HTTPS and denies other inbound initiation. Peering supplies connectivity, not security isolation by itself.
- Review scoped managed-identity assignment prerequisites, including provider registration when required. An ARM Reader identity is not a Blob reader, state identity or deployer.

## Optional validation client

`validation_vm.tf` defines a short-lived Linux VM and private NIC. The input
`enable_validation_vm` defaults to false. Enable only in an approved test window
after reviewing compute, disk and diagnostics costs. Provide a public SSH key
through ignored inputs; password authentication, public IP and inbound SSH
allowance are absent from this configuration.

The cloud-init validation script uses Azure DNS, IMDS and Blob REST to emit
sanitised status lines without logging access tokens. A successful write is a
failed negative test; investigate and clean up any test artifact using separately
authorised access. Disable the optional VM after testing and review the intended
VM/NIC removal, not the baseline workload. T-17 records absence of expected
temporary compute/disk residues.

## Validation and limitations

| Evidence | Observed result |
|---|---|
| [T-04](../../../evidence/T-04-private-paas-access/README.md) | Historical private DNS, HTTPS, authenticated Blob list and denied write; external identity differed, limiting network-only attribution |
| [T-06](../../../evidence/T-06-network-segmentation/README.md) | Connected peerings; actual HTTPS/TCP-80 outcomes corroborated by workload NSG evaluation; operator-provided 21-check combined Storage/NSG configuration readback |
| [T-12](../../../evidence/T-12-blob-security-logging/README.md) | Resource-specific Blob log ingestion and scoped manual denied-write detection |
| [T-15](../../../evidence/T-15-github-oidc/README.md) | Separate read-only federation and allowed/denied ARM RG reads; no deployment or state access tested |
| [T-17](../../../evidence/T-17-cost-governance/README.md) | Temporary validation residues absent within the tested inventory scope |

No renewed runtime path or comprehensive endpoint enforcement test is implied by
configuration readback. LRS, no Firewall and optional services are explicit lab
trade-offs, not production recommendations. Independent deployment and state access
boundaries are [design only](../../../docs/architecture/deployment-identity-and-state-design.md).

## Deployment and source

See the [deployment guide](../../../docs/deployment-and-cleanup.md) and
[network security matrix](../../../docs/architecture/network-topology.md).

- `main.tf`, `peering.tf`, `nsg.tf`: Spoke, connectivity and subnet rules.
- `private_storage.tf`: DNS link, private Storage dependency and endpoint.
- `identity.tf`, `github_oidc.tf`: Workload identity and optional federated Reader.
- `diagnostics.tf`: Blob telemetry.
- `validation_vm.tf`, `scripts/validate-private-storage.sh.tftpl`: Optional test client and runtime checks.
- `providers.tf`, `versions.tf`, `variables.tf`, `outputs.tf`: Scoped provider contexts, typed inputs and resource references.
- `terraform.tfvars.example`, `backend.hcl.example`: Non-sensitive input and backend templates.
