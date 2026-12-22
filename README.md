# Enterprise Azure Secure Landing Zone

[![Terraform CI](https://github.com/kaan-zarifoglu/enterprise-azure-secure-landing-zone/actions/workflows/terraform-ci.yml/badge.svg?branch=main)](https://github.com/kaan-zarifoglu/enterprise-azure-secure-landing-zone/actions/workflows/terraform-ci.yml)

**Azure · Terraform · Zero Trust · IAM · Governance · Security Monitoring · DevSecOps**

> Independent Cloud Security Engineering portfolio | Implemented and tested Azure lab | Architecture snapshot: 21 December 2026 | Not production infrastructure.

## Executive summary

A fictional mid-sized organisation is migrating internal business applications to Azure. It needs a reusable cloud foundation with centrally governed subscriptions, private workload connectivity, narrowly delegated access, centralised security telemetry and traceable security evidence.

This project implements an enterprise-inspired Azure landing zone with Terraform and demonstrates the controls through scoped positive and negative tests rather than architecture alone. The goal is to show how security requirements translate into configuration, operating responsibilities, evidence and residual risk.

## At a glance

| Portfolio result | Demonstrated scope |
|---|---|
| 4 project subscriptions | Connectivity, Management, Security and Corp workload; separate private Sandbox excluded |
| 6 Terraform roots | Bootstrap plus five operational stacks with distinct state keys; all six validated in hosted CI |
| 21/21 configuration checks | Operator-provided live ARM readback of workload Storage ACLs and both subnet NSGs |
| 11 hosted CI jobs passed | Terraform format/validate, lint, secret detection, advisory scanning and enforced HIGH/CRITICAL IaC gate |
| Protected default branch | Pull requests and ten required CI checks; active ruleset, no bypass actors; independent reviewer approval not required in the solo lab |
| Scoped OIDC federation | Azure-credential-free static CI separated from a manual, read-only federated Azure workflow; adjacent RG access denied |
| 29 selected MCSB v1 controls | Evidence-linked benchmark mapping with explicit partial coverage and gaps; not a compliance score |
| 4/4 budget checks | EUR 25 nominal combined monthly notification thresholds; no hard spending cap |

## Architecture

![Enterprise Azure Secure Landing Zone platform overview](docs/architecture/diagrams/01-platform-overview.png)

The [six-view architecture pack](docs/architecture/diagrams/README.md) provides the overall layout, trust boundaries, data flows, observed tests and a separate enterprise design target.

| View | What it explains |
|---|---|
| [01 Platform overview](docs/architecture/diagrams/01-platform-overview.png) | Four dedicated subscription boundaries, hub/workload and central services |
| [02 Governance hierarchy](docs/architecture/diagrams/02-governance-hierarchy.png) | Management-group inheritance, subscription associations, policy and RBAC scope |
| [03 Secure network and private PaaS](docs/architecture/diagrams/03-secure-network-private-paas.png) | Hub-and-spoke, subnet NSGs, Private DNS, private Blob endpoint and workload identity |
| [04 Central security monitoring](docs/architecture/diagrams/04-central-security-monitoring.png) | Activity Logs, Defender recommendation export, StorageBlobLogs and scoped SOC access |
| [05 DevSecOps, OIDC and Terraform state](docs/architecture/diagrams/05-devsecops-oidc-state.png) | Static CI, scoped federated Reader and current remote-state boundary |
| [06 Enterprise target](docs/architecture/diagrams/06-enterprise-target.png) | Design only: private runner, separated deployment identities and isolated state containers |

### Subscription boundaries

| Subscription | Responsibility |
|---|---|
| `sub-platform-connectivity` | Hub VNet, shared Private DNS |
| `sub-platform-management` | Operational monitoring, restricted Terraform state storage |
| `sub-platform-security` | Dedicated security monitoring workspace and posture telemetry |
| `sub-workload-corp-prod` | Simulated internal workload, isolated spoke, private Blob Storage and managed identities |
| `sandbox-dev` | Existing private subscription, hierarchy placement only; outside the project operational scope |

The lab uses West Europe. The private Sandbox is not a project deployment, evidence collection, cost or cleanup target.

## Implemented security controls and evidence

| Capability | Implemented and verified for the stated scope | Selected evidence |
|---|---|---|
| Resource governance | Management-group hierarchy and scoped policy guardrails; allowed/denied regional, Storage, tag and standalone Public IP deployments | [T-01](evidence/T-01-management-group-hierarchy/README.md), [T-07](evidence/T-07-allowed-locations/README.md), [T-10](evidence/T-10-extended-storage-baseline/README.md), [T-11](evidence/T-11-corp-governance-guardrails/README.md) |
| Identity and least privilege | Group-based Corp Reader, container-scoped Storage Blob Data Reader and workspace-scoped SOC access; managed identity Blob list succeeded and write was denied | [T-03](evidence/T-03-group-based-rbac/README.md), [T-04](evidence/T-04-private-paas-access/README.md), [T-13](evidence/T-13-security-workspace-rbac/README.md) |
| Private workload and segmentation | Connected peering, isolated subnet NSGs, Private DNS and Blob Private Link; HTTPS succeeded and TCP/80 timed out; Network Watcher corroborated the workload rule decisions | [T-04](evidence/T-04-private-paas-access/README.md), [T-06](evidence/T-06-network-segmentation/README.md), [21-check transcript](evidence/T-06-network-segmentation/11-corp-security-configuration.txt) |
| Security telemetry and detection | Four Activity Log sources, 28 observed Defender recommendation records, Blob data-plane logs containing observed OAuth list/write-denial events, manual KQL detection and SOC workspace RBAC | [T-05](evidence/T-05-centralised-monitoring/README.md), [T-12](evidence/T-12-blob-security-logging/README.md), [T-13](evidence/T-13-security-workspace-rbac/README.md) |
| Secure IaC and state | Entra-authenticated state, private container, default-deny network rules with approved operator IP, TLS 1.2, separate state keys, versioning and soft delete | [T-08](evidence/T-08-terraform-governance-adoption/README.md), [State architecture](docs/architecture/state-backend.md) |
| DevSecOps and federation | Azure-credential-free Terraform CI, pinned dependencies/actions, TFLint, Trivy IaC/secret scanning, negative gate fixture; main/environment-scoped read-only federation and authorisation-specific adjacent-group denial | [T-14](evidence/T-14-devsecops-ci/README.md), [T-15](evidence/T-15-github-oidc/README.md) |
| Assurance and cost governance | Requirement/control/test traceability, risk review, MCSB mapping, resource residue inventory and read-only budget verification | [T-09](evidence/T-09-assurance-review/README.md), [T-16](evidence/T-16-privileged-access-review/README.md), [T-17](evidence/T-17-cost-governance/README.md) |

The [security control matrix](docs/security-control-matrix.md) and [evidence register](evidence/README.md) distinguish configuration readback, runtime tests, operator-provided evidence, partial results and design-only extensions. A successful scoped test is not a claim of comprehensive enterprise enforcement.

## Engineering assurance

| Engineering artefact | Purpose |
|---|---|
| [Business and security requirements](docs/requirements.md) | Fictional business context and measurable acceptance criteria |
| [Architecture decision records](docs/decisions/README.md) | Decisions, trade-offs and operational constraints |
| [MCSB v1 control mapping](docs/mcsb-control-mapping.md) | Selected benchmark objectives, actual evidence, remaining gaps and ownership; no certification claim |
| [Threat and residual risk register](docs/architecture/threat-and-risk-register.md) | Qualitative residual risks and proposed treatments |
| [Policy lifecycle](docs/architecture/policy-lifecycle.md) | Staged enforcement and exception governance |
| [Enterprise extension review](docs/architecture/enterprise-extensions-review.md) | Design and cost prerequisites for Firewall, subscription vending and resilience |

### Scope limitations and future enterprise development

- The main lab operator retains explicitly documented standing elevated and overlapping administrative roles; delegated RBAC tests do not establish operator least privilege. PIM, Conditional Access and independent operational identities remain future work.
- Separate remote state keys share one container and operator role. The current backend is public-endpoint/IP-restricted, not Private Link. The read-only GitHub identity is not authorised for backend operations or deployment.
- An active default-branch ruleset requires pull requests and ten successful CI checks ([T-14 repository protection verification](evidence/T-14-devsecops-ci/README.md)). Independent reviewer approval is not required in this solo lab. Automated deployment approvals, private runners and identity-level state isolation remain unverified. Eight Medium/Low advisory findings and two time-limited exceptions are documented in [ADR-0006](docs/decisions/0006-iac-security-gate.md).
- Central log queries and scoped manual detection are verified; paid Defender workload protection, Microsoft Sentinel, automated scheduled security alerts and state data-plane logging are not implemented. No full SOC incident response exercise is claimed.
- No Azure Firewall, cross-region resilience or subscription vending service is deployed. Native storage recovery settings are configured, but RPO/RTO and restore/failover were not tested.

These are explicit lab trade-offs, not production recommendations. See the [enterprise target architecture](docs/architecture/diagrams/06-enterprise-target.png) and the [risk register](docs/architecture/threat-and-risk-register.md).

## Repository layout

| Directory | Contents |
|---|---|
| [docs](docs/) | Requirements, architecture, decisions, control mapping, risks and runbook |
| [terraform](terraform/) | Bootstrap and five operational roots, typed inputs and provider lock files |
| [tests](tests/) | Security validation plan and scanner-only negative fixture |
| [evidence](evidence/) | Dated test records, sanitised transcripts and screenshots |
| [scripts](scripts/) | Validation, read-only configuration/inventory checks and scoped canaries |
| [.github/workflows](.github/workflows/) | Validation-only Terraform CI and separate read-only OIDC proof |

## Review and validation

Reviewers can inspect the code, diagrams and evidence without deploying resources. Use a clean checkout with Terraform 1.14.5 and the locked provider versions to reproduce backend-disabled configuration checks:

```powershell
terraform fmt -check -recursive terraform
./scripts/Test-Terraform.ps1
```

The default validation script may initialise/download providers but does not deploy resources. Live tests, Terraform apply, governance imports, budgets and cleanup require an authorised Azure subscription, scoped inputs, reviewed plans and cost approval. Never apply the synthetic negative scanner fixture. See the [deployment and cleanup guide](docs/deployment-and-cleanup.md) and [security validation plan](tests/README.md).

## Cost and lifecycle

A temporary validation client was removed; the four-project inventory found no named validation VM/NIC or managed disk residues, and the remaining Corp NIC was mapped to its private endpoint. On 21 December 2026, the displayed project subscription costs totalled approximately EUR 0.31 from rounded December-to-date rows. This is a point-in-time operator-provided snapshot, not a future price, billing guarantee or full-month invoice.

Separate monthly budget alerts sum nominally to EUR 25, with actual 50%, 80% and 100% notification thresholds verified. Budgets do not cap Azure spend and notification delivery was not tested. See [T-17 cost governance](evidence/T-17-cost-governance/README.md). No optional paid enterprise extension was deployed.

## References and licence

- [Microsoft Cloud Adoption Framework - landing zone design areas](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/landing-zone/design-areas)
- [Azure Landing Zone management groups](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/landing-zone/design-area/resource-org-management-groups)
- [Microsoft Cloud Security Benchmark](https://learn.microsoft.com/en-us/security/benchmark/)
- [Terraform AzureRM backend](https://developer.hashicorp.com/terraform/language/backend/azurerm)

Author-owned code and original documentation are licensed under the [MIT License](LICENSE), subject to the [third-party material notice](NOTICE.md). See [Security and Responsible Use](SECURITY.md). This portfolio is an independent lab and is not endorsed or certified by Microsoft, GitHub or HashiCorp.
