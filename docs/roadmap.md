# Project Roadmap

A task is complete only when its implementation and, where applicable, validation evidence exist.

## Phase 01 — Requirements and architecture

- [x] Create repository structure.
- [ ] Confirm scenario and security requirements.
- [ ] Confirm subscription availability, permissions and licences.
- [ ] Finalise architecture views, ADRs, naming, region and IP plan.
- [ ] Review security control matrix.
- [ ] Review preliminary threat and risk register.

## Phase 02 — Bootstrap and IaC

- [x] Confirm Azure CLI access to the intended lab tenant and management subscription for bootstrap.
- [x] Implement the bootstrap configuration with AzureRM 5.0.0 and commit-ready provider lock file.
- [x] Pass bootstrap configuration validation and initial plan review (four additions, no changes or deletions).
- [x] Build secure, authenticated Terraform state storage.
- [x] Verify deployed storage configuration, network restriction, recovery settings and container-scoped RBAC (T-08 configuration evidence).
- [x] Initialise governance remote backend using Entra ID and validate the governance configuration.
- [x] Verify persisted governance remote state after adoption (T-08 blob evidence).
- [x] Establish and verify separate state keys for all five operational roots (T-06 blob listing).
- [ ] Establish and verify independently scoped deployment permissions/state access boundaries.
- [x] Verify local and GitHub CI format and validation for all six implemented roots (T-14, hosted run 2 passed).

## Phase 03 — Governance and identity

- [x] Create project management-group hierarchy (manual creation reported by project owner).
- [x] Verify and capture management-group hierarchy evidence (T-01).
- [x] Associate and verify dedicated lab subscriptions (T-01).
- [x] Prepare and independently review the import-only plan for eight management groups and five subscription associations (13 imports, zero resource changes).
- [x] Apply reviewed governance import and verify no-change follow-up plan (T-08).
- [x] Implement group-based scoped RBAC (T-03, Corp Reader delegation).
- [x] Implement and verify the scoped Storage Security Baseline initiative with two deny controls (T-02).
- [ ] Confirm cleanup of the T-02 disposable resource group and no-change follow-up plan.
- [x] Implement and verify the initial Allowed locations assignment at Workload Landing Zones (T-07).
- [ ] Confirm cleanup of the T-07 disposable resource group.
- [x] Prove policy inheritance and delegated least privilege via successful and denied portal/deployment tests (T-02, T-03, T-07; test limitations documented).
- [ ] Review temporary test-group membership and elevated operator access when no longer needed.

## Phase 04 — Management and security monitoring

- [x] Deploy operational Log Analytics workspace and verify separate management state (T-05).
- [x] Configure four subscription diagnostic settings and verify Activity Log ingestion with KQL (T-05).
- [ ] Confirm cleanup of four disposable Activity Log test groups.
- [x] Verify deployed security workspace and separate security state blob (T-05).
- [x] Review Corp Defender plan inventory and adopt recommendations Continuous Export into Terraform without infrastructure changes.
- [x] Verify post-import no-change plan and actual security recommendation ingestion (28 records, T-05).
- [x] Establish and review Foundational CSPM baseline for Corp; defer paid Defender plans pending cost review.
- [ ] Optionally enable Sentinel for a controlled test.
- [ ] Verify telemetry and workspace-dependent remediation.

## Phase 05 — Connectivity and workload

- [x] Deploy hub/spoke networking, peering, NSGs and private DNS.
- [x] Deploy example private PaaS dependency, managed identity and temporary validation client.
- [x] Verify private DNS, HTTPS, authenticated Blob List and least-privilege write denial (T-04 runtime evidence).
- [x] Capture live private storage configuration and denied external CLI access attempt (T-04; different identity and ambiguous CLI warning limit network-only attribution).
- [x] Attribute tested flows to workload NSG rules and evaluate inbound SSH denial (T-06).
- [ ] Capture remaining workload and endpoint subnet NSG configuration and private endpoint network policies.
- [x] Remove temporary validation VM and NIC (operator apply: 0 added, 0 changed, 2 destroyed).
- [ ] Check for residual validation OS disk or other chargeable compute resources.
- [ ] Optionally implement and verify centrally inspected egress.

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
- [ ] Document policy lifecycle, exception ownership, expiry and scope; do not create an exemption unless an actual justified test requires it.

## Phase 07 - Data-plane monitoring and detection

- [x] Configure Blob resource diagnostic settings to send read/write/delete logs to the dedicated security workspace (one addition per operator); verify configuration and review ingestion cost.
- [x] Generate fresh successful list and denied write events using the short-lived workload client after diagnostic settings deployment.
- [x] Verify the fresh data-plane telemetry (OAuth ListBlobs HTTP 200 and PutBlob HTTP 403) in the Security workspace with KQL.
- [ ] Remove the repeat validation client and NIC and confirm residual compute/disk inventory.
- [x] Create reproducible detection queries and triage guidance; manual scoped detection verified (T-12). A scheduled alert remains optional and subject to cost review.
- [x] Deploy workspace-scoped Log Analytics Data Reader for dedicated SOC security group (T-13 operator apply).
- [x] Verify delegated query access, non-editable workspace portal properties and direct portal access denial following reported temporary SOC membership removal (T-13; scope limitations recorded).

## Phase 08 - Platform engineering and access hardening

- [x] Run local format/validate across all six implemented roots (T-14).
- [x] Complete hosted GitHub CI remediation and promote the reviewed IaC security baseline to enforcement without blanket suppressions (T-14). Second hosted run passed all ten jobs following cross-platform locking and lint remediation; 10 advisory findings remain. Run 3 passed all eleven jobs including the enforcing HIGH/CRITICAL gate; 8 medium/low advisory findings remain after scoped exceptions and ACL code hardening (ADR-0006). Run 4 passed all eleven jobs and verified that the isolated critical fixture produced exit code 1. Independent live ACL readback, state telemetry cost approval and merge protection remain pending separately.
- [x] Design a separately scoped optional read-only GitHub OIDC proof and production deployment/state-network boundary (ADR-0005).
- [x] Configure the reviewed GitHub repository/environment and execute scoped federation test (T-15). Hosted OIDC login and allowed/denied ARM reads passed; scoped Reader assignment and screenshots reviewed, repeat no-change plan reported. Do not claim deployment, approval or remote-state access verification from a read-only proof.
- [ ] Review executable deployment roles, protected approval and compatible state-network connectivity before any hosted Terraform apply; do not open the backend network to all clients.
- [ ] Review deployment identity versus state-access boundaries, including separate containers/identities and safe migration if implemented.
- [ ] Expand least-privilege administrative delegation and review temporary privileges; document PIM/Conditional Access license and emergency-access prerequisites before changes. Read-only operator inventory script prepared following the observed elevated-access warning (R-01); live results and recovery-path review pending.
- [ ] Establish a cost budget/alert and a resource cleanup inventory; verify budget alerts are notifications, not a hard spending cap.
- [ ] Review optional enterprise extensions (Firewall and inspected egress, subscription vending, multi-region resilience) against business requirements and cost. Keep them out of the verified lab scope unless implemented and tested.

## Phase 09 - Assurance and publication

- [ ] Record test outcomes and sanitised evidence.
- [ ] Reconcile diagrams with implementation.
- [ ] Document limitations, residual risks, responsibilities and enterprise extensions. Map verified controls to the applicable Microsoft Cloud Security Benchmark version without claiming certification.
- [ ] Review and clean up chargeable lab resources.
- [ ] Finalise English README and diagrams.
- [ ] Choose a licence and review content before public sharing.
