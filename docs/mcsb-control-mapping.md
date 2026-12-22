# Microsoft Cloud Security Benchmark (MCSB) - Lab Control Mapping

**Reference version:** Microsoft Cloud Security Benchmark v1 (MCSB v1, not the
legacy Azure Security Benchmark v1).

**Assessment date:** 2026-12-21.

**Scope:** Four dedicated project subscriptions; one Microsoft Entra tenant as
an identity boundary; representative private Blob workload, Terraform state,
GitHub validation-only CI, scoped OIDC proof, and central monitoring. The
private Sandbox appears in hierarchy evidence only and is outside assessment.

## Assessment approach

Microsoft documents [MCSB v2 as preview](https://learn.microsoft.com/en-us/security/benchmark/azure/overview)
and maintains [MCSB v1 control and service-baseline guidance](https://learn.microsoft.com/en-us/security/benchmark/azure/overview-mcsb-v1).
The project deliberately pins the v1 framework for a reproducible mapping;
adopting v2 is a future versioned reassessment, not an assertion that v1 is
the latest available guidance. This selected-control mapping is authored for
the fictional lab scenario, not an Azure Policy initiative deployment, a
Defender for Cloud compliance report, or certification against MCSB, ISO 27001,
NIST or PCI DSS. Microsoft also
[explains the limits of policy-based compliance mappings](https://learn.microsoft.com/en-us/azure/governance/policy/samples/azure-security-benchmark).

Traceability chain: business/security requirement → local control → test
result → sanitised evidence → relevant MCSB objective → residual risk.
Refer to the [requirements](requirements.md), [local control matrix](security-control-matrix.md),
[evidence register](../evidence/README.md) and
[risk register](architecture/threat-and-risk-register.md).

The assessment status refers to the **mapped lab capability**, not an entire
MCSB control across all systems:

- **Verified (scope):** evidence demonstrates the stated lab configuration
  or behaviour; accompanying limits still apply.
- **Partial:** some applicable capability is implemented or reviewed, but
  material coverage, operating process or independent testing is missing.
- **Gap / deferred:** the corresponding capability is not implemented or
  tested. A documented target or deliberate cost decision is not evidence of
  implementation.
- **Conditional:** applicability depends on business/regulatory requirements
  not established for this fictional scenario. No universal exemption is claimed.

Where an authenticated operator supplied live output, the record identifies
that provenance; independently reviewed screenshots and historical runtime
tests remain distinct. No completeness percentage, Secure Score, or enterprise
compliance score is calculated from this selected mapping.

## Selected v1 controls

The linked MCSB IDs resolve to the official v1 domain guidance. Control
objectives below are abbreviated in project-specific language; the Microsoft
reference remains authoritative. Local `BR-xx` business requirements and
MCSB `BR-x` backup controls are distinct namespaces.

### Network, identity and privileged access

| MCSB v1 objective | Local controls | Lab implementation / actual evidence | Assessment | Remaining coverage / owner |
|---|---|---|---|---|
| [NS-1](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-network-security#ns-1-establish-network-segmentation-boundaries) - network segmentation | CTRL-01, CTRL-06 | Hub/spoke VNets, dedicated workload/endpoint subnets, deny-by-default workload rules; [T-06](../evidence/T-06-network-segmentation/README.md), [21-check readback](../evidence/T-06-network-segmentation/11-corp-security-configuration.txt) | Verified (scope) | Actual HTTPS success/port-80 timeout and workload NSG rule attribution; endpoint rule configuration confirmed, broader routes/lateral and endpoint runtime enforcement not exercised. Connectivity |
| [NS-2](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-network-security#ns-2-secure-cloud-native-services-with-network-controls) - private PaaS access | CTRL-02, CTRL-04, CTRL-06 | Corp Blob Private Link/DNS, public access disabled, restrictive workload ACL, Corp standalone Public IP deny; [T-04](../evidence/T-04-private-paas-access/README.md), [T-10](../evidence/T-10-extended-storage-baseline/README.md), [T-11](../evidence/T-11-corp-governance-guardrails/README.md), [T-14](../evidence/T-14-devsecops-ci/README.md) | Partial | Corp path tested; external denial used differing identity. State backend intentionally IP-restricted public endpoint, not Private Link. Connectivity / workload / platform |
| [NS-3](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-network-security#ns-3-deploy-firewall-at-the-edge-of-enterprise-network) - perimeter inspection | CTRL-06 | [Enterprise extensions review](architecture/enterprise-extensions-review.md) | Gap / deferred | No Azure Firewall, UDR-based inspection or firewall rule/log tests; retain constrained private client pattern. Connectivity |
| [NS-10](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-network-security#ns-10-ensure-domain-name-system-dns-security) - DNS protection | CTRL-04, CTRL-06 | Shared Blob Private DNS zone linked to VNets; historical private DNS resolution verified in [T-04](../evidence/T-04-private-paas-access/README.md) | Partial | No comprehensive DNS attack detection, resolver or public/dangling-record review. Connectivity |
| [IM-1](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-identity-management#im-1-use-centralized-identity-and-authentication-system) - central identity | CTRL-03, CTRL-08 | Entra groups, backend Entra authentication, workload OAuth with shared keys disabled and scoped OIDC login; [T-03](../evidence/T-03-group-based-rbac/README.md), [T-04](../evidence/T-04-private-paas-access/README.md), [T-08](../evidence/T-08-terraform-governance-adoption/README.md), [T-15](../evidence/T-15-github-oidc/README.md) | Verified (scope) | Selected ARM/Blob access only; no enterprise-wide authentication inventory or tenant-wide configuration assertion. Identity |
| [IM-3](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-identity-management#im-3-manage-application-identities-securely-and-automatically) - workload identity | CTRL-03, CTRL-08 | Dedicated user-assigned managed identity with container role; no stored workload key; separate federated Reader identity; [T-04](../evidence/T-04-private-paas-access/README.md), [T-15](../evidence/T-15-github-oidc/README.md) | Verified (scope) | Workload list/write denial and scoped OIDC ARM access tested, not all service identities or deployment/state authorisation. Identity / platform |
| [PA-1](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-privileged-access#pa-1-separate-and-limit-highly-privilegedadministrative-users) - limit administrative exposure | CTRL-03 | Privileged-access baseline identified tenant-root UAA and overlapping Owner grants; [T-16](../evidence/T-16-privileged-access-review/README.md) | Gap / deferred | Owner expressly retained the lab operator grants. No privilege reduction or separate administrative principal verified; R-01. Identity / lab owner |
| [PA-2](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-privileged-access#pa-2-avoid-standing-access-for-user-accounts-and-permissions) - just-in-time privilege | CTRL-03 | PIM/JIT prerequisites reviewed in [T-16](../evidence/T-16-privileged-access-review/README.md) | Gap / deferred | Standing privileges remain; PIM licensing, activation, expiry and recovery procedures not implemented or exercised. Identity |
| [PA-4](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-privileged-access#pa-4-review-and-reconcile-user-access-regularly) - entitlement review | CTRL-03 | One-time role inventory and SOC access-removal test; [T-16](../evidence/T-16-privileged-access-review/README.md), [T-13](../evidence/T-13-security-workspace-rbac/README.md) | Partial | No recurring access-review cycle or complete effective-privilege/PIM review; no operator revocation. Identity |
| [PA-7](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-privileged-access#pa-7-follow-just-enough-administration-least-privilege-principle) - scope RBAC | CTRL-03, CTRL-08 | Corp group Reader; Blob Data Reader limited to container; SOC workspace Data Reader; OIDC Reader limited to Corp RG; [T-03](../evidence/T-03-group-based-rbac/README.md), [T-04](../evidence/T-04-private-paas-access/README.md), [T-13](../evidence/T-13-security-workspace-rbac/README.md), [T-15](../evidence/T-15-github-oidc/README.md) | Partial | Delegated cases verified; main operator retains elevated roles and independent CI deployer/state boundaries not deployed. Identity / platform |

### Data protection, asset governance and security monitoring

| MCSB v1 objective | Local controls | Lab implementation / actual evidence | Assessment | Remaining coverage / owner |
|---|---|---|---|---|
| [DP-3](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-data-protection#dp-3-encrypt-sensitive-data-in-transit) - encrypted transport | CTRL-02, CTRL-04, CTRL-08 | Secure transfer/TLS 1.2 for state and workload; HTTPS private path observed; [T-04](../evidence/T-04-private-paas-access/README.md), [T-08](../evidence/T-08-terraform-governance-adoption/README.md), [T-14 ARM readback](../evidence/T-06-network-segmentation/11-corp-security-configuration.txt) | Verified (scope) | Storage controls only, no comprehensive protocol/endpoint inventory or protocol-downgrade suite. Workload / platform |
| [DP-4](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-data-protection#dp-4-enable-data-at-rest-encryption-by-default) - default storage encryption | CTRL-04, CTRL-08 | Azure Storage service encryption with Microsoft-managed keys as documented in [ADR-0006](decisions/0006-iac-security-gate.md); scanner findings concern optional CMK and infrastructure encryption, not absence of service encryption. | Partial | No separate live encryption-property readback in the 21-check script and no independent encryption test. Workload / platform |
| [DP-5](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-data-protection#dp-5-use-customer-managed-key-option-in-data-at-rest-encryption-when-required) - customer key control where required | CTRL-04, CTRL-08 | [ADR-0006](decisions/0006-iac-security-gate.md) documents deferred CMK | Conditional | No CMK use-case requirement or key lifecycle/availability design approved. Do not mark encrypted storage as unencrypted simply because service-managed keys are used; reassess for enterprise data classification. Data owner / security |
| [AM-1](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-asset-management#am-1-track-asset-inventory-and-their-risks) - asset inventory and risk visibility | CTRL-01, CTRL-02, CTRL-05; local BR-05 | Organised subscriptions and RGs; required project tag on Corp RG; live visible asset inventory and Defender recommendation export; [T-01](../evidence/T-01-management-group-hierarchy/README.md), [T-05](../evidence/T-05-centralised-monitoring/README.md), [T-11](../evidence/T-11-corp-governance-guardrails/README.md), [T-17](../evidence/T-17-cost-governance/README.md) | Partial | Point-in-time inventory only, not continuous enterprise-wide risk/asset inventory; cost budgets supplement governance, not this security control's proof by themselves. Platform / security |
| [AM-2](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-asset-management#am-2-use-only-approved-services) - service provisioning guardrails | CTRL-02, CTRL-07 | Corporate standalone Public IP deny, permitted regional deployment and denied disallowed regional deployment, storage settings baseline; [T-07](../evidence/T-07-allowed-locations/README.md), [T-10](../evidence/T-10-extended-storage-baseline/README.md), [T-11](../evidence/T-11-corp-governance-guardrails/README.md) | Partial | Neither a comprehensive approved-services allowlist nor a universal region restriction; risk R-06. Governance |
| [LT-1](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-logging-threat-detection#lt-1-enable-threat-detection-capabilities) - threat detection | CTRL-05 | Manual KQL matched a denied OAuth PutBlob event; recommendation export observed; [T-05](../evidence/T-05-centralised-monitoring/README.md), [T-12](../evidence/T-12-blob-security-logging/README.md) | Partial | Recommendations are not detected threats. No automated scheduled security alerts, Sentinel or paid Defender workload protection; no incident response drill. SOC |
| [LT-3](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-logging-threat-detection#lt-3-enable-logging-for-security-investigation) - audit telemetry | CTRL-05 | Four subscription Activity Logs, Corp security recommendations and StorageBlobLogs verified through distinct log paths; [T-05](../evidence/T-05-centralised-monitoring/README.md), [T-12](../evidence/T-12-blob-security-logging/README.md) | Partial | Selected control/data-plane sources only. State Blob data-plane diagnostics, full Entra/guest/network/app telemetry not tested. SOC / platform |
| [LT-5](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-logging-threat-detection#lt-5-centralize-security-log-management-and-analysis) - central analysis | CTRL-05, CTRL-03 | Dedicated management/security workspaces, ingested records, KQL and scoped SOC access with removal test; [T-05](../evidence/T-05-centralised-monitoring/README.md), [T-12](../evidence/T-12-blob-security-logging/README.md), [T-13](../evidence/T-13-security-workspace-rbac/README.md) | Partial | Verified central collection and manual analysis, not a fully operating SIEM, incident-response or log ownership programme. SOC |
| [LT-6](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-logging-threat-detection#lt-6-configure-log-storage-retention) - log retention | CTRL-05 | Lab workspace retention configured in IaC, see [monitoring design](architecture/monitoring.md) and [T-05](../evidence/T-05-centralised-monitoring/README.md) | Partial | Retention suitability for business/legal needs and retention/retrieval tests not established; no archive compliance claim. SOC / governance |

### Posture management, DevOps, recovery and governance strategy

| MCSB v1 objective | Local controls | Lab implementation / actual evidence | Assessment | Remaining coverage / owner |
|---|---|---|---|---|
| [PV-1](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-posture-vulnerability-management#pv-1-define-and-establish-secure-configurations) - configuration standards | CTRL-02, CTRL-04, CTRL-06, CTRL-07, CTRL-08 | Terraform, scoped policy baseline and staged rollout; [T-02](../evidence/T-02-storage-security-baseline/README.md), [T-10](../evidence/T-10-extended-storage-baseline/README.md), [T-11](../evidence/T-11-corp-governance-guardrails/README.md), [T-14](../evidence/T-14-devsecops-ci/README.md) | Verified (scope) | Selected resource/guardrail baseline only; no claim that every Azure service baseline is covered. Governance / platform |
| [PV-2](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-posture-vulnerability-management#pv-2-audit-and-enforce-secure-configurations) - detect and enforce exceptions | CTRL-02, CTRL-07, CTRL-08 | Audit/deny canaries, diagnostics audit/remediation, negative IaC regression and live ARM readback; [T-07](../evidence/T-07-allowed-locations/README.md), [T-10](../evidence/T-10-extended-storage-baseline/README.md), [T-11](../evidence/T-11-corp-governance-guardrails/README.md), [T-12](../evidence/T-12-blob-security-logging/README.md), [T-14](../evidence/T-14-devsecops-ci/README.md) | Verified (scope) | Only named policies and gate rules tested; continuous drift alerting and complete policy estate monitoring not implemented. Governance / platform |
| [DS-1](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-devops-security#ds-1-conduct-threat-modeling) - threat analysis | CTRL-09 | [Threat and risk register](architecture/threat-and-risk-register.md), requirements and architecture trust boundaries | Partial | Project threat scenarios recorded; not a full systematic production threat-model exercise covering every component and attack path. Security architecture |
| [DS-3](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-devops-security#ds-3-secure-devops-infrastructure) - pipeline and repository protection | CTRL-08, CTRL-03 | Restricted workflow permissions, pinned action/tool versions, no Azure credentials in static CI, scoped OIDC proof; protected state account and active default-branch PR/required-check rules verified; [T-08](../evidence/T-08-terraform-governance-adoption/README.md), [T-14](../evidence/T-14-devsecops-ci/README.md), [T-15](../evidence/T-15-github-oidc/README.md) | Partial | Independent reviewer/deployment approval, independent deployer identities, state isolation and private runner remain unverified or design-only. Platform |
| [DS-4](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-devops-security#ds-4-integrate-static-application-security-testing-into-devops-pipeline) - static security checks | CTRL-08 | Six-root fmt/validate, TFLint, Trivy IaC and filesystem secrets, blocking HIGH/CRITICAL gate verified by negative canary; [T-14](../evidence/T-14-devsecops-ci/README.md) | Verified (scope) | IaC static security only, not full application-code SAST/DAST or protected-branch merge enforcement; eight advisory findings and two time-limited exceptions retained. Platform / security |
| [DS-6](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-devops-security#ds-6-enforce-security-of-workload-throughout-devops-lifecycle) - lifecycle security | CTRL-02, CTRL-03, CTRL-08 | Reviewed Terraform plans, policy enforcement, static gate and read-only federated test; [T-08](../evidence/T-08-terraform-governance-adoption/README.md), [T-10](../evidence/T-10-extended-storage-baseline/README.md), [T-14](../evidence/T-14-devsecops-ci/README.md), [T-15](../evidence/T-15-github-oidc/README.md) | Partial | Local operator applies; no automated production deployment gate, workload artifact supply-chain or runtime vulnerability assessment coverage established. Platform / workload |
| [BR-1](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-backup-recovery#br-1-ensure-regular-automated-backups) - recovery copies | CTRL-08 | State Blob versioning and seven-day Blob/container soft-delete configurations reviewed; [T-08](../evidence/T-08-terraform-governance-adoption/README.md), [state architecture](architecture/state-backend.md) | Partial | Native recovery features only, not isolated immutable backups or regional disaster recovery; data retention and RPO/RTO requirements not established. Platform |
| [BR-4](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-backup-recovery#br-4-regularly-test-backup) - restore testing | CTRL-08 | [Enterprise recovery target](architecture/enterprise-extensions-review.md) | Gap / deferred | No independent restore/failover exercise or measured RPO/RTO. Never experiment on active state. Platform / workload |
| [GS-1](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-governance-strategy#gs-1-align-organization-roles-responsibilities-and-accountabilities) - security ownership | CTRL-01, CTRL-09 | [Architecture](architecture/README.md), [operating responsibilities](architecture/enterprise-extensions-review.md#ownership-and-next-review), [policy lifecycle](architecture/policy-lifecycle.md), [evidence register](../evidence/README.md) | Partial | Roles are proposed responsibilities of a fictional enterprise; one actual operator and no formal organisational accountability audit. Governance |
| [GS-2](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-governance-strategy#gs-2-define-and-implement-enterprise-segmentationseparation-of-duties-strategy) - separation of duties and resource scopes | CTRL-01, CTRL-03, CTRL-06, CTRL-09 | Management group/subscription separation, segmented network, delegated workload/SOC/Reader access; [T-01](../evidence/T-01-management-group-hierarchy/README.md), [T-03](../evidence/T-03-group-based-rbac/README.md), [T-06](../evidence/T-06-network-segmentation/README.md), [T-13](../evidence/T-13-security-workspace-rbac/README.md), [T-16](../evidence/T-16-privileged-access-review/README.md) | Partial | Resource and delegated role boundaries verified; standing operator privileges and actual separation of administration are not remediated. Governance / identity |

## Out-of-scope and follow-up

- **Incident Response (IR):** no complete incident-handling workflow or exercise.
  Manual denied-write detection is not response automation.
- **Endpoint Security (ES):** no standing endpoint workload; the temporary
  client is removed. Endpoint protection is not assessed; deployment of future
  compute triggers a separate review.
- **Other v1 controls:** not assessed by this selected mapping. This does not
  establish that they are inapplicable or satisfied. Future enterprise projects
  would expand data classification, vulnerability management, tenant identity
  protection, incident response, DNS/network monitoring and recovery coverage
  based on their business requirements.
- **Budget governance:** [T-17](../evidence/T-17-cost-governance/README.md) supports
  local BR-05 and ownership/accountability. Four separate budget configurations
  (EUR 25 nominal sum), alert thresholds and inventory were verified; alert
  delivery and actual expenditure were not. No MCSB compliance credit is awarded
  simply for an Azure budget.

## Review cadence

Record a new dated version when MCSB changes, the lab scope changes, a control
is re-tested, an exception expires, or an enterprise extension is approved.
For each change, reconcile the code, observed evidence, limitations and risk
record. Review scoped scanner exceptions by their documented expiry
2027-01-21. The mapping is a technical assurance artefact, not a substitute for
a formal assessment, audit or authorised risk acceptance. Keep application,
tenant and subscription identifiers out of published evidence.
