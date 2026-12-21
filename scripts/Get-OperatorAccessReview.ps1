# Read-only access inventory. Run as the intended interactive lab operator.
# No role assignments, memberships, policies or tenant settings are changed.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'

function Invoke-AzJson {
    param([string[]]$Arguments)
    $result = & az @Arguments --only-show-errors --output json
    if ($LASTEXITCODE -ne 0) {
        throw 'Azure CLI query failed; inspect the error privately. No negative access conclusion can be drawn.'
    }
    if (-not $result) { throw 'Azure CLI returned no JSON.' }
    # Windows PowerShell 5.1 can emit a JSON array as one pipeline object.
    # Materialise it first and explicitly emit individual objects in both editions.
    $parsed = ConvertFrom-Json -InputObject ($result -join [Environment]::NewLine)
    foreach ($item in @($parsed)) {
        if ($null -ne $item) { Write-Output $item }
    }
}

$account = Invoke-AzJson -Arguments @('account','show')
if ($account.user.type -ne 'user') { throw 'Use an interactive operator account, not a workload identity.' }
$operatorId = Invoke-AzJson -Arguments @('ad','signed-in-user','show','--query','id')
$parsedId = [Guid]::Empty
if (-not [Guid]::TryParse([string]$operatorId, [ref]$parsedId) -or $parsedId -eq [Guid]::Empty) {
    throw 'Unable to identify the signed-in operator safely.'
}
# Match only the four expected project subscriptions in the active tenant.
$expected = @('sub-platform-connectivity','sub-platform-management','sub-platform-security','sub-workload-corp-prod')
$accounts = @(Invoke-AzJson -Arguments @('account','list','--all'))
$subscriptions = @{}
foreach ($name in $expected) {
    $match = @($accounts | Where-Object { $_.tenantId -eq $account.tenantId -and $_.name -eq $name -and $_.state -eq 'Enabled' })
    if ($match.Count -ne 1) { throw "Expected exactly one enabled lab subscription named $name in the active tenant." }
    $subscriptionGuid = [Guid]::Empty
    if (-not [Guid]::TryParse([string]$match[0].id, [ref]$subscriptionGuid) -or $subscriptionGuid -eq [Guid]::Empty) {
        throw "Azure CLI did not return one valid subscription ID for $name."
    }
    $subscriptions[$name] = $subscriptionGuid.ToString()
}
if (@($subscriptions.Values | Select-Object -Unique).Count -ne 4) { throw 'Expected four distinct project subscriptions.' }

function Get-SafeScopeLabel {
    param([string]$Scope)
    if ($Scope -eq '/') { return 'ARM tenant root /' }
    if ($Scope -match '^/providers/Microsoft.Management/managementGroups/([^/]+)$') {
        if ($Matches[1] -eq $account.tenantId) { return 'Tenant root management group' }
        if ($Matches[1] -in @('enterprise','platform','workloads','sandbox','connectivity','management','security','corp')) {
            return "Management group: $($Matches[1])"
        }
        return 'Other management group (identifier omitted)'
    }
    if ($Scope -match '^/subscriptions/([^/]+)(.*)$') {
        $subId = $Matches[1]; $tail = $Matches[2]
        $subName = $expected | Where-Object { $subscriptions[$_] -eq $subId } | Select-Object -First 1
        if (-not $subName) { return 'Other subscription (identifier omitted)' }
        if (-not $tail) { return "Subscription: $subName" }
        if ($tail -match '^/resourceGroups/[^/]+$') { return "Resource group in $subName (name omitted)" }
        return "Resource in $subName (identifier omitted)"
    }
    return 'Other scope (identifier omitted)'
}

function Show-OperatorRoles {
    param([object[]]$Rows)
    if (@($Rows | Where-Object { $null -ne $_ }).Count -eq 0) {
        Write-Output 'No assignments returned by this successful query (not proof of no effective access).'
        return
    }
    $Rows | ForEach-Object {
        [pscustomobject]@{
            Role = $_.roleDefinitionName
            Scope = Get-SafeScopeLabel -Scope $_.scope
            Assignment = if ($_.principalId -eq $operatorId) { 'Direct' } else { 'Group/other returned principal' }
        }
    } | Sort-Object Scope,Role,Assignment -Unique | Format-Table -AutoSize
}

Write-Output 'ALZ_ACCESS_REVIEW: START - read-only, four expected project subscriptions in active tenant'
Write-Output '--- ARM tenant root (exact scope only) ---'
try {
    $root = @(Invoke-AzJson -Arguments @('role','assignment','list','--scope','/','--fill-principal-name','false') | Where-Object { $_.scope -eq '/' })
    $elevated = @($root | Where-Object { $_.roleDefinitionName -eq 'User Access Administrator' -or $_.roleDefinitionId -match '/18d7d88d-d35e-4fb5-a5c3-7773c20a72d9$' })
    Write-Output "Root assignments (all returned principals): $($root.Count)"
    Write-Output "Root User Access Administrator assignments: $($elevated.Count)"
    Write-Output "Current operator has direct root User Access Administrator: $(@($elevated | Where-Object { $_.principalId -eq $operatorId }).Count -gt 0)"
    Show-OperatorRoles -Rows @($root | Where-Object { $_.principalId -eq $operatorId })
} catch { Write-Output 'INCONCLUSIVE: root scope query failed; do not remove permissions based on this result.' }

Write-Output '--- Operator: Enterprise management group ---'
try {
    $rows = @(Invoke-AzJson -Arguments @('role','assignment','list','--scope','/providers/Microsoft.Management/managementGroups/enterprise','--assignee',$operatorId,'--include-groups','--include-inherited','--fill-principal-name','false'))
    Show-OperatorRoles -Rows $rows
} catch { Write-Output 'INCONCLUSIVE: Enterprise management group role inventory failed.' }

foreach ($name in $expected) {
    Write-Output "--- Operator: $name ---"
    try {
        $rows = @(Invoke-AzJson -Arguments @('role','assignment','list','--subscription',$subscriptions[$name],'--assignee',$operatorId,'--all','--include-groups','--include-inherited','--fill-principal-name','false'))
        Show-OperatorRoles -Rows $rows
    } catch { Write-Output "INCONCLUSIVE: role inventory failed for $name." }
}
Write-Output 'ALZ_ACCESS_REVIEW: COMPLETE - review returned role scope and any INCONCLUSIVE results before changes'
Write-Output 'No RBAC changes performed. This does not evaluate PIM eligibility, deny assignments, conditions, Entra directory roles, or all effective access.'
