# Engineering Scripts

- `Get-OperatorAccessReview.ps1`: Read-only operator access inventory for Phase 08. Verifies the active interactive tenant and the five expected lab subscription names; queries exact ARM root, Enterprise management group and subscription assignments including returned inherited/group roles. Outputs role names and sanitised scope labels, not principal/tenant/subscription IDs. Reports failed queries as inconclusive; does not change roles, memberships or tenant settings. PowerShell syntax and successful result sanitisation tested with mock Azure CLI responses; live evidence pending.
- `Test-Terraform.ps1`: Checks formatting and optionally initialises and validates each Terraform root without a backend. It does not deploy resources.
- `New-GovernanceInputs.ps1`: Reads the authenticated Azure CLI subscription inventory, verifies five expected subscription display names in the active tenant, and writes the local gitignored governance input file. It does not change Azure resources.
- `Test-StorageGuardrails.ps1`: **Live, chargeable resource test** for T-10. Run only after the reviewed Deny rollout in an owned workload lab subscription. Creates a unique disposable RG, attempts two otherwise compliant but deliberately policy-disallowed empty Storage accounts, verifies one compliant account, and removes only its own RG. No access keys or data are requested. Stops on unexpected allow and attempts cleanup in a `finally` block. Check the printed cleanup outcome; if interrupted, inspect the printed temporary RG before retrying. Syntax and control flow have been tested with mocked Azure CLI responses; actual Azure results are recorded separately.
- `Test-CorpGuardrails.ps1`: **Live resource test** for T-11 after both Corp Deny assignments are active. Attempts missing, incorrect and correct project-tag resource groups, then an unassociated Public IP in the valid group. Checks policy-specific errors, independently reads the successful tag, and removes only uniquely named attempted groups. Review the cleanup status; if interrupted, inspect the printed run suffix before retrying.

Run from the repository root:

```powershell
./scripts/Test-Terraform.ps1 -FormatOnly
./scripts/Test-Terraform.ps1
```

After the extended Storage Baseline has reached Deny enforcement, run the live canaries from the repository root:

```powershell
./scripts/Test-StorageGuardrails.ps1 -Subscription sub-workload-corp-prod
./scripts/Test-CorpGuardrails.ps1 -Subscription sub-workload-corp-prod
```

The expected output consists of `ALZ_GUARDRAIL:` status messages for both denied operations, the successful compliant account and confirmed group deletion. Do not mark unrelated errors or unverified denial attribution as a pass.

Deployment and cleanup automation should use explicit scopes, reviewable plans and clear approval steps once implementation is ready.
