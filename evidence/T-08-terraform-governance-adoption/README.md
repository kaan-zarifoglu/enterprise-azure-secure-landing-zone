# T-08 — Terraform Governance Adoption

**Control:** CTRL-08  
**Requirement:** SEC-08  
**Status:** Pass for bootstrap and governance brownfield adoption on 2026-12-17. The import-only plan, post-import no-change result and persisted remote state blob were reviewed. This is a completed subtest of the broader reproducibility control; project-wide static CI was subsequently verified in T-14; independent stack/state permission validation remains pending.

See the [sanitised bootstrap plan review](bootstrap-plan-review.md) for the initial validation and troubleshooting history, the [deployment and backend verification record](bootstrap-deployment-and-backend.md) for the successful deployment and initialisation, and the [governance import plan review](governance-import-plan-review.md) for the failed initial adoption plan and corrected import identifiers.

| File | Expected evidence |
|---|---|
| [00a-state-storage-security.png](00a-state-storage-security.png) | Captured and reviewed: anonymous blob and shared-key access disabled; secure transfer and minimum TLS 1.2. |
| [00b-state-storage-network.png](00b-state-storage-network.png) | Captured and reviewed: selected networks, one IPv4 entry, no exceptions; IP omitted. |
| [00c-state-recovery.png](00c-state-recovery.png) | Captured and reviewed: blob versioning and seven-day blob/container soft delete. |
| [00d-state-container-rbac.png](00d-state-container-rbac.png) | Captured and reviewed: Storage Blob Data Contributor at container scope; operator display name and identifier are masked in the current image (visually rechecked on 2026-12-21). |
| [01-import-only-plan.png](01-import-only-plan.png) | Captured and reviewed: 13 to import, 0 to add, 0 to change, 0 to destroy. |
| [02-governance-no-changes.png](02-governance-no-changes.png) | Captured and reviewed: post-import `terraform plan` reports no changes. |
| [03-remote-state-blob.png](03-remote-state-blob.png) | Captured and reviewed: governance state blob persisted in `tfstate`; Microsoft Entra authentication; state contents not exposed. |

Before applying the import plan, verify there are no resource creations, updates, moves, replacements or deletions. If this is a partial import, record the existing state and explain the import count. Redact tenant/subscription IDs, internal paths containing personal names, account names, tokens and sensitive values. Never commit state or saved plan files.

## Actual result

Bootstrap validation, deployment, portal configuration review and governance backend initialisation passed. Local governance validation and formatting checks passed. The initial import-ID error was corrected; the successful saved plan was independently verified as complete, applyable, not errored and import-only (13 imports, zero resource changes or moves). The operator completed import, and the post-import plan reported no changes. The governance state blob exists in Azure. See the [complete adoption verification record](governance-import-plan-review.md). This verifies adoption of the existing hierarchy, not the full project-wide IaC reproducibility control.
