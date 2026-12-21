# Azure Policy Lifecycle and Exception Governance

**Status:** Documented operating model, 2026-12-21. Staged enforcement was
demonstrated in T-10 and T-11; production approval and automated exception
management have not been implemented.

## Policy change lifecycle

1. Identify the requirement, control owner, applicable resource types and
   intended assignment scope. Check current Microsoft built-ins before creating
   a custom definition. Record policy definition/reference ID, parameters,
   scope, version and known exclusions in the Terraform review.
2. Review inherited assignments, conflicts, existing compliant and
   noncompliant resources, service dependencies and false positives. Use
   Audit or AuditIfNotExists where supported for a staged rollout; not all
   effects are interchangeable. Do not weaken existing Deny controls.
3. Review the compliance results and remediate legitimate findings through
   a reviewed resource plan. A policy compliance snapshot does not prove
   effective network or identity enforcement. Account for evaluation delay.
4. Promote applicable guardrails to Deny only after positive/negative
   canaries, compatibility review and approval. Use separately authorised
   DeployIfNotExists/Modify identities only if their specific remediation
   responsibilities and access are approved. Preserve Terraform ownership
   of existing diagnostic settings.
5. Repeat the compliance review and positive/negative checks, capture sanitised
   evidence, remove only authorised disposable canaries and verify no
   unexpected IaC drift. Monitor failed deployments, change logs and policy
   compliance. Review quarterly as a proposed operating cadence and after
   architecture or policy changes.
6. For rollback, review the exact prior effect/scope and impact; do not disable
   an entire initiative to unblock one resource. Record the decision, protect
   existing workloads, rerun security tests and track remediation.

## Existing lab scope

| Assignment | Assignment scope | Lifecycle evidence |
|---|---|---|
| Allowed locations | Workload Landing Zones | Deny for supported regional resources, T-07 |
| Storage Security Baseline | Workload Landing Zones | HTTPS/anonymous Blob Deny; public-network/shared-key Audit-to-Deny, related Private Link AuditIfNotExists, T-02/T-10 |
| Disallow standalone Public IPs | Corp | Deny test, T-11 |
| Resource-group project tag | Corp | Audit-to-Deny, missing/incorrect/correct tag cases, T-11 |
| Blob diagnostics coverage | Corp | AuditIfNotExists, missing and remediated configuration, T-12 |

The exact Corp `NetworkWatcherRG` assignment exclusion applies only to the
resource-group tag rule. It is a `notScopes` exclusion for a service-managed
group, not an Azure Policy exemption, not an exception to Public IP Deny or
other security controls. The tag rule applies only to resource groups, not
every child resource. Review the continued need for this narrow managed-group
exclusion before changing its scope.

## Exception process (proposed for future approved exceptions)

No new Azure Policy exemption was created by this review. A future request
must identify the policy assignment and affected initiative reference(s),
smallest applicable resource/scope, request reason, risk owner, approved
compensating measures, security approver, expiry (UTC), review date and
remediation plan. Distinguish:

- **Mitigated:** policy intent is met through a documented alternative.
- **Waiver:** time-limited acceptance of non-compliance.
- **Assignment exclusion:** resource is outside the evaluation scope for a
  documented structural reason; do not use broad exclusions as waivers.

Validate exact exemption authorisation (including assignment exemption
permission), approval and scope. Store its rationale and expiry in the
governed record, use reviewed IaC for changes and check expiry before rollout.
At expiry, Azure Policy no longer honours the exemption, but retains the
object for recordkeeping. Review and retire expired records or obtain a
new explicit justification and approval; never silently renew.

| Required register field | Example of required contents |
|---|---|
| Assignment / initiative reference | Specific approved policy or initiative member |
| Scope | Narrow resource or RG, not tenant-wide |
| Category and rationale | Mitigated or Waiver, business requirement and impact |
| Owner / approver | Workload risk owner and security/governance approver |
| Expiry and review | UTC date, remediation milestone |
| Compensating control and evidence | Observable alternative mitigation and approved test result |
| Closure | Remediation proof, exemption removed or expired |

Trivy exceptions EX-01 and EX-02 in [ADR-0006](../decisions/0006-iac-security-gate.md)
are resource-specific scanner exceptions, not Azure Policy exemptions.
They retain their separately documented 2027-01-21 expiry. Review them before
publication and where a change affects their rationale.

## References

- [Azure Policy exemption structure](https://learn.microsoft.com/en-us/azure/governance/policy/concepts/exemption-structure)
- [Azure Policy compliance evaluation](https://learn.microsoft.com/en-us/azure/governance/policy/how-to/get-compliance-data)
- [ADR-0004: staged guardrails](../decisions/0004-staged-storage-guardrails.md)
- [Security control matrix](../security-control-matrix.md)
