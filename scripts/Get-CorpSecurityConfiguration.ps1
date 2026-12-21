# Read-only ARM configuration review for T-06 and T-14. No workload calls,
# compute, role changes, state access, or private Sandbox resource queries.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'

function Invoke-AzJson {
    param([string[]]$Arguments)
    $result = & az @Arguments --only-show-errors --output json 2>$null
    if ($LASTEXITCODE -ne 0 -or -not $result) {
        throw 'Azure CLI read failed; review the requested scope privately.'
    }
    $parsed = ConvertFrom-Json -InputObject ($result -join [Environment]::NewLine)
    foreach ($item in @($parsed)) { if ($null -ne $item) { Write-Output $item } }
}

$account = Invoke-AzJson -Arguments @('account','show')
$matches = @(Invoke-AzJson -Arguments @('account','list','--all') |
    Where-Object { $_.tenantId -eq $account.tenantId -and
        $_.name -eq 'sub-workload-corp-prod' -and $_.state -eq 'Enabled' })
$subscription = [Guid]::Empty
if ($matches.Count -ne 1 -or -not [Guid]::TryParse([string]$matches[0].id,[ref]$subscription) -or
    $subscription -eq [Guid]::Empty) {
    throw 'Expected exactly one enabled Corp subscription in the active tenant.'
}
$sub = $subscription.ToString()
$rg = 'rg-alz-corp-prod-weu'
$vnet = 'vnet-alz-corp-prod-weu'
$results = New-Object 'System.Collections.Generic.List[object]'

function Add-Check {
    param([string]$Control,[bool]$Pass,[string]$Expected)
    $status = if ($Pass) { 'PASS' } else { 'FAIL' }
    $results.Add([pscustomobject]@{Check=$Control;Result=$status;Expected=$Expected})
}
function Add-Inconclusive {
    param([string]$Control)
    $results.Add([pscustomobject]@{Check=$Control;Result='INCONCLUSIVE';Expected='Read failed or unexpected response'})
}
function Test-Set {
    param([object[]]$Actual,[string[]]$Expected)
    $values = @($Actual | Where-Object { $null -ne $_ -and [string]$_ -ne '' } |
        ForEach-Object { [string]$_ } | Sort-Object -Unique)
    $wanted = @($Expected | Sort-Object -Unique)
    return ($values.Count -eq $wanted.Count -and ($values -join '|') -eq ($wanted -join '|'))
}
function Test-ExplicitFalse {
    param($Value)
    return ($Value -is [bool] -and $Value -eq $false)
}

# Discover only the known project's account inside the exact Corp RG.
# Use the ARM read API through az storage account show, never list keys.
try {
    $accounts = @(Invoke-AzJson -Arguments @('storage','account','list','--subscription',$sub,'--resource-group',$rg))
    $candidates = @($accounts | Where-Object { $_.name -match '^stalzcorpprod[0-9a-f]{8}$' -and
        $_.tags.project -eq 'enterprise-azure-secure-landing-zone' })
    if ($candidates.Count -ne 1) { throw 'Expected one project workload storage account.' }
    $storage = Invoke-AzJson -Arguments @('storage','account','show','--subscription',$sub,'--resource-group',$rg,'--name',$candidates[0].name)
    if ($null -eq $storage.networkRuleSet) { throw 'Missing networkRuleSet.' }
    Add-Check 'Storage public network access' ($storage.publicNetworkAccess -eq 'Disabled') 'Disabled'
    Add-Check 'Storage anonymous Blob access' (Test-ExplicitFalse $storage.allowBlobPublicAccess) 'False'
    Add-Check 'Storage shared-key access' (Test-ExplicitFalse $storage.allowSharedKeyAccess) 'False'
    Add-Check 'Storage secure transfer and TLS' ($storage.enableHttpsTrafficOnly -eq $true -and $storage.minimumTlsVersion -eq 'TLS1_2') 'HTTPS only; TLS1_2'
    Add-Check 'Storage ACL default' ($storage.networkRuleSet.defaultAction -eq 'Deny') 'Deny'
    Add-Check 'Storage ACL bypass' ($storage.networkRuleSet.bypass -eq 'None') 'None'
    $acl = $storage.networkRuleSet
    $allowEntries = @(@($acl.ipRules) + @($acl.virtualNetworkRules) + @($acl.resourceAccessRules) + @($acl.ipv6Rules) |
        Where-Object { $null -ne $_ })
    $requiredLists = $null -ne $acl.PSObject.Properties['ipRules'] -and
        $null -ne $acl.PSObject.Properties['virtualNetworkRules']
    if (-not $requiredLists) { Add-Inconclusive 'Storage ACL allow lists' }
    else { Add-Check 'Storage ACL allow lists' ($allowEntries.Count -eq 0) 'No returned IP/VNet/resource exceptions' }
} catch { Add-Inconclusive 'Corp Storage account configuration' }

$definitions = @(
    @{ Subnet='snet-workload'; Nsg='nsg-alz-corp-workload-weu'; Prefix='10.20.1.0/24'; Rules=@(
        @{ Name='Allow-HTTPS-To-PrivateEndpoints'; Priority=100; Direction='Outbound'; Access='Allow'; Protocol='Tcp'; Source='10.20.1.0/24'; Destination='10.20.2.0/24'; Port='443' },
        @{ Name='Deny-All-Outbound'; Priority=4096; Direction='Outbound'; Access='Deny'; Protocol='*'; Source='*'; Destination='*'; Port='*' },
        @{ Name='Deny-All-Inbound'; Priority=4096; Direction='Inbound'; Access='Deny'; Protocol='*'; Source='*'; Destination='*'; Port='*' }
    ) },
    @{ Subnet='snet-private-endpoints'; Nsg='nsg-alz-corp-private-endpoints-weu'; Prefix='10.20.2.0/24'; Rules=@(
        @{ Name='Allow-HTTPS-From-Workload'; Priority=100; Direction='Inbound'; Access='Allow'; Protocol='Tcp'; Source='10.20.1.0/24'; Destination='10.20.2.0/24'; Port='443' },
        @{ Name='Deny-All-Inbound'; Priority=4096; Direction='Inbound'; Access='Deny'; Protocol='*'; Source='*'; Destination='*'; Port='*' }
    ) }
)

foreach ($definition in $definitions) {
    $label = $definition.Subnet
    try {
        $subnet = Invoke-AzJson -Arguments @('network','vnet','subnet','show','--subscription',$sub,'--resource-group',$rg,'--vnet-name',$vnet,'--name',$label)
        $expectedNsg = "/subscriptions/$sub/resourceGroups/$rg/providers/Microsoft.Network/networkSecurityGroups/$($definition.Nsg)"
        Add-Check "$label CIDR" (Test-Set -Actual (@($subnet.addressPrefix) + @($subnet.addressPrefixes)) -Expected @($definition.Prefix)) $definition.Prefix
        Add-Check "$label NSG association" ($subnet.networkSecurityGroup.id -eq $expectedNsg) $definition.Nsg
        Add-Check "$label default outbound" (Test-ExplicitFalse $subnet.defaultOutboundAccess) 'Disabled'
        if ($label -eq 'snet-private-endpoints') {
            Add-Check 'Private endpoint network policies' ($subnet.privateEndpointNetworkPolicies -eq 'NetworkSecurityGroupEnabled') 'NetworkSecurityGroupEnabled'
        }
    } catch { Add-Inconclusive "$label subnet configuration" }
    try {
        $nsg = Invoke-AzJson -Arguments @('network','nsg','show','--subscription',$sub,'--resource-group',$rg,'--name',$definition.Nsg)
        if ($null -eq $nsg.PSObject.Properties['securityRules']) { throw 'Missing custom security rules.' }
        $rules = @($nsg.securityRules | Where-Object { $null -ne $_ })
        Add-Check "$label custom rule count" ($rules.Count -eq $definition.Rules.Count) ([string]$definition.Rules.Count)
        foreach ($expected in $definition.Rules) {
            $matching = @($rules | Where-Object { $_.name -eq $expected.Name })
            $pass = $false
            if ($matching.Count -eq 1) {
                $rule = $matching[0]
                $pass = $rule.priority -eq $expected.Priority -and $rule.direction -eq $expected.Direction -and
                    $rule.access -eq $expected.Access -and $rule.protocol -eq $expected.Protocol -and
                    (Test-Set -Actual (@($rule.sourceAddressPrefix) + @($rule.sourceAddressPrefixes)) -Expected @($expected.Source)) -and
                    (Test-Set -Actual (@($rule.destinationAddressPrefix) + @($rule.destinationAddressPrefixes)) -Expected @($expected.Destination)) -and
                    (Test-Set -Actual (@($rule.sourcePortRange) + @($rule.sourcePortRanges)) -Expected @('*')) -and
                    (Test-Set -Actual (@($rule.destinationPortRange) + @($rule.destinationPortRanges)) -Expected @($expected.Port)) -and
                    @(@($rule.sourceApplicationSecurityGroups) + @($rule.destinationApplicationSecurityGroups) |
                        Where-Object { $null -ne $_ }).Count -eq 0
            }
            Add-Check "$label $($expected.Name)" $pass "$($expected.Priority) $($expected.Direction) $($expected.Access) $($expected.Protocol)/$($expected.Port)"
        }
    } catch { Add-Inconclusive "$label NSG rule configuration" }
}

Write-Output 'ALZ_CORP_CONFIG: READ-ONLY - one project subscription; identifiers omitted'
$results | Format-Table -AutoSize
$failed = @($results | Where-Object Result -ne 'PASS')
if ($failed.Count -gt 0) {
    Write-Output 'ALZ_CORP_CONFIG: REVIEW - one or more failed/inconclusive configuration checks; no changes made.'
    exit 1
}
Write-Output 'ALZ_CORP_CONFIG: PASS - tested Storage ACLs, subnet associations, endpoint NSG policies and custom rules match the lab baseline.'
Write-Output 'Configuration readback only: no traffic, data-plane, effective-route or RBAC test; no resource changes.'
