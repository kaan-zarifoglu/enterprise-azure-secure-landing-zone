# T-10 - Extended Workload Storage Security Baseline

**Controls:** CTRL-02, CTRL-03, CTRL-04  
**Status:** Passed - initial Audit compliance, both new Deny controls, compliant provisioning, disposable resource-group cleanup and no-change follow-up plan verified.

Extend the existing Storage Security Baseline rather than adding a second assignment. The definition remains at Enterprise and the existing assignment stays at Workload Landing Zones. Existing HTTPS and anonymous-access Deny policies remain intact. Public-network and shared-key policies initially use Audit; the approved Private Link connection check uses AuditIfNotExists. See [ADR-0004](../../docs/decisions/0004-staged-storage-guardrails.md).

## Audit rollout - 2026-12-20

Local Terraform validation passed, and the operator subsequently reported `Apply complete! Resources: 0 added, 1 changed, 0 destroyed.` The local configuration uses the default Audit effects for the new network and shared-key controls and retains the original Deny rules, with Private Link set to AuditIfNotExists. No management group replacement or other resource creation/deletion was reported. The actual Azure initiative membership and evaluated compliance are not independently confirmed by the apply summary. Retrieve a fresh compliance evaluation for the inherited `storage-baseline` assignment, inspect all affected storage accounts and verify the three new reference IDs before changing either effect to Deny.

## Audit compliance review - 2026-12-20

Independently reviewed [the Azure Policy compliance capture](01-audit-compliance.png). The assignment scope is Workload Landing Zones and the overview reports 100% compliance for one evaluated resource (1 compliant, 0 noncompliant), with zero noncompliant policies out of five. Each expected reference appears with the intended effect: `require-secure-transfer` and `deny-public-access` Deny; `restrict-public-network` and `restrict-shared-key` Audit; `audit-private-link` AuditIfNotExists. All five report Compliant. This evidence establishes the evaluated workload scope at capture time, not tenant-wide compliance. It contains no tenant/subscription GUIDs or credentials. The separate public-network and shared-key inputs can now be promoted to Deny for this reviewed workload scope; retain the Private Link existence audit and existing two deny controls. The promotion requires a reviewed Terraform plan and subsequent independent enforcement tests.

## Deny promotion - 2026-12-20

The operator reported a successful apply (`0 added, 1 changed, 0 destroyed`) after both public-network and shared-key input defaults were changed to Deny. The intended initiative now contains four Deny references and one AuditIfNotExists reference. Allow policy propagation time before testing; apply success alone does not demonstrate enforcement. The reusable [canary test script](../../scripts/Test-StorageGuardrails.ps1) uses a uniquely named disposable resource group, empty accounts with default-deny network ACLs, checks the expected policy definition ID and assignment in each denial, verifies live secure properties on a compliant account, and checks group cleanup. The script does not read or write Blob data or alter existing resources. Capture the actual output, not merely the script definition.

Local script syntax checking and mocked execution covered the intended two denies/positive case and confirmed that an unexpected allowed negative canary aborts remaining tests and triggers cleanup. These are local implementation checks only, not Azure evidence.

## Live enforcement verification - 2026-12-20

Independently reviewed the operator's [live guardrail test screenshot](02-deny-enforcement.png). The test ran against `sub-workload-corp-prod` in West Europe. Both deliberately disallowed deployments returned `RequestDisallowedByPolicy` with the expected built-in policy definition and the `storage-baseline` assignment. The positive test created a compliant empty Storage account, independently checked its live secure configuration, and the script confirmed that its disposable resource group was removed. All expected status lines and the final COMPLETE marker are present. No tenant or subscription GUID, credential or application data is visible; the displayed policy definition GUIDs identify public Microsoft built-ins.

| Check | Observed result |
|---|---|
| Public Network Access Enabled; Shared Key disabled | PASS - `restrict-public-network`, RequestDisallowedByPolicy |
| Shared Key enabled; Public Network Access Disabled | PASS - `restrict-shared-key`, RequestDisallowedByPolicy |
| Both controls disabled; anonymous access disabled; HTTPS required; TLS1_2 | PASS - compliant resource created and properties checked |
| Disposable group cleanup | PASS - group absence confirmed by script |

This verifies the two new Deny rules independently while preserving the original Storage Security Baseline. The approved Private Link related-resource audit was verified against the existing workload in the initial compliance capture; the empty positive canary deliberately does not require provisioning an endpoint before the account exists. No tenant-wide compliance claim is made. Run a no-unexpected-change follow-up plan after the tests.

The operator subsequently supplied a no-change Terraform governance plan (`No changes. Your infrastructure matches the configuration.`), confirming no detected drift after the T-10 test cleanup before preparing the next guardrails.

## Acceptance criteria

1. Validate the live policy definitions and their allowed effects; review the Terraform plan for a policy-set update only (no management group, subscription or persistent workload replacement).
2. Apply the reviewed Audit rollout. Check all affected workload storage accounts, including the deployed Corp account. Record compliance evaluation time, effect, scope and any justified exception.
3. Promote each new Audit policy to Deny only after review. Keep Private Link on AuditIfNotExists: a related endpoint is normally created after the account.
4. In a dedicated disposable workload resource group test public network access enabled with shared key disabled, then shared key enabled with public network disabled. Both attempts must otherwise satisfy the current HTTPS, anonymous-access and region requirements; each must return RequestDisallowedByPolicy identifying the intended policy. Use no real data, do not allow anonymous access, and delete any unexpectedly created canary immediately.
5. Deploy a compliant disposable account with both features disabled (no data upload) and confirm success. An account without an approved endpoint may be reported by the related-resource audit; that is distinct from Deny enforcement. Remove the disposable RG, verify no remaining canaries and run a no-unexpected-change follow-up plan.

Never change persistent workload or state account settings just to create a negative test. Capture sanitised policy IDs, rule reference IDs, error codes, scope and compliant result without real tenant/subscription IDs or account credentials.
