# T-06 - Network Connectivity and Segmentation

**Control:** CTRL-06  
**Requirement:** SEC-06  
**Status:** Pass for the tested network path and current Corp configuration. Hub/spoke foundations and Connected peerings verified. Actual client TCP/443 connection succeeded and TCP/80 timed out; Network Watcher confirmed the intended workload NSG allow, outbound deny and simulated inbound SSH deny rules. Operator-provided live ARM readback passed all 21 combined T-06/T-14 checks, including both subnet NSG associations, exact custom rules, disabled default outbound access and endpoint NSG policies. Independent endpoint runtime enforcement and broader effective routes remain untested.

## Hub foundation - 2026-12-20

| Resource | Configuration |
|---|---|
| Resource group | `rg-alz-connectivity-weu` in Connectivity subscription |
| Hub VNet | `vnet-alz-hub-weu`, `10.10.0.0/16` |
| Subnet | `snet-shared-services`, `10.10.1.0/24`, default outbound access disabled in Terraform |
| State key | `04-connectivity.terraform.tfstate` |

The operator supplied the successful three-resource apply summary, and local Terraform configuration and formatting validation passed. Capture the deployed configuration and verify the separate remote state blob. No Firewall, Gateway, NSG, peering or workload has yet been evidenced. An empty private subnet does not establish traffic enforcement.

## Corp spoke foundation - 2026-12-20

The operator supplied the successful four-resource apply summary and outputs for the Corp spoke `vnet-alz-corp-prod-weu` (`10.20.0.0/16`), its resource group, workload subnet (`10.20.1.0/24`) and private endpoint subnet (`10.20.2.0/24`). Both subnet definitions disable implicit default outbound access. Next capture spoke configuration and establish bidirectional peering before testing network controls. No tag or IP address allocation alone proves effective traffic isolation.

The bidirectional cross-subscription peering plan was independently reviewed and correctly proposes two additions with no VNet modifications or deletions. The default Corp provider and aliased Connectivity provider target the correct subscriptions. Direct VNet traffic is permitted; forwarded traffic, gateway transit and remote gateway usage are intentionally disabled because no transit appliance or gateway is implemented. These settings are configuration evidence only; effective traffic still requires NSG and route testing. Apply and Connected-state verification pending.

The operator supplied the successful two-resource peering apply summary without updates or deletions. Verify Connected on both sides before claiming established peering.

## Evidence plan

| File | Expected content |
|---|---|
| [01-hub-vnet.png](01-hub-vnet.png) | Captured and reviewed: Hub VNet, Connectivity subscription, West Europe and `10.10.0.0/16`. |
| [02-hub-shared-services-subnet.png](02-hub-shared-services-subnet.png) | Captured and reviewed: shared-services subnet `10.10.1.0/24`; default outbound setting recorded in Terraform rather than visible in this screenshot. |
| [03-connectivity-state-blob.png](03-connectivity-state-blob.png) | Captured and reviewed: all five operational stack state blobs (including Connectivity and Corp), Microsoft Entra authentication; no state contents exposed. |
| [04-corp-spoke-vnet.png](04-corp-spoke-vnet.png) | Captured and reviewed: Corp subscription, West Europe and non-overlapping `10.20.0.0/16`. |
| [05-corp-spoke-subnets.png](05-corp-spoke-subnets.png) | Captured and reviewed: workload `10.20.1.0/24` and private endpoints `10.20.2.0/24`; default outbound setting recorded in Terraform rather than visible in the list. |
| [06-vnet-peering-connected.png](06-vnet-peering-connected.png) | Updated and reviewed: independent CLI queries show both `peer-hub-to-corp` and `peer-corp-to-hub` as Connected. |

## Evidence review - 2026-12-20

All six existing captures have been reviewed. The network layout and all five separate operational state blobs match the design; subscription and VNet identifiers are redacted. The updated CLI capture confirms both peerings report Connected. The explicit default-outbound setting is recorded in Terraform; an additional sanitised Azure configuration query is optional. NSG association, allow/deny flows and private endpoint access remain separate pending tests.

## NSG configuration review

The two NSG resources, five custom rules, two subnet associations and NSG-specific private endpoint network policy have been implemented in Terraform according to the documented subnet security matrix. Formatting and `terraform validate` passed. Plan, deployment and actual traffic verification are pending; configuration alone does not establish enforcement.

The operator supplied the subsequent plan. It shows `4 to add, 1 to change, 0 to destroy`, correct TCP/443 allow rules from `10.20.1.0/24` to `10.20.2.0/24`, the explicit deny rules, associations to the respective subnets and an in-place endpoint policy update from `Disabled` to `NetworkSecurityGroupEnabled`. No VNet, subnet or peering replacement is planned. Apply and runtime tests pending.

The operator supplied the successful apply summary (`4 added, 1 changed, 0 destroyed`). The NSG configuration is deployed per operator; capture `07-workload-nsg.png` (rules and subnet), `08-private-endpoint-nsg.png` (rules and subnet) and `09-private-endpoint-network-policy.png` (NSG policies enabled on endpoint subnet). Actual traffic enforcement remains pending until private PaaS and a test client exist.

Later capture spoke address/subnet configuration, both peering directions and positive/negative NSG/route tests. Document private PaaS access separately under T-04. Do not claim inspected traffic unless Firewall and routing were implemented and verified.

## Runtime client verification - 2026-12-20

The operator's temporary private validation VM (`10.20.1.4`) successfully connected to the Blob private endpoint (`10.20.2.4`) on TCP/443; TCP/80 timed out. Authenticated HTTPS Blob List also succeeded. See [T-04 runtime output](../T-04-private-paas-access/01-runtime-validation.txt). This verifies the actual tested path and negative connection outcome. Network Watcher IP flow verification remains pending to attribute the allow/deny decisions to the workload NSG, and other lateral/inbound paths have not yet been independently verified. Capture the effective NSG configuration and rule evaluation before deleting the test VM.

## Network Watcher rule verification - 2026-12-20

Independently reviewed the operator's [IP flow verification screenshot](10-ip-flow-verification.png). All three configured workload NSG rule evaluations returned the intended result:

| Evaluated flow | Decision | Matching rule |
|---|---|---|
| Outbound `10.20.1.4:49152` to `10.20.2.4:443` | Allow | `Allow-HTTPS-To-PrivateEndpoints` |
| Outbound `10.20.1.4:49152` to `10.20.2.4:80` | Deny | `Deny-All-Outbound` |
| Inbound `10.10.1.4:49152` to `10.20.1.4:22` | Deny | `Deny-All-Inbound` |

The first two evaluations corroborate the observed client connection outcomes. The third is a simulated rule evaluation, not an actual connection from a deployed Hub VM. These tests target the validation VM and its workload NSG, not an independent evaluation of the remote private endpoint subnet NSG. Remaining subnet/NSG configuration captures and any broader route/lateral tests should be explicitly scoped. The screenshot originally required local username/path redaction; the current committed image was visually rechecked on 2026-12-21 and the personal path prefix is masked.

## Final configuration readback preparation - 2026-12-21

The read-only `scripts/Get-CorpSecurityConfiguration.ps1` checks both subnet
CIDRs, exact associated NSGs, disabled default outbound access, private endpoint
NSG policy setting, custom rule count and rule properties. It also checks
the T-14 workload Storage ACL configuration. Mocked expected, drift and failed
query scenarios passed; live readback and sanitised output remain pending.
Configuration readback does not establish a new runtime test or independently
demonstrate endpoint enforcement. The removed validation VM is not redeployed.

## Live configuration readback - 2026-12-21

The operator ran the read-only script in the authenticated Azure CLI session
and supplied the [sanitised transcript](11-corp-security-configuration.txt).
All 21 checks passed (14 network configuration checks and seven Storage
security checks). The reviewed result confirms both CIDRs, exact NSG associations,
disabled default outbound access, enabled endpoint NSG-specific network
policies, three expected workload custom rules and two expected private endpoint
custom rules, with matching rule properties and priorities. This is live
management-plane configuration evidence supplied by the operator and reviewed
against the script and Terraform baseline; live Azure CLI execution was
operator-performed, not independently repeated. This closes the missing configuration verification
scope, not additional data-plane, route, RBAC or endpoint enforcement tests.
No new VM or resource change was required. T-04 and the historical T-06 runtime
and Network Watcher results remain separately scoped.
