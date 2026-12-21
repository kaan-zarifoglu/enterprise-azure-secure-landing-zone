# T-09 - Security Assurance and Traceability

**Control:** CTRL-09

**Requirement:** SEC-09

**Date:** 2026-12-21

**Status:** Partial pass - requirements/control/test/evidence traceability,
selected framework mapping, qualitative risk review, Cost Analysis snapshot
and scoped publication-sensitive content review documented. Formal
risk acceptance, fresh hosted CI and explicit release approval remain separate.

## Assessment scope

Reconcile the nine local security requirements with the nine local controls,
the validation plan, actual test records, architecture views and the
[MCSB v1 mapping](../../docs/mcsb-control-mapping.md). The mapping is not
a formal benchmark audit or certification. Keep historical runtime tests distinct
from current ARM readbacks, operator-provided results and planned controls.

## Results

| Verification | Observed outcome | Result |
|---|---|---|
| Local requirement/control traceability | All nine SEC/CTRL pairs present in the requirement and control registers; all nine controls referenced in the validation plan and MCSB mapping | Pass |
| Selected MCSB objective integrity | Twenty-nine unique v1 objective IDs, official source links and explicit limitations | Pass |
| Selected mapping status | 7 verified within the stated lab scope, 17 partial, 4 gaps/deferred and 1 conditional. These counts describe the selected rows, not coverage of the full MCSB framework. | Pass for status classification, not a compliance score |
| Supporting documentation links | 171 relative Markdown links in eight affected documents checked and resolved at time of review, including the MCSB mapping and updated T-17 evidence | Pass |
| Recent configuration readback | [T-06/T-14](../T-06-network-segmentation/11-corp-security-configuration.txt) 21/21; [T-17](../T-17-cost-governance/01-budget-verification.txt) 4/4; operator-provided live evidence | Pass for tested configuration |
| Qualitative risk review and ownership | Nine scenarios, illustrative residual ratings, proposed role owners and treatment reviewed in the [risk register](../../docs/architecture/threat-and-risk-register.md); only the existing lab operator privilege retention decision is explicitly recorded. | Pass for documented assessment, not formal organisational acceptance |
| Cost review | [T-17 displayed December-to-date project cost snapshot](../T-17-cost-governance/02-cost-analysis-summary.txt), approximately EUR 0.31 from rounded subscription rows; prior inventory confirmed expected validation residues absent. No deletion/new spend approved. | Pass for snapshot review; final charges not verified |
| Publication-sensitive content review | [Publication review](../../docs/publication-review.md): 7 local commits/168 historical text blobs, 61 screenshots and 6 diagram exports, 67 discovered GitHub Actions job logs reviewed by the documented methods; MIT selected, private master link excluded from Git. | Pass for scoped review, not exhaustive secret guarantee |
| Final local candidate review | 54 intended Terraform source files passed formatting, all six roots passed local validation, all 425 relative Markdown links resolved and no sensitive filename candidates identified. Local ignored input formatting not changed. | Pass for checked-in candidate; fresh hosted CI pending |
| Final release disposition | Final private commit/push, fresh hosted CI and owner visibility decision remain pending. No enterprise certification, full test coverage or implied risk acceptance inferred from the review. | Pending |

## Local test traceability

| Local control | Principal and supporting result records |
|---|---|
| CTRL-01 | [T-01](../T-01-management-group-hierarchy/README.md) |
| CTRL-02 | [T-02](../T-02-storage-security-baseline/README.md), [T-10](../T-10-extended-storage-baseline/README.md), [T-11](../T-11-corp-governance-guardrails/README.md), [T-12](../T-12-blob-security-logging/README.md) |
| CTRL-03 | [T-03](../T-03-group-based-rbac/README.md), [T-04](../T-04-private-paas-access/README.md), [T-13](../T-13-security-workspace-rbac/README.md), [T-15](../T-15-github-oidc/README.md), [T-16](../T-16-privileged-access-review/README.md) |
| CTRL-04 | [T-04](../T-04-private-paas-access/README.md), [T-10](../T-10-extended-storage-baseline/README.md), [T-14](../T-14-devsecops-ci/README.md) |
| CTRL-05 | [T-05](../T-05-centralised-monitoring/README.md), [T-12](../T-12-blob-security-logging/README.md), [T-13](../T-13-security-workspace-rbac/README.md) |
| CTRL-06 | [T-06](../T-06-network-segmentation/README.md), [T-11](../T-11-corp-governance-guardrails/README.md) |
| CTRL-07 | [T-07](../T-07-allowed-locations/README.md) |
| CTRL-08 | [T-08](../T-08-terraform-governance-adoption/README.md), [T-14](../T-14-devsecops-ci/README.md), [T-15](../T-15-github-oidc/README.md), [T-17](../T-17-cost-governance/README.md) |
| CTRL-09 | T-09 (this record); [T-14](../T-14-devsecops-ci/README.md), [T-16](../T-16-privileged-access-review/README.md), [T-17](../T-17-cost-governance/README.md) |

The final assessment must preserve the limitations of T-08, T-14, T-15 and
T-16. A read-only identity is not a deployer. A successful CI gate is not proof
of required merge checks. Current residue absence is not evidence of exactly
when historic cleanup happened. Configured budgets are not spend limits.
Traceability has been checked; visual sanitisation of the full publication
set is a separate release gate. No Azure resource or repository visibility
was changed for the assurance review.
