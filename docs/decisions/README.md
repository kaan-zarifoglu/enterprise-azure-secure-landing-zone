# Architecture Decision Records

| ADR | Decision | Status |
|---|---|---|
| [0001](0001-subscription-separation.md) | Separate platform and workload subscriptions | Proposed |
| [0002](0002-terraform-state-boundaries.md) | Independent Terraform roots and state | Accepted; implementation in progress |
| [0003](0003-bootstrap-provider-and-state-security.md) | AzureRM-only, secured state bootstrap | Accepted; bootstrap deployed, governance backend initialised |
| [0004](0004-staged-storage-guardrails.md) | Extend workload storage guardrails through staged Audit-to-Deny rollout | Accepted; Audit compliance and Deny tests verified (T-10) |
| [0005](0005-federated-ci-and-state-boundaries.md) | Separate static CI, scoped OIDC and Terraform state permissions | Accepted for lab; hosted OIDC login and scoped ARM read checks passed (T-15) |
| [0006](0006-iac-security-gate.md) | Risk-based IaC security gate and state telemetry | Accepted for lab CI; hosted gate and negative regression passed; independent live verification pending (T-14) |

Record alternatives and trade-offs rather than just configuration steps. Use the [ADR template](0000-template.md) for subsequent decisions.
