# Initial Threat and Risk Register

**Status:** Preliminary architectural risks; not a completed formal risk assessment. Reassess after the detailed workload and data flows are selected.

| Risk | Scenario | Related control | Residual consideration |
|---|---|---|---|
| R-01 | Excessive operator privileges permit unintended resource changes. | CTRL-03 | The T-08 and T-15 IAM evidence showed a tenant-level elevated-access warning; the T-15 screenshot reports one elevated user. The identity and required root-level access must be reviewed. Review root-scope roles and remove unneeded temporary elevation after required governance operations; validate effective permissions. PIM depends on licensing. |
| R-02 | A workload exposes a sensitive service publicly. | CTRL-02, CTRL-04 | Test enforcement and exceptions; private access still requires authentication. |
| R-03 | Unintended network routes permit prohibited traffic. | CTRL-06 | Validate effective routes and rules; firewall inspection is optional. |
| R-04 | Missing or incorrect log routing creates monitoring blind spots. | CTRL-05 | Verify ingestion, retention and coverage across subscriptions. State Blob data-plane logging remains an open gap; optional diagnostics prepared, cost approval and ingestion proof pending (ADR-0006). |
| R-05 | Terraform state or repository discloses sensitive configuration. | CTRL-08 | Protect state access and review dependencies, plans and evidence. State network bypass remains disabled. The high/critical IaC gate passed in hosted run 3 with two expiring scoped exceptions accepted for lab CI. Negative scanner fixture passed in run 4; branch protection and independent live ACL verification remain pending (ADR-0006). |
| R-06 | Tenant-wide governance changes affect unrelated resources. | CTRL-01, CTRL-02 | Scope assignments to dedicated project hierarchy; review subscription moves. |
| R-07 | Paid services continue running after the test window. | BR-05, CTRL-08 | Budget alerts, reviewed cleanup and residual-inventory checks. |

Add likelihood, impact, risk owner, treatment and residual status once the scenario is finalised.
