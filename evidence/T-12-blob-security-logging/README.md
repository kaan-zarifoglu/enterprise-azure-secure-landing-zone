# T-12 - Blob Service Security Logging and Detection

**Controls:** CTRL-02, CTRL-05  
**Status:** Passed - diagnostic audit/remediation, fresh client operations, central resource-specific Blob log ingestion and scoped denied-write detection verified. Later T-17 inventory confirmed the absence of named validation compute/NIC and managed disks.

## Design

The Corp Blob service child ARM resource (`storageAccounts/<account>/blobServices/default`) sends `StorageRead`, `StorageWrite` and `StorageDelete` resource logs to the existing dedicated security Log Analytics workspace using the resource-specific destination (`StorageBlobLogs`). Subscription Activity Logs do not capture these data-plane operations. Share only the deployed security workspace ARM resource ID across roots as an explicit input; neither workload nor governance needs access to the entire Security Terraform state. The governance input is validated against the declared Security subscription. Azure RBAC permissions on the source diagnostic setting and destination workspace are required. No new workspace, Defender paid plan, Sentinel connector or metrics streaming is required; review log export and ingestion cost and retain only necessary logs.

The targeted custom policy definition at Enterprise is assigned to Corp with `AuditIfNotExists`, checking related diagnostics for the approved workspace and each required enabled category. The three category checks use individual field-array counts, so disabled or absent categories do not satisfy the rule. The policy does not require metrics streaming or a specific profile name and does not create resources. Terraform owns the actual diagnostic setting in the Corp workload root, avoiding a competing DeployIfNotExists remediation controller and privileged remediation identity. The audit evaluates configured coverage, not whether logs are ingested or security incidents detected. Destination table selection is verified independently.

Both roots were formatted and passed local Terraform validation. The explicit `security_workspace_resource_id` input in each ignored `security.auto.tfvars.json` was prepared from the already deployed Security workspace identity and verified against the Security subscription association, without printing subscription identifiers. The initial governance setup may omit this input (null) to defer the workspace-dependent audit assignment until after the Security workspace exists. First apply the audit alone and capture its evaluation; only then apply the diagnostic setting. Local validation does not validate live Azure Policy aliases or prove data ingestion.

## Audit rollout - 2026-12-20

The operator reported a successful governance apply (`2 added, 0 changed, 0 destroyed`) for the custom Blob diagnostic audit definition and Corp assignment with no Management Group changes reported. The actual related-resource audit result must now be captured before the workload diagnostic setting is applied. Expected finding: the existing Blob service lacks a diagnostic setting satisfying all three enabled data-plane categories and destination requirements.

## Missing diagnostics detected - 2026-12-20

Independently reviewed the operator's [initial Blob logging audit capture](01-logging-noncompliant.png). The Corp assignment has effect AuditIfNotExists and evaluates one `Microsoft.Storage/storageAccounts/blobServices` resource named `default`: 0 compliant, 1 noncompliant (0% compliance). This confirms that the intended coverage audit has identified missing qualifying diagnostics for the Blob service before remediation. The screenshot contains no tenant/subscription GUIDs or credentials. Next apply the workload-owned diagnostic setting; verify both re-evaluated coverage and actual data-plane log ingestion separately.

## Diagnostic setting deployment - 2026-12-20

The operator reported a successful workload apply (`1 added, 0 changed, 0 destroyed`). The persistent workload outputs remain present and the temporary validation client is disabled. The Terraform diagnostic setting targets `/blobServices/default`, the separate Security workspace, and the three Blob categories in resource-specific mode. Apply success does not independently establish ingestion or policy compliance. Verify the fresh audit result and live diagnostic configuration, then generate new events with the temporary client and run the [reproducible KQL queries](../../tests/queries/README.md). Local syntax/configuration preparation only; the queries have not yet been executed against Azure.

## Diagnostic coverage verified - 2026-12-20

Independently reviewed [post-remediation compliance](02-logging-compliant.png): the Corp AuditIfNotExists assignment reports 100% compliance for one evaluated Blob service (`default`), compared with zero out of one before remediation. The [live diagnostic configuration](03-diagnostic-settings.png) confirms `diag-corp-blob-security` enables Storage Read, Storage Write and Storage Delete and sends logs to `law-alz-security-weu` in `sub-platform-security`; transaction metrics and unrelated destinations are unselected. The portal screenshot does not display the resource-specific table selection, which will be established by the actual query. Both screenshots are sanitised for portfolio sharing. Compliance proves the configured diagnostic coverage, not successful log delivery.

The optional validation VM has been prepared for a short repeat test using its existing compatible SKU and security configuration; its Terraform dependency now explicitly orders creation after the diagnostic setting. Local opt-in is enabled for a reviewed VM/NIC-only plan; no compute has yet been recreated. Check residual disks from the previous test before applying. Because diagnostic configuration activation/ingestion can be delayed, capture the new client results and timestamps, then remove the VM/NIC after events have been generated and query the central workspace independently. Do not retain paid compute simply while awaiting ingestion.

## Diagnostic destination-type readback - 2026-12-20

The operator's proposed VM plan unexpectedly showed `2 to add, 1 to change, 0 to destroy`: the only in-place change was re-adding the previously configured `log_analytics_destination_type = "Dedicated"` to the Blob diagnostic setting. The observed Terraform refresh did not retain the optional field. Azure Monitor documents that most services select their logging table mode automatically, and the supported Blob service categories all map to `StorageBlobLogs`. Omit this non-persisted optional property in the Terraform configuration rather than using `ignore_changes` or repeatedly applying the same update. The workspace ID, source resource and three required enabled categories are unchanged. Re-plan and verify the actual table through live KQL; do not infer ingestion success or definitively attribute the readback behavior to an Azure API/provider defect from the plan alone.

After omitting the optional destination-type field, the operator provided a successful apply (`2 added, 0 changed, 0 destroyed`). The temporary VM and NIC were recreated with client private IP `10.20.1.4`; the Blob endpoint remains `10.20.2.4`. No diagnostic setting change was reported, corroborating the corrected resource plan. Fresh client execution and Security workspace ingestion remain pending; capture the boot status before removing compute.

## Fresh data-plane events generated - 2026-12-20

The operator supplied the complete repeat-client boot diagnostics after the Blob diagnostic setting was deployed. The DNS and TCP checks passed, authenticated Blob List returned HTTP 200, and the conditional write was denied HTTP 403 `AuthorizationPermissionMismatch`. The final COMPLETE marker confirms both operations executed. See the [sanitised client excerpt](04-fresh-client-validation.txt). These are client-side outcomes, not yet evidence that both records arrived at the central workspace. Reset the temporary VM opt-in to false and review a removal-only plan now; log ingestion is independent of the client continuing to run. Use the KQL queries to verify the fresh central records and detection, allowing for ingestion delay.

## Central data-plane ingestion verified - 2026-12-20

Independently reviewed [StorageBlobLogs query results](05-blob-data-plane-logs.png) in `law-alz-security-weu`. The resource-specific table contains OAuth `ListBlobs` HTTP 200 (`Success`, 22:00:35.363 UTC) and OAuth `PutBlob` HTTP 403 (`AuthorizationPermissionMismatch`, 22:00:35.393 UTC), matching the consecutive outcomes of the repeat validation client. Two later OAuth `ListBlobs` HTTP 403 rows report `AuthorizationFailure`; the unscoped projected view does not identify their precise source or cause, so they are not attributed to the validation identity or a confirmed incident. The capture proves actual central resource-specific Blob log ingestion and correlates with the known client check, but the query did not project the principal or account IDs or explicitly filter the account. Use a scoped detection query to narrow the denied write case. Screenshot fields omit full URI, requester object/tenant IDs, IP addresses and credentials. Confirm repeat compute removal separately.

## Scoped security detection - 2026-12-20

Independently reviewed the [denied-write detection screenshot](06-denied-write-detection.png). The query scopes `_ResourceId` to the Corp workload RG, filters `StorageWrite`, HTTP 403 and `AuthorizationPermissionMismatch`, and aggregates by operation, authentication type and status text. It returned one OAuth `PutBlob` denial at 22:00:35.393 UTC, matching the central ingestion and known authorised negative client test. This is a verified manual detective control and triage signal, not an automatically scheduled alert or confirmed malicious incident. The exact executed query is versioned in [02-blob-denied-write-detection.kql](../../tests/queries/02-blob-denied-write-detection.kql). The capture is suitable for the portfolio without further identifier redaction. Temporary compute removal is not independently confirmed in the provided results.

## Acceptance criteria

1. Deploy the custom definition and assignment; capture the missing Blob diagnostic configuration as Non-compliant before enabling it (if evaluation is available).
2. Deploy the workload diagnostic setting without enabling temporary compute; verify the source child resource, three categories, resource-specific destination and intended Security workspace. Re-evaluate the diagnostic audit after propagation.
3. Generate fresh operations after logging is active using the approved, short-lived private validation client (successful Blob List and denied conditional write via the same managed identity). Avoid broadening access or public exposure.
4. Query `StorageBlobLogs` in the Security workspace; verify both successful list and permission-denied write events, distinguishing HTTP 403 authorization from other failures. Record timestamps, category, operation, status and authentication type without identifiers, tokens or full URIs.
5. Execute a scoped KQL detection query for denied writes and document triage; alert rules are optional and require separate cost review. Remove the temporary validation client and NIC after generating the events; ingestion may be delayed. Confirm residual disks and no unexpected changes.

## References

- [Blob service supported resource logs](https://learn.microsoft.com/en-us/azure/azure-monitor/reference/supported-logs/microsoft-storage-storageaccounts-blobservices-logs)
- [Azure Monitor diagnostic settings](https://learn.microsoft.com/en-us/azure/azure-monitor/platform/diagnostic-settings)
- [StorageBlobLogs schema](https://learn.microsoft.com/en-us/azure/azure-monitor/reference/tables/storagebloblogs)
- [AuditIfNotExists effect](https://learn.microsoft.com/en-us/azure/governance/policy/concepts/effect-audit-if-not-exists)
