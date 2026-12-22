# Terraform Architecture

Independent roots provide separate state keys and lifecycles; independent permission
boundaries must be implemented explicitly. The bootstrap foundation and five
operational roots are implemented. The governance import and persisted state
were verified, and separate keys were evidenced for all operational roots.
All six roots passed static CI format and validation. Separate keys share a
container and operator identity; independent deployment and state permissions
are still design-only. Refer to the [evidence register](../evidence/README.md)
for actual verification scope and limitations.

| Root | Responsibility | Dependencies |
|---|---|---|
| bootstrap | Secure state storage | Existing approved subscription |
| stacks/01-governance | Management groups, subscription placement, Policy and RBAC | Bootstrap |
| stacks/02-management | Operational monitoring | Governance |
| stacks/03-security | Security monitoring, selected Defender configuration, optional Sentinel | Governance |
| stacks/04-connectivity | Hub networking, shared DNS, optional Firewall | Governance and monitoring destinations |
| stacks/05-workload-corp-prod | Spoke, private workload, managed identity, peering | Governance, connectivity and monitoring |

Each provider takes explicit tenant and subscription inputs. Cross-subscription operations such as peering can require provider aliases and narrowly scoped permissions; add these as needed.

Each operational root has a partial AzureRM backend and unique state key example. After bootstrap, copy its backend example to ignored `backend.hcl` and substitute approved values. The bootstrap root initially uses separate local state. Do not commit state, plans, real inputs or credentials. Commit provider lock files after resolving provider versions.

The lab uses explicit resources within independent roots. Reusable modules and Azure Verified Modules are future refactoring options when genuine reuse and ownership justify abstraction; no reusable module implementation is claimed.

## Validation

From the repository root:

```powershell
./scripts/Test-Terraform.ps1 -FormatOnly
./scripts/Test-Terraform.ps1
```

Full validation downloads providers, initialises without a backend and validates configuration. It does not deploy Azure resources or prove permissions. Use a clean checkout for CI-style checks when a real backend was previously initialised.
