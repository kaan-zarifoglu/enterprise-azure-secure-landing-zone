# Policy as Code

Use built-in policy definition IDs where they meet requirements. Store custom policy rules and initiative definition JSON here only when justified; reference them from Terraform rather than creating resources manually.

For each policy record its requirement/control ID, scope, effect, parameters, exemptions, remediation permissions if needed, and negative test. Do not assign broad policies to the tenant root.

## Implemented workload storage security initiative (CTRL-02)

The reusable custom policy set is defined at the Enterprise management group
and assigned to Workload Landing Zones. Secure transfer and anonymous
Blob prevention were enforced first; public network and shared-key controls
were subsequently staged in Audit and promoted to Deny, with Private Link
existence audited. Keep the verified Allowed Locations assignment separate.
Anonymous Blob access and public network access are distinct controls, and
Private Link existence auditing does not prove DNS/traffic enforcement.
See [T-02](../../../../evidence/T-02-storage-security-baseline/README.md) and
[T-10](../../../../evidence/T-10-extended-storage-baseline/README.md).
The Corp Public IP/resource-group tag guardrails and Blob diagnostics audit
are separately scoped in the governance root (T-11/T-12).
