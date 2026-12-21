# Policy as Code

Use built-in policy definition IDs where they meet requirements. Store custom policy rules and initiative definition JSON here only when justified; reference them from Terraform rather than creating resources manually.

For each policy record its requirement/control ID, scope, effect, parameters, exemptions, remediation permissions if needed, and negative test. Do not assign broad policies to the tenant root.

## Proposed workload storage security initiative (CTRL-02)

Define the reusable custom policy set at the Enterprise management group and assign it to Workload Landing Zones. Use existing Microsoft built-in definitions for secure transfer and prevention of anonymous storage access, with `Deny` after reviewing the actual definition parameters. Keep the already verified Allowed locations assignment separate to avoid duplicate enforcement. Anonymous blob access and public network access are distinct controls; the latter is addressed by the workload private-connectivity design. The initiative is a planned learning exercise, not yet deployed or verified.
