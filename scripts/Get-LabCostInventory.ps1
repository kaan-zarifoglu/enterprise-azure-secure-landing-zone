# Read-only subscription resource, residual disk and budget inventory.
# No resources are created, stopped, deleted or updated. No budget is changed.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'

function Invoke-AzJson {
    param([string[]]$Arguments)
    $result = & az @Arguments --only-show-errors --output json
    if ($LASTEXITCODE -ne 0) { throw 'Azure CLI query failed; inspect any error privately.' }
    if (-not $result) { throw 'Azure CLI returned no JSON.' }
    $parsed = ConvertFrom-Json -InputObject ($result -join [Environment]::NewLine)
    foreach ($item in @($parsed)) { if ($null -ne $item) { Write-Output $item } }
}

$account = Invoke-AzJson -Arguments @('account','show')
$expected = @('sub-platform-connectivity','sub-platform-management','sub-platform-security','sub-workload-corp-prod')
$accounts = @(Invoke-AzJson -Arguments @('account','list','--all'))
$subscriptions = @{}
foreach ($name in $expected) {
    $match = @($accounts | Where-Object { $_.tenantId -eq $account.tenantId -and $_.name -eq $name -and $_.state -eq 'Enabled' })
    if ($match.Count -ne 1) { throw "Expected exactly one enabled lab subscription named $name in the active tenant." }
    $id = [Guid]::Empty
    if (-not [Guid]::TryParse([string]$match[0].id,[ref]$id) -or $id -eq [Guid]::Empty) { throw "Invalid subscription ID for $name." }
    $subscriptions[$name] = $id.ToString()
}
if (@($subscriptions.Values | Select-Object -Unique).Count -ne 4) { throw 'Expected four distinct subscriptions.' }

$knownGroups = @{
    'sub-platform-connectivity' = @('rg-alz-connectivity-weu')
    'sub-platform-management' = @('rg-alz-management-weu','rg-alz-tfstate-weu')
    'sub-platform-security' = @('rg-alz-security-weu')
    'sub-workload-corp-prod' = @('rg-alz-corp-prod-weu','rg-alz-corp-security-export-weu')
}
function Get-GroupLabel {
    param([string]$Subscription,[string]$Name,[object]$Tags)
    if ($Name -in $knownGroups[$Subscription]) { return $Name }
    if ($Name -eq 'NetworkWatcherRG') { return 'NetworkWatcherRG (service-managed)' }
    if ($Name -eq 'rg-policy-test-weu' -or $Name -match '^rg-alz-(guardrail-test|tag-(missing|wrong|valid))-[a-zA-Z0-9-]+$') {
        return "$Name (temporary candidate; verify ownership)"
    }
    if ($Tags -and ($Tags.project -eq 'enterprise-azure-secure-landing-zone' -or $Tags.purpose -match 'temporary.*validation|temporary.*test')) {
        return 'Other project-tagged group (name omitted; review locally)'
    }
    return 'Other/unclassified group (name omitted; do not delete)'
}

Write-Output 'ALZ_COST_INVENTORY: START - read-only, four expected project subscriptions in active tenant'
foreach ($name in $expected) {
    $sub = $subscriptions[$name]
    Write-Output "`n--- $name ---"
    $groupMap = @{}
    try {
        $groups = @(Invoke-AzJson -Arguments @('group','list','--subscription',$sub,'--query','[].{name:name,tags:tags}'))
        foreach ($g in $groups) { $groupMap[$g.name] = Get-GroupLabel -Subscription $name -Name $g.name -Tags $g.tags }
        Write-Output "Resource groups: $($groups.Count)"
        $groupMap.Values | Group-Object | Sort-Object Name | ForEach-Object {
            [pscustomobject]@{Group=$_.Name;Count=$_.Count}
        } | Format-Table -AutoSize
    } catch { Write-Output 'INCONCLUSIVE: resource-group inventory failed.' }
    try {
        $resources = @(Invoke-AzJson -Arguments @('resource','list','--subscription',$sub,'--query','[].{id:id,name:name,type:type,resourceGroup:resourceGroup}'))
        Write-Output "ARM resources: $($resources.Count) (visible inventory; not a billing report)"
        $rows = foreach ($r in $resources) {
            $label = if ($r.resourceGroup -and $groupMap.ContainsKey($r.resourceGroup)) { $groupMap[$r.resourceGroup] } else { 'Group unclassified (name omitted)' }
            [pscustomobject]@{Group=$label;Type=$r.type}
        }
        $rows | Group-Object Group,Type | Sort-Object Name | ForEach-Object {
            [pscustomobject]@{Group=$_.Group[0].Group;Type=$_.Group[0].Type;Count=$_.Count}
        } | Format-Table -AutoSize
        $validation = @($resources | Where-Object { $_.name -in @('vm-alz-corp-validation-weu','nic-alz-corp-validation-weu') })
        Write-Output "Named validation VM/NIC visible: $($validation.Count)"
        $validation | Select-Object name,type | Format-Table -AutoSize
        if ($name -eq 'sub-workload-corp-prod') {
            try {
                $corpNics = @($resources | Where-Object { $_.type -eq 'Microsoft.Network/networkInterfaces' -and $_.resourceGroup -eq 'rg-alz-corp-prod-weu' })
                $peNics = @(Invoke-AzJson -Arguments @('network','private-endpoint','show','--subscription',$sub,'--resource-group','rg-alz-corp-prod-weu','--name','pe-alz-corp-blob-weu','--query','networkInterfaces[].id'))
                if ($peNics.Count -eq 0) { throw 'No linked interface IDs returned.' }
                $linked = @($corpNics | Where-Object { $_.id -in $peNics })
                $other = @($corpNics | Where-Object { $_.id -notin $peNics })
                Write-Output "Corp workload NICs linked to the known private endpoint: $($linked.Count)"
                Write-Output "Other visible Corp workload NICs (review, not automatically orphaned): $($other.Count)"
            } catch { Write-Output 'INCONCLUSIVE: could not independently map the Corp private-endpoint interfaces.' }
        }
    } catch { Write-Output 'INCONCLUSIVE: ARM resource inventory failed.' }
    try {
        # Documented subscription-wide Compute ARM API; independent of CLI disk-list variants.
        $diskResult = Invoke-AzJson -Arguments @('rest','--method','get','--subscription',$sub,'--url',"https://management.azure.com/subscriptions/$sub/providers/Microsoft.Compute/disks?api-version=2025-01-02")
        if ($null -eq $diskResult -or $null -eq $diskResult.PSObject.Properties['value']) { throw 'Unexpected disk response.' }
        if ($diskResult.nextLink) { Write-Output 'INCONCLUSIVE: disk listing has additional pages; inspect in portal.' }
        $disks = @($diskResult.value | Where-Object { $null -ne $_ })
        Write-Output "Managed disks returned: $($disks.Count)"
        foreach ($disk in $disks) {
            $rg = if ($disk.id -match '/resourceGroups/([^/]+)/') { $Matches[1] } else { $null }
            $label = if ($rg -and $groupMap.ContainsKey($rg)) { $groupMap[$rg] } else { 'Group unclassified (name omitted)' }
            $diskLabel = if ($disk.name -match '^vm-alz-corp-validation-weu[_-]') { 'Validation VM disk candidate' } else { 'Disk name omitted' }
            [pscustomobject]@{Group=$label;Disk=$diskLabel;State=$disk.properties.diskState;AttachedOrManaged=[bool]($disk.managedBy -or @($disk.managedByExtended | Where-Object { $_ }).Count -gt 0)} | Format-Table -AutoSize
        }
    } catch { Write-Output 'INCONCLUSIVE: managed-disk inventory failed.' }
    try {
        $budget = Invoke-AzJson -Arguments @('rest','--method','get','--subscription',$sub,'--url',"https://management.azure.com/subscriptions/$sub/providers/Microsoft.Consumption/budgets?api-version=2024-08-01")
        if ($null -eq $budget -or $null -eq $budget.PSObject.Properties['value']) { throw 'Unexpected budget response.' }
        $budgets = @($budget.value | Where-Object { $null -ne $_ })
        if ($budget.nextLink) { Write-Output 'INCONCLUSIVE: budget listing has additional pages; inspect in portal.' }
        Write-Output "Subscription budgets returned: $($budgets.Count)"
        foreach ($b in $budgets) {
            $notifications = @($b.properties.notifications.PSObject.Properties | Where-Object { $_.Value.enabled -eq $true })
            [pscustomobject]@{Amount=$b.properties.amount;Currency=$b.properties.currentSpend.unit;Period=$b.properties.timeGrain;EnabledNotifications=$notifications.Count} | Format-Table -AutoSize
        }
    } catch { Write-Output 'INCONCLUSIVE: budget inventory failed or is unsupported for this subscription offer; check Cost Management in the portal.' }
}
Write-Output "`nALZ_COST_INVENTORY: COMPLETE - review INCONCLUSIVE results and candidate ownership before changes"
Write-Output 'Sandbox is explicitly excluded from all resource, disk and budget queries. No charges calculated, no resource or budget changed. Budget alerts do not stop consumption; data and charges can lag inventory.'
