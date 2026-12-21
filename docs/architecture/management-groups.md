# Management Group and Subscription Model

**Status:** Observed portal hierarchy as evidenced by T-01; eight management groups and five subscription associations subsequently adopted into Terraform, with a no-change follow-up plan (T-08).

**Detailed architecture:** [Governance hierarchy and guardrails](diagrams/02-governance-hierarchy.png).

```mermaid
flowchart TD
    R["Tenant Root"] --> E["Enterprise"]
    E --> P["Platform Landing Zones"]
    E --> L["Workload Landing Zones"]
    E --> S["Sandbox"]
    P --> C["Connectivity"]
    P --> M["Management"]
    P --> X["Security"]
    L --> Corp["Corp"]
    C --> SC["sub-platform-connectivity"]
    M --> SM["sub-platform-management"]
    X --> SS["sub-platform-security"]
    Corp --> SW["sub-workload-corp-prod"]
    S --> SD["sandbox-dev"]
```

| Scope | Purpose |
|---|---|
| Enterprise | Dedicated project hierarchy; common controls without tenant-root assignments |
| Platform Landing Zones | Shared platform services and access |
| Workload Landing Zones | Workload-wide baseline |
| Corp | Corporate workloads using central connectivity |
| Sandbox | Existing private sandbox-dev subscription; hierarchy placement only, resource/cost/access inventory and cleanup outside project scope |

Identity and Online management groups are potential future extensions, not part of the observed hierarchy.

See [T-01 verification evidence](../../evidence/T-01-management-group-hierarchy/README.md).

Moving existing subscriptions can affect inherited access and policies. Confirm the target subscription IDs and avoid moving unrelated resources.
