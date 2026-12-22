# Engineering Scripts

- `Get-CorpSecurityConfiguration.ps1`: Read-only Corp ARM configuration
  verification for T-06/T-14. Finds the unique enabled Corp subscription in the
  active tenant and the project-tagged workload account in the exact workload RG.
  Checks public/anonymous/shared-key access, HTTPS/TLS, ACL default and bypass,
  returned allow lists, subnet CIDRs, exact NSG associations, default outbound
  access, endpoint NSG policies and specified custom rules (including unexpected
  counts). No IDs, tokens, storage keys or state content are emitted. Mocked
  expected configuration, drift and failed-query scenarios passed locally;
  operator-provided live execution passed all 21 checks (T-06/T-14). This is management-plane readback, not a
  traffic or effective-access test.

- `Get-OperatorAccessReview.ps1`: Read-only operator access inventory for Phase 08. Verifies the active interactive tenant and the four expected project subscription names (private Sandbox excluded from operational queries); queries exact ARM root, Enterprise management group and subscription assignments including returned inherited/group roles. Outputs role names and sanitised scope labels, not principal/tenant/subscription IDs. Reports failed queries as inconclusive; does not change roles, memberships or tenant settings. PowerShell 5.1 and 7 syntax/JSON-array handling and sanitised output tested with mocked Azure CLI responses; live baseline inventory completed (T-16).
- `Get-LabCostInventory.ps1`: Read-only resource-group, ARM resource, managed-disk and subscription-budget inventory for T-17. Checks four distinct project subscriptions (private Sandbox excluded), labels known groups and cleanup candidates, suppresses identifiers and unrelated resource names, and reports unsupported/failed queries as inconclusive. Mocked in PowerShell 5.1 and 7; uses the subscription-wide Compute ARM disk API and matches the known Corp private endpoint to its NIC. No resource or budget changes, no cost estimate.
- `New-LabCostBudgets.ps1`: Owner-approved EUR 25/month alert thresholds across four project subscriptions (5/5/5/10). Review-only by default; `-Apply -ConfirmBillingCurrencyEUR` requires verified billing currency and local email/confirmation. Refuses existing budgets, applies only the four planned subscription scopes, and verifies amount, monthly period and 50/80/100 threshold configuration; no resource deletion or Sandbox access. Mocked in PowerShell 5.1 and 7; operator reported successful live creation/readback (T-17). `-VerifyOnly` retrieves a sanitised configuration table without modifications.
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

Deployment and cleanup require explicit scopes, reviewable plans and clear approval steps; see the [lab runbook](../docs/deployment-and-cleanup.md).
