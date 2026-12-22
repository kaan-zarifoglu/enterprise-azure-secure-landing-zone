# Threat and Residual Risk Register

**Status:** Reviewed lab risk scenarios and qualitative residual ratings,
2026-12-21; repository-control evidence updated 2026-12-22 without changing risk ratings. This is a technical assessment of a fictional scenario, not a
formal organisational risk acceptance or production readiness sign-off.

| Risk | Scenario | Related control | Residual consideration |
|---|---|---|---|
| R-01 | Excessive operator privileges permit unintended resource changes. | CTRL-03 | The T-08 and T-15 IAM evidence showed a tenant-level elevated-access warning; the T-15 screenshot reports one elevated user. T-16 baseline confirms the current operator holds the direct root UAA assignment and overlapping Owner grants across the lab hierarchy. Owner explicitly chose to retain all main-user privileges; residual risk remains open/accepted for this lab, not remediated. Reassess root elevation, recovery access, overlapping assignments and licensed PIM before production/shared use; never remove a recovery path blindly. |
| R-02 | A workload exposes a sensitive service publicly. | CTRL-02, CTRL-04 | Test enforcement and exceptions; private access still requires authentication. |
| R-03 | Unintended network routes permit prohibited traffic. | CTRL-06 | T-06 observed the historical workload path and operator-provided live readback confirmed both subnet NSGs and endpoint network policy configuration. Broader effective routes and new endpoint enforcement tests remain unverified; firewall inspection is optional. |
| R-04 | Missing or incorrect log routing creates monitoring blind spots. | CTRL-05 | Verify ingestion, retention and coverage across subscriptions. State Blob data-plane logging remains an open gap; optional diagnostics prepared, cost approval and ingestion proof pending (ADR-0006). |
| R-05 | Terraform state or repository discloses sensitive configuration. | CTRL-08 | Protect state access and review dependencies, plans and evidence. State network bypass remains disabled. The high/critical IaC gate passed in hosted run 3 with two expiring scoped exceptions accepted for lab CI. Negative scanner fixture passed in run 4; operator-provided live workload ACL readback passed. Default-branch pull requests and ten required CI checks are verified (T-14). Independent deployment/state isolation remains outstanding; no independent reviewer approval is required in this solo lab. |
| R-06 | Tenant-wide governance changes affect unrelated resources. | CTRL-01, CTRL-02 | Scope assignments to dedicated project hierarchy; review subscription moves. |
| R-07 | Paid services continue running after the test window. | BR-05, CTRL-08 | T-17 four project subscription inventories reported no validation compute/disk residues and operator-provided read-only verification passed all four enabled monthly budget alert configurations (EUR 25 nominal total). Budget notifications are not a spending cap; the operator-provided period-to-date Cost Analysis showed approximately EUR 0.31 from rounded project rows. Review ongoing private endpoint, storage and monitoring costs; final invoice not verified. Private Sandbox excluded. |
| R-08 | State or workload data cannot be recovered following data loss or regional outage. | CTRL-08, CTRL-04 | State versioning and seven-day soft-delete configuration reviewed in T-08; no isolated restore or regional failover test. LRS remains a lab choice; no measured RPO/RTO. |
| R-09 | Public portfolio publication exposes real identifiers, state, secrets or private information. | CTRL-09, CTRL-08 | Current-source secret gate and sanitised individual evidence reviewed (T-14/T-09). The scoped content and historical review is recorded in T-09. Current-source secret checks passed on the reviewed public default branch; residual exposure from historical content, image pixels and untested patterns remains. Do not equate current-source scanning with exhaustive historical sanitisation. |

## Qualitative residual review

The ratings are illustrative engineering judgements, not empirical
probabilities. Evaluate the residual exposure **after the demonstrated
controls**, for the owned lab and its existing Entra tenant. The fictional
production organisation would require its own asset valuation, risk criteria
and authorisation. Likelihood (L): 1 unlikely, 2 possible, 3 likely. Impact
(I): 1 limited, 2 material, 3 severe (including potential exposure outside
the lab if a broad identity or publication boundary fails). Score L × I:
1–2 Low, 3–4 Medium, 6–9 High. Scoring is a prioritisation aid, not an assurance
metric. Controls with scoped verification can still leave residual risk.

| Risk | L | I | Residual priority | Proposed risk owner | Recommended treatment / present disposition |
|---|---:|---:|---|---|---|
| R-01 | 2 | 3 | High (6) | Identity / lab owner | **Explicit lab retention decision:** standing operator UAA and overlapping Owner were identified and retained at owner's request. Do not claim least privilege for this operator. Production gate: separated admin identities, recovery procedure, scoped time-limited access and access reviews. |
| R-02 | 1 | 3 | Medium (3) | Workload / security | **Mitigated for tested path:** scoped deny policies, private endpoint and ACL readback; retain under change control. Re-test on network/auth changes; external denial attribution and state public IP restriction remain distinct limitations. |
| R-03 | 2 | 2 | Medium (4) | Connectivity | **Partial mitigation:** both subnet NSG configurations and historical client path verified. Broader effective-route, lateral and endpoint-runtime checks pending; review Firewall only for an approved new egress requirement. |
| R-04 | 2 | 2 | Medium (4) | SOC / platform | **Partial mitigation:** selected management/security log ingestion and manual detection verified. State data-plane telemetry, scheduled detection, wider source coverage and incident-response operation remain gaps. Approve log cost/coverage before extending. |
| R-05 | 2 | 3 | High (6) | Platform / security | **Partial mitigation:** Entra-restricted state, IP rule, pinned CI and negative gate; one state container and broad operator footprint remain. Default-branch PR and required-check rules verified; establish independent deployment/state permissions and human approval controls for production. Review EX-01/EX-02 and eight advisory findings by 2027-01-21. |
| R-06 | 1 | 3 | Medium (3) | Governance / identity | **Partial mitigation:** scoped assignments and hierarchy verified; private Sandbox operationally excluded. Avoid root-wide assignments, require impact review before placement/policy changes and use narrow exceptions. |
| R-07 | 2 | 2 | Medium (4) | FinOps / lab owner | **Partial mitigation:** four monthly notification configurations, residue absence and displayed cost snapshot reviewed, no hard cap or notification-delivery proof. Review future actual charges and retain/delete only approved, owned resources. |
| R-08 | 1 | 3 | Medium (3) | Platform / workload | **Partial mitigation:** native state recovery settings only. Agree recovery targets and test an isolated restore before relying on recovery; regional resilience remains design-only. |
| R-09 | 2 | 3 | High (6) | Lab owner / security reviewer | **Partial mitigation:** scoped content/history and workflow-log review documented (T-09); latest reviewed public-branch CI and ruleset passed/verified (T-14). Continue content and evidence review on every change; current-source scans do not eliminate historical exposure. |

The named owners are proposed enterprise responsibility roles; the current lab
has one actual operator. The [enterprise extensions review](enterprise-extensions-review.md)
defines the relative platform, security/governance, workload, FinOps and SOC
responsibilities. The [MCSB mapping](../mcsb-control-mapping.md) identifies
selected framework objectives supported by the evidence and the remaining gaps.

No new risk acceptance is recorded from this assessment. R-01 records the
specific existing owner decision to retain privileges; all other dispositions
are technical observations or proposed treatment, not implied consent to
residual risk. Revisit ratings after changes, new evidence, exception expiry or
before a production deployment.
