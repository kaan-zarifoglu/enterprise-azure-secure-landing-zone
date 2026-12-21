# Project Roadmap

A task is complete only when its implementation and, where applicable, validation evidence exist.

## Phase 01 — Requirements and architecture

- [x] Create repository structure.
- [x] Confirm fictional lab scenario, scope and security requirements.
- [x] Confirm lab subscription availability and exercised permissions; document standing privilege and optional enterprise licensing limitations, not production authorisation.
- [x] Finalise lab architecture views, ADRs, naming, region and IP plan.
- [x] Review security control matrix and scoped test results.
- [x] Review threat and residual risk register; proposed role owners and treatment documented.

## Phase 02 — Bootstrap and IaC

- [x] Confirm Azure CLI access to the intended lab tenant and management subscription for bootstrap.
- [x] Implement the bootstrap configuration with AzureRM 5.0.0 and commit-ready provider lock file.
- [x] Pass bootstrap configuration validation and initial plan review (four additions, no changes or deletions).
- [x] Build secure, authenticated Terraform state storage.
- [x] Verify deployed storage configuration, network restriction, recovery settings and container-scoped RBAC (T-08 configuration evidence).
- [x] Initialise governance remote backend using Entra ID and validate the governance configuration.
- [x] Verify persisted governance remote state after adoption (T-08 blob evidence).
- [x] Establish and verify separate state keys for all five operational roots (T-06 blob listing).
- [ ] Enterprise extension (design reviewed, not implemented): independently scoped deployment permissions/state access boundaries.
- [x] Verify local and GitHub CI format and validation for all six implemented roots (T-14, hosted run 2 passed).

## Phase 03 — Governance and identity

- [x] Create project management-group hierarchy (manual creation reported by project owner).
- [x] Verify and capture management-group hierarchy evidence (T-01).
- [x] Associate and verify dedicated lab subscriptions (T-01).
- [x] Prepare and independently review the import-only plan for eight management groups and five subscription associations (13 imports, zero resource changes).
- [x] Apply reviewed governance import and verify no-change follow-up plan (T-08).
- [x] Implement group-based scoped RBAC (T-03, Corp Reader delegation).
- [x] Implement and verify the scoped Storage Security Baseline initiative with two deny controls (T-02).
- [ ] Confirm T-02 no-change follow-up plan; disposable project test group no longer visible in T-17 inventory.
- [x] Implement and verify the initial Allowed locations assignment at Workload Landing Zones (T-07).
- [x] Confirm T-07 disposable resource group no longer visible in the current project inventory (T-17).
- [x] Prove policy inheritance and delegated least privilege via successful and denied portal/deployment tests (T-02, T-03, T-07; test limitations documented).
- [ ] Further entitlement remediation deferred: T-16 reviewed elevated operator access, owner retains main-user grants; SOC test membership removal verified in T-13. Additional membership/privilege remediation would need an approved scoped review.

## Phase 04 — Management and security monitoring

- [x] Deploy operational Log Analytics workspace and verify separate management state (T-05).
- [x] Configure four subscription diagnostic settings and verify Activity Log ingestion with KQL (T-05).
- [x] Confirm disposable Activity Log test groups no longer visible in current four-project-subscription inventory (T-17).
- [x] Verify deployed security workspace and separate security state blob (T-05).
- [x] Review Corp Defender plan inventory and adopt recommendations Continuous Export into Terraform without infrastructure changes.
- [x] Verify post-import no-change plan and actual security recommendation ingestion (28 records, T-05).
- [x] Establish and review Foundational CSPM baseline for Corp; defer paid Defender plans pending cost review.
- [ ] Optional enterprise extension (not deployed): Sentinel controlled test.
- [ ] Optional follow-up: additional telemetry (state Blob data-plane diagnostics remain cost-gated), automated detection and workspace-dependent remediation. Implemented Corp Blob log coverage and manual detection already verified in T-12.

## Phase 05 — Connectivity and workload

- [x] Deploy hub/spoke networking, peering, NSGs and private DNS.
- [x] Deploy example private PaaS dependency, managed identity and temporary validation client.
- [x] Verify private DNS, HTTPS, authenticated Blob List and least-privilege write denial (T-04 runtime evidence).
- [x] Capture live private storage configuration and denied external CLI access attempt (T-04; different identity and ambiguous CLI warning limit network-only attribution).
- [x] Attribute tested flows to workload NSG rules and evaluate inbound SSH denial (T-06).
- [x] Verify remaining workload and endpoint subnet NSG configuration and private endpoint network policies via operator-provided live ARM readback (T-06/T-14, all 21 combined checks passed). No new endpoint runtime test claimed.
- [x] Remove temporary validation VM and NIC (operator apply: 0 added, 0 changed, 2 destroyed).
- [x] Check for validation OS disk and visible compute residues; subscription-wide disk inventory returned zero, no validation VM visible (T-17).
- [ ] Optional enterprise extension (design reviewed, not deployed): centrally inspected egress.

## Phase 06 - Extended security governance

- [x] Deploy the extended Storage Security Baseline in Audit/AuditIfNotExists mode per operator (one in-place update; existing Deny controls unchanged in Terraform).
- [x] Review inherited policy scope and Audit compliance (one evaluated resource; all five references compliant).
- [x] Promote the public-network and shared-key guardrails to Deny (operator apply: one in-place update).
- [x] Demonstrate each new Deny control with isolated, harmless deployment tests; verify a compliant deployment and remove test resources (T-10).
- [x] Confirm no unexpected changes to Terraform-managed governance after T-10.
- [x] Deploy a Corp-scoped Public IP Deny and custom resource-group tag Audit following the inventory (T-11, operator apply).
- [x] Test Corp Public IP deny against an isolated, unassociated canary (T-11).
- [x] Audit and remediate both in-scope Corp project RGs; verify the exact NetworkWatcherRG tag-only exclusion (T-11).
- [x] Promote the Corp project tag control to Deny (operator apply: one in-place change).
- [x] Verify missing, incorrect and correct tag cases and cleanup (T-11).
- [x] Confirm no unexpected changes to Terraform-managed governance after T-11.
- [x] Deploy a targeted resource diagnostics audit to support the Phase 07 telemetry rollout (T-12 operator apply).
- [x] Verify missing diagnostic coverage and subsequent 100% compliant remediation for the one evaluated Blob service (T-12).
- [x] Document [policy lifecycle, exception ownership, expiry and scope](architecture/policy-lifecycle.md). Retain narrow existing tag-only exclusion; no new Azure Policy exemption created.

## Phase 07 - Data-plane monitoring and detection

- [x] Configure Blob resource diagnostic settings to send read/write/delete logs to the dedicated security workspace (one addition per operator); verify configuration and review ingestion cost.
- [x] Generate fresh successful list and denied write events using the short-lived workload client after diagnostic settings deployment.
- [x] Verify the fresh data-plane telemetry (OAuth ListBlobs HTTP 200 and PutBlob HTTP 403) in the Security workspace with KQL.
- [x] Verify repeat validation client/NIC and residual compute/disk absence from current live inventory (T-17); retained Corp NIC mapped to the private endpoint.
- [x] Create reproducible detection queries and triage guidance; manual scoped detection verified (T-12). A scheduled alert remains optional and subject to cost review.
- [x] Deploy workspace-scoped Log Analytics Data Reader for dedicated SOC security group (T-13 operator apply).
- [x] Verify delegated query access, non-editable workspace portal properties and direct portal access denial following reported temporary SOC membership removal (T-13; scope limitations recorded).

## Phase 08 - Platform engineering and access hardening

- [x] Run local format/validate across all six implemented roots (T-14).
- [x] Complete hosted GitHub CI remediation and promote the reviewed IaC security baseline to enforcement without blanket suppressions (T-14). Second hosted run passed all ten jobs following cross-platform locking and lint remediation; 10 advisory findings remain. Run 3 passed all eleven jobs including the enforcing HIGH/CRITICAL gate; 8 medium/low advisory findings remain after scoped exceptions and ACL code hardening (ADR-0006). Run 4 passed all eleven jobs and verified that the isolated critical fixture produced exit code 1. Operator-provided live workload ACL readback passed on 2026-12-21. State telemetry cost approval and merge protection remain pending separately.
- [x] Design a separately scoped optional read-only GitHub OIDC proof and production deployment/state-network boundary (ADR-0005).
- [x] Configure the reviewed GitHub repository/environment and execute scoped federation test (T-15). Hosted OIDC login and allowed/denied ARM reads passed; scoped Reader assignment and screenshots reviewed, repeat no-change plan reported. Do not claim deployment, approval or remote-state access verification from a read-only proof.
- [x] Review per-root deployment role design, cross-scope actions, protected approval prerequisites and state-network connectivity (design only). Exact executable grants and pipeline/runner verification are deferred enterprise work; no hosted apply or unrestricted backend access.
- [x] Review deployment identities versus state-access boundaries, separate containers/identities and safe migration outline (design only). No additional identities, containers, network changes or migration deployed or verified.
- [x] Review temporary administrative privileges, document PIM/Conditional Access licensing and emergency-access prerequisites (T-16). Direct root User Access Administrator and overlapping Owner assignments identified; owner explicitly retains main-user roles for the lab. Inventory passed; revocation not performed. Expand least-privilege administrative delegation and JIT access as a deferred enterprise improvement, not a verified control.
- [x] Establish a cost budget/alert and resource cleanup inventory (T-17). Four project subscriptions inventoried; private Sandbox excluded, zero validation VM/NIC and disks, remaining Corp NIC mapped to private endpoint. Four approved monthly budgets (EUR 25 nominal sum) and actual 50/80/100 alert configuration created. Operator-provided read-only verification passed 4/4; sanitised transcript recorded. Budget alerts are notifications, not a hard spending cap. Actual spend and alert delivery not verified.
- [x] Review optional [enterprise extensions](architecture/enterprise-extensions-review.md) (Firewall and inspected egress, subscription vending, multi-region resilience) against business requirements, cost drivers, prerequisites and acceptance tests. Keep all design-only extensions out of the verified lab scope; no new Azure costs approved.
- [x] Prepare and visually review the six-view [Azure Architecture Pack](architecture/diagrams/README.md) before the assurance phase (2026-12-21 snapshot). Include editable Lucid source, repository PNG exports, evidence references, implemented boundaries, historical test paths and a separate design-only enterprise target. Recheck against the final implementation before publication.

## Phase 09 - Assurance and publication

- [x] Complete final Corp Storage ACL and subnet/NSG configuration readback (T-06/T-14, 21/21 operator-reported live ARM checks; reviewed sanitised transcript).
- [x] Complete final budget verification (T-17; 4/4 operator-reported read-only checks, reviewed sanitised transcript).

- [x] Record test outcomes and sanitised evidence; [publication review](publication-review.md) checked current/historical image/text scope and discovered Actions logs.
- [x] Reconcile diagrams with implementation (six views, updated T-06/T-14 configuration readback and T-17 cost references, enterprise target distinct).
- [x] Map selected local controls and evidence to pinned [MCSB v1 objectives](mcsb-control-mapping.md) (29 selected controls; v2 preview separately identified). Distinguish scoped verification, partial coverage and gaps without claiming certification.
- [x] Document the qualitative [residual risk and responsibility review](architecture/threat-and-risk-register.md), including enterprise extension design, proposed owners and treatment; explicit lab privilege retention only, no implied production risk acceptance. Final release checks remain open.
- [x] Review chargeable lab resources and actual displayed December-to-date costs (T-17): approximately EUR 0.31 across the four project subscription rows; private Sandbox excluded. Earlier inventory found no expected validation residues. Retain existing baseline for now; no deletion or new paid deployment performed. Future invoices and alert delivery remain unverified.
- [x] Finalise English README and diagrams as a local release candidate.
- [x] Choose MIT licence and review publication content; third-party notice, private diagram reference excluded from Git.
- [ ] Review final staged files, commit and push while private; verify fresh hosted CI, repository settings and release gate.
- [ ] Obtain explicit owner approval for public repository visibility; after authorised publication verify public README, evidence links and repository/workflow protection.
