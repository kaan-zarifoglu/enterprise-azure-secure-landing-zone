# Naming and Tagging

**Status:** Draft; confirm the organisation code, region and environment during design.

## Naming convention

Use descriptive, consistent names while respecting resource-specific length and character constraints.

| Resource | Example |
|---|---|
| Management group | mg-alz-platform |
| Subscription | sub-platform-connectivity |
| Resource group | rg-alz-connectivity-weu |
| Hub VNet | vnet-alz-hub-weu |
| Workload VNet | vnet-alz-corp-prod-weu |
| Log Analytics workspace | law-alz-management-weu |
| Storage account | stalzstate<unique-suffix> (lowercase alphanumeric, globally unique) |

## Proposed resource tags

| Tag | Example |
|---|---|
| project | enterprise-azure-secure-landing-zone |
| environment | lab |
| owner | platform-team |
| purpose | connectivity |
| managed-by | terraform |

Apply tags only to resources that support them, and consider targeted policy enforcement after the first implementation. Use fictional team labels instead of real employee names.

## Corp resource-group tag governance

The custom Corp assignment initially audits the exact project tag value `enterprise-azure-secure-landing-zone` on resource groups only. Project-owned groups are tagged in their owning Terraform roots. The reviewed inventory identifies the Defender export RG as missing the project tag; the Security root owns its remediation. The automatic `NetworkWatcherRG` is outside the project-owned resource lifecycle and has one narrowly scoped exclusion in the Corp project-tag assignment only (not the security or network guardrails). The exclusion is owned by the platform team and will be reviewed at project assurance and when ownership changes; it is not evidence that the excluded resource passed the tag rule. The T-11 evidence captures the original audit findings and subsequent rollout status.
