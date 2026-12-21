# Azure Architecture Pack

**Snapshot:** 2026-12-21 | Enterprise-inspired Azure lab | West Europe.

The six views use Azure service icons, subscription and network boundaries,
consistent status colours, and evidence references. They are intentionally
separate views of the same platform, rather than one crowded diagram.

**Editable source:** Enterprise Azure Secure Landing Zone - Architecture Pack
(Lucidchart). The native document is the editable master; PNGs are static,
version-controlled exports. The owner retains the access-controlled master
link in ignored local `source.local.md`. The public-facing documentation uses
the repository PNGs and does not expose a private edit link. No public Lucid
sharing permission was created.

## Diagram index

| View | PNG export | Architecture / evidence |
|---|---|---|
| 01 – Platform overview | [Open](01-platform-overview.png) | [Architecture overview](../README.md); T-01, T-04–T-08, T-12–T-15, T-17 |
| 02 – Governance hierarchy | [Open](02-governance-hierarchy.png) | [Management groups](../management-groups.md); T-01–T-03, T-07, T-10–T-12, T-16 |
| 03 – Secure network and private PaaS | [Open](03-secure-network-private-paas.png) | [Network topology](../network-topology.md); T-04, T-06, T-12, T-14, T-17 |
| 04 – Central security monitoring | [Open](04-central-security-monitoring.png) | [Monitoring](../monitoring.md); T-05, T-12, T-13 |
| 05 – DevSecOps, OIDC and Terraform state | [Open](05-devsecops-oidc-state.png) | [State backend](../state-backend.md); T-08, T-14, T-15 |
| 06 – Enterprise target (design only) | [Open](06-enterprise-target.png) | [Deployment identity and state isolation design](../deployment-identity-and-state-design.md); ADR-0005, ADR-0006 |

![Platform overview](01-platform-overview.png)

## Reading the diagrams

- **Blue:** implemented/configured lab boundaries, logical relationships and flows.
- **Green:** verified outcomes or configuration with its evidence scope stated.
- **Red:** observed denied operation.
- **Grey:** external boundary, historical resource, or out-of-scope element.
- **Amber / dashed:** target architecture or limitation, not deployed.
- On view 03 the dashed green path denotes a historical runtime test; the temporary
  VM and its NIC were removed. The workload managed identity and private endpoint
  remain. The operator's subsequent live ARM readback passed all 21 combined
  T-06/T-14 Storage ACL and subnet/NSG configuration checks; the updated diagram
  links this evidence without implying a new runtime test.
- View 02's allowed-region rule applies to supported regional workload resources;
  it does not assert a tenant-wide regional restriction. The Public IP policy
  targets standalone public IP resources; the project-tag rule targets resource
  groups and excludes only the exact Corp service-managed NetworkWatcherRG.
- View 05 separates credential-free static checks from the read-only OIDC workflow
  and the operator's remote-state access. The OIDC Reader has no backend role;
  state access denial was not separately exercised.
- View 06 is an enterprise **design**, not a validated deployment. Private runners,
  isolated state containers, separate deployment identities and gated apply are
  intentionally not present in the lab.

The [enterprise extensions review](../enterprise-extensions-review.md) separately
assesses inspected egress, subscription vending and multi-region resilience;
those are not implemented lab components.

The private Sandbox is represented only by its placement in the hierarchy. No
private Sandbox resources or personal identifiers are included. Azure Firewall,
Microsoft Sentinel and paid Defender workload protection are not deployed.

## Review and maintenance

The diagrams were reconciled with the tracked Terraform configuration, architecture
documents, ADRs and [evidence register](../../../evidence/README.md). Read the
[security control matrix](../../security-control-matrix.md) for individual control
status and verification limitations. These static views do not assert that every
configured control has been independently exercised. T-17 budget configuration
readback was reported by the operator; all four budgets passed the separate
[read-only verification](../../../evidence/T-17-cost-governance/01-budget-verification.txt).
The December-to-date [cost summary](../../../evidence/T-17-cost-governance/02-cost-analysis-summary.txt) records only the four project subscription rows; final charges and alert delivery remain unverified.

The second architecture review compared hierarchy, policy scopes, subnet
prefixes/NSGs, DNS links, storage controls and role scopes, diagnostic routing,
CI jobs, OIDC configuration and state boundaries with the tracked source and
existing evidence. Views 02 and 05 were refined to distinguish supported
regional resource policy from a universal restriction and absence of an OIDC
backend role grant from runtime state-access denial. The updated PNGs were
visually inspected. On 2026-12-21 the operator supplied the
[live configuration transcript](../../../evidence/T-06-network-segmentation/11-corp-security-configuration.txt)
with 21/21 successful checks. View 03 was updated and visually inspected again.
This confirms the tested ARM configuration; no additional runtime enforcement,
effective-route or role-assignment test was performed.

When architecture changes, update the Lucid master, compare the diagram against
Terraform and the evidence register, export the affected PNGs, and visually inspect
them before committing. Keep tenant, subscription, user and client IDs, email
addresses, actual state and raw outputs out of the diagrams.
