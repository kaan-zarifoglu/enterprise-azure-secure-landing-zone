# Business and Security Requirements

**Status:** Draft for review  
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

- One Entra tenant, four platform/workload lab subscriptions and one additional Sandbox subscription.
- Representative workload and non-sensitive sample data only.
- Conditional Access, PIM and paid security features subject to licensing and explicit review.
- Hybrid networking, formal compliance certification, multi-region resilience, and subscription vending are enterprise extensions, not verified lab capabilities.

## Outstanding decisions

- Confirm subscription and management-group permissions.
- Choose approved region(s), deployment naming, tagging and IP address plan.
- Select representative workload and protected PaaS service.
- Review optional Firewall/Sentinel costs and test window.
- Define operator roles and evidence sanitisation.

Next: [Security control matrix](security-control-matrix.md).
