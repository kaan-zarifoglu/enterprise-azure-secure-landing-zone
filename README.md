# Enterprise Azure Secure Landing Zone

> Portfolio project | Status: Implementation in progress | Azure lab, not production.

An enterprise-inspired Azure foundation for a fictional mid-sized company migrating internal business applications to the cloud. The project connects business requirements, security architecture, Terraform implementation and verifiable security controls.

## Project objectives

- Establish a multi-subscription platform with governance, networking, management and security monitoring.
- Onboard a representative private corporate workload in a dedicated workload subscription.
- Enforce security guardrails and least privilege.
- Deploy repeatably and test security controls with sanitised evidence.

## Proposed subscriptions

| Subscription | Responsibility |
|---|---|
| `sub-platform-connectivity` | Hub networking, Private DNS, optional Azure Firewall |
| `sub-platform-management` | Operational monitoring |
| `sub-platform-security` | Security monitoring, optional Microsoft Sentinel |
| `sub-workload-corp-prod` | Private example business workload |
| `sandbox-dev` | Additional separate experimentation subscription |

These five lab subscription placements are shown in the [T-01 evidence](evidence/T-01-management-group-hierarchy/README.md). Production is a simulated workload environment.

## Repository map

| Directory | Purpose |
|---|---|
| [docs](docs/) | Requirements, architecture, ADRs, security controls and runbook |
| [terraform](terraform/) | Bootstrap, independent deployment stacks and modules |
| [tests](tests/) | Security test plan |
| [evidence](evidence/) | Sanitised test records |
| [scripts](scripts/) | Local validation utilities |
| [.github](.github/) | Pull request workflow and validation-only CI |

## Getting started

1. [Project roadmap](docs/roadmap.md)
2. [Business and security requirements](docs/requirements.md)
3. [Architecture overview](docs/architecture/README.md)
4. [Security control matrix](docs/security-control-matrix.md)
5. [Terraform architecture](terraform/README.md)
6. [Deployment and cleanup guide](docs/deployment-and-cleanup.md)
7. [Security validation plan](tests/README.md)

## Current status

The management-group hierarchy and five subscription placements were adopted into Terraform following verification and an import-only plan. The Entra-authenticated state backend holds separate state blobs for all five operational stacks. Allowed Locations, the extended Storage Baseline (secure transfer, anonymous Blob access, public network access, shared key and Private Link audit), Corp Public IP deny and custom project-tag guardrails have been verified through positive/negative policy tests and scoped compliance review. Central operational Activity Logs from four subscriptions and 28 Defender recommendation records are verified in separate Management and Security workspaces. Hub/spoke networking, connected peerings, subnet NSGs, Blob Private DNS and a private Storage account with container-scoped managed identity are deployed. A temporary private client demonstrated private DNS, HTTPS, authenticated Blob List and denied write; Network Watcher corroborated the intended workload NSG decisions. The custom Blob logging audit identified missing diagnostics and became compliant after remediation; central `StorageBlobLogs` ingestion and a scoped KQL denied-write detection were verified. Group-based Corp Reader and workspace-scoped SOC Log Analytics Data Reader access (including post-membership-removal portal denial) were demonstrated. All six Terraform roots pass local format and validate checks. Hosted CI execution, scanner findings review, deployment/state permission boundaries, repeat VM/residual disk cleanup confirmation and remaining configuration evidence are pending. Azure Firewall, paid Defender workload protection and Sentinel are optional extensions, not enabled. See the [evidence register](evidence/README.md) and [roadmap](docs/roadmap.md) for verification scope and limitations.

## References

- [Microsoft CAF – Azure landing zone design areas](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/landing-zone/design-areas)
- [Microsoft CAF – management groups](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/landing-zone/design-area/resource-org-management-groups)
- [Microsoft CAF – subscription considerations](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/landing-zone/design-area/resource-org-subscriptions)
- [Azure Verified Modules for platform landing zones](https://learn.microsoft.com/en-us/azure/architecture/landing-zones/terraform/landing-zone-terraform)
- [AzureRM backend](https://developer.hashicorp.com/terraform/language/backend/azurerm)
