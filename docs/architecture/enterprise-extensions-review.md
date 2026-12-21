# Enterprise Extensions Review

**Review date:** 2026-12-21

**Status:** Design reviewed; extensions not deployed, cost-approved or runtime verified.

**Scope:** Four dedicated project subscriptions. Private Sandbox resources are excluded.

## Context and decision

The lab demonstrates governance, isolated subscription ownership, private workload
connectivity, scoped identities, telemetry and static CI. It is not a production
availability or security certification. BR-01, BR-02, BR-03, BR-04 and BR-05 favour
repeatability and auditable controls over deploying every reference architecture
component. The owner approved four monthly alert budgets with a nominal combined
EUR 25 threshold (T-17), not a hard cap or authorisation for additional services.
Retain the implemented architecture. Prioritise extensions only where a documented
business requirement warrants the operational complexity, permission and cost.

| Extension | Business driver | Candidate design | Decision for this lab |
|---|---|---|---|
| Centrally inspected egress | SEC-06: enforce approved external destinations and, when needed, inspect inter-spoke flows | Azure Firewall in Connectivity, Firewall Policy, explicit routing and diagnostic logs | Defer; current isolated client does not require general Internet egress. No inspection claim. |
| Subscription vending | BR-01 / BR-02: consistent onboarding at scale with delegated workload ownership | Approved request, automated subscription onboarding and scoped baseline deployment | Design only; current subscriptions are already placed under the hierarchy. No creation workflow, billing permissions or new subscriptions. |
| Multi-region resilience | BR-05 / SEC-08: recover workloads and IaC from a regional outage | Business-approved recovery objectives, suitable storage redundancy, repeatable regional landing zones and recovery tests | Defer; no agreed production recovery objectives or regional redundancy in this lab. |

## 1. Centrally inspected egress (CTRL-06)

The hub has an empty shared-services subnet; the Corp spoke has private Blob
connectivity and a narrowly scoped workload NSG. Peering is not a firewall. Do
not add an Internet allow rule or default route merely to demonstrate a product.

If a future application requires externally inspected connectivity:

- Place Azure Firewall in the Connectivity subscription and a dedicated
  `AzureFirewallSubnet` (the current design reserves 10.10.0.0/26).
  Select Standard or another SKU only after validating required features,
  throughput and price; Premium inspection is not a default requirement.
- Use a separately owned Firewall Policy with deny-by-default rules and approved
  destinations. Keep Corp's public-IP deny assignment; any required platform
  public IP belongs to the reviewed Connectivity scope.
- Scope user-defined routes to the source workload subnets and intended
  destinations; a default route alone does not establish inspection of more
  specific peering or Private Endpoint routes. Preserve the existing direct
  private Blob path unless a separate private-endpoint inspection design is
  approved. Enable forwarded traffic only where the reviewed path requires it;
  adapt the workload NSG's current outbound allowlist narrowly. Validate effective
  routes, DNS, asymmetric routing and return paths rather than assuming inspection.
- Send appropriate firewall logs to the approved security destination; define
  retention, ownership, incident triage and health monitoring first.
- Acceptance: approved destination succeeds, deliberately blocked destination
  fails and is attributable to a matching firewall rule/log; approved private
  Blob flow still succeeds; effective routes and failure/rollback behaviour
  are reviewed. Keep T-06 historical results separate from the new test.

**Cost gate:** Firewall deployment hours plus processed GB, applicable public IP,
DNS, network transfer and log ingestion/retention. Obtain a current regional
pricing estimate including intended lifetime and explicit owner approval.
No Firewall, route table, log stream or test compute was created.

## 2. Subscription vending (CTRL-01, CTRL-02, CTRL-03, CTRL-08)

Proposed product: internal/private Corp workload subscription. Request inputs:
workload and environment, business owner, support team, data classification,
criticality, approved regions, budget, address space, connectivity/egress and
required logging. The platform team validates naming, CIDR overlap, placement,
billing agreement/quotas and cost ownership before an authorised request is run.

Proposed flow:

1. Workload owner submits a request; platform governance, security and cost
   owner approve the selected product and exceptions.
2. Separately authorised subscription/billing automation creates or onboards
   the subscription; do not extend the existing read-only GitHub identity.
3. Assign the subscription to the approved Corp management group; verify
   inherited policies, required provider registrations and separate Entra
   group assignments. Create approved networking/private DNS links, diagnostic
   settings, project tags and a per-subscription budget by reviewed IaC.
4. Verify compliance, allowed and denied access, policy canaries, log ingestion,
   route isolation and repeat plan. Hand off to workload owner with recorded
   controls, budget recipient and operations responsibilities.
5. On retirement review data retention, managed-resource cleanup, policy
   exceptions and billing ownership before releasing subscription ownership.

The current governance association resource adopts existing subscriptions; it
does not perform subscription creation. A vending system needs separate
billing/ARM and resource deployment authorisation, idempotency, approval,
concurrency and loss-of-access recovery. No association, billing or identity
changes were performed. The private Sandbox must never be treated as a vending
target or example production workload.

**Cost gate:** onboarding automation is not permission to consume resources.
Estimate each product's resource, logging, connectivity and runner costs;
require workload funding before issuing it. A budget sends alerts rather than
preventing charges.

## 3. Multi-region resilience (CTRL-04, CTRL-05, CTRL-06, CTRL-08)

The regional lab uses West Europe and both existing storage accounts use LRS.
The state account has versioning and seven-day Blob/container soft-delete
settings; these help recover from supported deletion and overwrite events,
not regional outage. No recovery exercise establishes RPO or RTO.

Before selecting a production design, perform business impact analysis and
agree workload/state recovery point objective (data loss) and recovery time
objective (restoration duration), data residency, dependencies and recovery
ownership. Select zone-resilient resources where required and supported.
Evaluate ZRS for zone loss versus GRS/GZRS or other approved replication and
separately protected backups for regional loss; choose service-specific recovery
procedures, not an assumed automatic failover. Geo-replication is asynchronous;
RPO and RTO must be measured, not inferred from a redundancy label.

An approved secondary-region design must include policy changes narrowly
allowing the chosen region, non-overlapping addressing, separate network/hub
connectivity where required, private endpoint/DNS and workload identity
configuration, recovery-time log destinations and tested state recovery with
protected access. Avoid stretching the current West Europe policy without
review. Test restoration, endpoint resolution, authentication, failover/failback,
data integrity, logging continuity and post-recovery Terraform plan. Record
observed RPO/RTO and rollback. Use a disposable recovery target only with
approved scope, backup and cost; never experiment on the active state.

**Cost gate:** additional regional instances, storage replication, backup
retention, duplicate endpoints and networking, monitoring, data transfer and
recovery testing. Compare recovery objectives and recurring cost before any
resource change. No resilience upgrade or failover test was performed.

## Ownership and next review

| Role (proposed enterprise responsibility) | Accountability |
|---|---|
| Platform engineering | Subscription and network baseline, deployment identity boundary, reproducible IaC |
| Security / governance | Guardrails, exception approvals and security validation criteria |
| Workload owner | Application requirements, classification, RPO/RTO and remediation |
| FinOps / budget owner | Cost estimates, funding and alert review |
| SOC / operations | Telemetry, triage, incident and recovery readiness |

The lab is operated by one owner; these are proposed separation-of-duty roles,
not verified separate operators. Reassess upon a new business requirement,
architecture change, cost approval or before production handover. Record any
approved implementation and proof in a new reviewed plan and evidence record.

## Official references

- [CAF: Azure landing zone design principles](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/landing-zone/design-principles)
- [CAF: subscription vending](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/landing-zone/design-area/subscription-vending)
- [Azure Architecture Center: hub-spoke network topology](https://learn.microsoft.com/en-us/azure/architecture/reference-architectures/hybrid-networking/hub-spoke)
- [Azure Firewall SKU selection](https://learn.microsoft.com/en-us/azure/firewall/choose-firewall-sku)
- [Azure Firewall pricing](https://azure.microsoft.com/en-us/pricing/details/azure-firewall/)
- [Well-Architected Framework: regions and availability zones](https://learn.microsoft.com/en-us/azure/well-architected/resiliency/regions-availability-zones)
- [Azure Storage disaster recovery guidance](https://learn.microsoft.com/en-us/azure/storage/common/storage-disaster-recovery-guidance)
- [Azure pricing calculator](https://azure.microsoft.com/en-us/pricing/calculator/)
