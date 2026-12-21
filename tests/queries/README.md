# Reproducible Security Queries

Run the T-12 queries in the existing Security Log Analytics workspace after the Corp Blob diagnostic setting is active, and after the authorised temporary validation client has performed fresh operations. Replace the storage account placeholder in query 01 locally using the `workload_storage_account_name` Terraform output. Query 02 is the actual tested resource-group-scoped detection and excludes unrelated 403 types. Set a time range that covers the recorded test time and allow for ingestion delay. Diagnostic settings do not backfill earlier operations.

| Query | Expected evidence |
|---|---|
| [Data plane validation](01-blob-data-plane-validation.kql) | Managed-identity `ListBlobs` HTTP 200 and `PutBlob` HTTP 403. Review actual authentication type and status text. |
| [Denied write detection](02-blob-denied-write-detection.kql) | Verified live: one matching OAuth PutBlob denied write with AuthorizationPermissionMismatch; the exact scope and returned count are captured in T-12. |

## Triage guidance

A denied write can indicate a legitimate least-privilege denial, an incorrect client role, network restrictions or an attempted misuse. Correlate timestamps, operation type and authentication/status fields with known workload activity and managed identity; use additional requester details privately only when necessary. Do not equate every HTTP 403 with a confirmed threat. For the approved lab canary, compare with the client's recorded `AuthorizationPermissionMismatch` response; do not alert or change permissions merely because the negative test succeeded.

Capture the projected query results without full blob URIs, requester IDs, public account names, tokens, subscription IDs or data. The queries are local validation/detection queries, not deployed analytics or scheduled alert rules. A persistent SOC alert would require threshold, ownership, tuning, monitoring and cost review.
