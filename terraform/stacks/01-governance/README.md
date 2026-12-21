# Governance

**Status:** Existing hierarchy and subscription associations adopted; Entra-authenticated remote backend initialised and `terraform validate` / `terraform fmt -check` passed on 2026-12-17. The 13-import plan was independently reviewed, the subsequent plan reported no changes, and persisted remote state was verified. See [backend verification](../../../evidence/T-08-terraform-governance-adoption/bootstrap-deployment-and-backend.md) and [adoption verification](../../../evidence/T-08-terraform-governance-adoption/governance-import-plan-review.md).

**Provider scope:** Platform management anchor subscription.

## Next action

The initial Allowed Locations policy, two-rule Storage Security Baseline and Corp Reader delegation have been implemented and verified (T-02, T-03, T-07). The existing initiative was extended with public-network and shared-key Audit controls plus Private Link AuditIfNotExists. The definition and assignment scopes stay unchanged. After the reviewed 100% Audit compliance for the one evaluated workload resource, `storage_public_network_effect` and `storage_shared_key_effect` now default to Deny in code for the intended secure baseline. The Deny promotion plan, apply and independent enforcement tests remain pending. For new brownfield rollouts, explicitly select Audit for each input first and follow the compliance review in [ADR-0004](../../../docs/decisions/0004-staged-storage-guardrails.md) and [T-10](../../../evidence/T-10-extended-storage-baseline/README.md). Do not create duplicate management groups or manage the tenant root; review all changes before application.

## Brownfield adoption procedure

1. Authenticate Azure CLI to the lab tenant. From the repository root, run `./scripts/New-GovernanceInputs.ps1` to generate the gitignored local input file; inspect it locally.
2. Provision and configure the approved remote state backend first. Copy `backend.hcl.example` to ignored `backend.hcl`, substitute the actual storage account and key settings, and verify Entra data-plane permissions.
3. From this stack, run `terraform init -reconfigure "-backend-config=backend.hcl"` and `terraform validate`.
4. Run `terraform plan "-out=governance-import.tfplan"`. **The first valid adoption plan must complete without errors and report 13 to import, 0 to add, 0 to change, 0 to destroy.** If the state is already partially imported, the import count may be lower; investigate all unexpected additions, changes and deletions. Do not apply an errored, incomplete or non-import-only plan.
5. Only after reviewing the plan, run `terraform apply governance-import.tfplan`. Then run `terraform plan -detailed-exitcode` and verify the exit code is 0 (no changes).
6. Save sanitised screenshots of the import-only plan and the no-change follow-up plan in [Terraform adoption evidence](../../../evidence/T-08-terraform-governance-adoption/README.md). Never publish state or plan files.

Management group and association resources include `prevent_destroy`; later cleanup of paid lab resources must not blindly destroy this governance stack. The import blocks document brownfield adoption and must be reviewed before using this code in a different tenant or greenfield deployment. The group association resource manages placement, not subscription provisioning.

## Files

- `versions.tf`: Terraform and AzureRM constraints.
- `providers.tf`: Explicit tenant and subscription context.
- `variables.tf`: Starter inputs, extend once design is confirmed.
- `main.tf`: Resource composition to implement.
- `outputs.tf`: Add non-secret outputs when needed.
- `terraform.tfvars.example`: Placeholder inputs, not real identifiers.
- `backend.tf` and `backend.hcl.example`: Partial backend configuration; use after bootstrap.

See the [deployment guide](../../../docs/deployment-and-cleanup.md) before planning or applying.
