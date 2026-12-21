# Business and Security Requirements

**Status:** Reviewed fictional lab requirements; acceptance and remaining gaps are tracked in the control matrix.
**Scenario:** Fictional mid-sized company migrating internal business applications to Azure.

## Business context

The organisation needs a centrally governed cloud platform that enables application teams to deploy workloads without individually managing enterprise policy, shared networking or central monitoring.

## Business requirements

| ID | Requirement |
|---|---|
| BR-01 | Provide a reusable cloud foundation for future workloads. |
| BR-02 | Separate shared platform responsibilities from workload ownership. |
| BR-03 | Reduce insecure or inconsistent configuration through central guardrails. |
| BR-04 | Provide auditable evidence for internal assurance. |
| BR-05 | Make the lab repeatable and safely removable. |

## Security requirements

| ID | Requirement | Acceptance criterion |
|---|---|---|
| SEC-01 | Isolate platform and workload resources across subscriptions. | Intended subscriptions are separated and associated with appropriate management groups. |
| SEC-02 | Enforce central governance. | A deliberately noncompliant deployment is blocked or audited according to the assigned control. |
| SEC-03 | Enforce least privilege. | A delegated identity can perform an approved action but is denied an unauthorised action. |
| SEC-04 | Protect sensitive PaaS resources from uncontrolled public access. | An authorised private client succeeds; an unauthorised external client cannot access the public endpoint. |
| SEC-05 | Centralise operational and security telemetry. | A generated test event is queryable in the intended central workspace. |
| SEC-06 | Control network connectivity and egress. | Intended flows succeed and prohibited flows fail; firewall inspection only claimed if configured and tested. |
| SEC-07 | Restrict deployment regions. | A supported regional resource deployed in an unapproved location is denied. |
| SEC-08 | Provide reproducible IaC. | Each root validates and a reviewed deployment followed by a repeat plan has no unexpected changes. |
| SEC-09 | Provide traceable security assurance. | Each implemented requirement links to a control, test and sanitised evidence. |

## Scope boundaries

- One Entra tenant, four in-scope platform/workload lab subscriptions. The existing private Sandbox subscription is shown only in hierarchy/association evidence; its resources, entitlement inventory and budget are out of operational project scope.
- Representative workload and non-sensitive sample data only.
- Conditional Access, PIM and paid security features subject to licensing and explicit review.
- Hybrid networking, formal compliance certification, multi-region resilience, and subscription vending are enterprise extensions, not verified lab capabilities.

## Decisions and constraints

- Four dedicated operational subscription scopes and five hierarchy placements
  reviewed; private Sandbox excluded. The main operator's retained elevated
  roles are a documented limitation, not an enterprise permission model.
- West Europe, project naming/tagging and hub/spoke IP plan selected and applied.
- Representative workload: private Blob Storage with container-scoped
  managed identity and historical short-lived validation client.
- Firewall/Sentinel remain optional, cost-reviewed design extensions rather than
  deployment requirements. Additional licensing or resources require approval.
- Operator/scoped delegation, evidence hygiene and proposed enterprise
  responsibilities are documented; formal organisational risk acceptance and
  production handover remain outside this lab.

Next: [Security control matrix](security-control-matrix.md).
