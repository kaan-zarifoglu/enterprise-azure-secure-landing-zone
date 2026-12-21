# Owner-approved EUR 25/month notification thresholds across four project subscriptions.
# Default is review-only. -Apply requires prior confirmation of EUR billing currency.
# Never queries private Sandbox resources/budgets, never overwrites existing budgets.
[CmdletBinding()]
param(
    [switch]$Apply,
    [switch]$VerifyOnly,
    [switch]$ConfirmBillingCurrencyEUR
)
$ErrorActionPreference = 'Stop'
if ($Apply -and $VerifyOnly) { throw 'Choose either verification or apply, not both.' }
if ($Apply -and -not $ConfirmBillingCurrencyEUR) {
    throw 'Confirm that the billing currency for each of the four project subscriptions is EUR in Cost Management before applying.'
}
function Invoke-AzJson {
    param([string[]]$Arguments)
    $result = & az @Arguments --only-show-errors --output json
    if ($LASTEXITCODE -ne 0) { throw 'Azure CLI query failed; inspect errors privately.' }
    if (-not $result) { throw 'Azure CLI returned no JSON.' }
    $parsed = ConvertFrom-Json -InputObject ($result -join [Environment]::NewLine)
    foreach ($item in @($parsed)) { if ($null -ne $item) { Write-Output $item } }
}
$amounts = [ordered]@{
    'sub-platform-connectivity'=5
    'sub-platform-management'=5
    'sub-platform-security'=5
    'sub-workload-corp-prod'=10
}
$budgetNames = @{
    'sub-platform-connectivity'='budget-alz-connectivity-monthly'
    'sub-platform-management'='budget-alz-management-monthly'
    'sub-platform-security'='budget-alz-security-monthly'
    'sub-workload-corp-prod'='budget-alz-corp-monthly'
}
$account = Invoke-AzJson -Arguments @('account','show')
$accounts = @(Invoke-AzJson -Arguments @('account','list','--all'))
$subscriptions = @{}
foreach ($name in $amounts.Keys) {
    $match = @($accounts | Where-Object { $_.tenantId -eq $account.tenantId -and $_.name -eq $name -and $_.state -eq 'Enabled' })
    if ($match.Count -ne 1) { throw "Expected exactly one enabled project subscription named $name in the active tenant." }
    $id = [Guid]::Empty
    if (-not [Guid]::TryParse([string]$match[0].id,[ref]$id) -or $id -eq [Guid]::Empty) { throw "Invalid subscription ID for $name." }
    $subscriptions[$name] = $id.ToString()
}
if (@($subscriptions.Values | Select-Object -Unique).Count -ne 4) { throw 'Expected four distinct project subscriptions.' }

$api = '2024-08-01'
if ($VerifyOnly) {
    Write-Output 'ALZ_BUDGET_VERIFY: START - read-only, four project subscriptions only'
    $results = foreach ($name in $amounts.Keys) {
        $scope = "/subscriptions/$($subscriptions[$name])"
        $url = "https://management.azure.com$scope/providers/Microsoft.Consumption/budgets/$($budgetNames[$name])?api-version=$api"
        $budget = Invoke-AzJson -Arguments @('rest','--method','get','--subscription',$subscriptions[$name],'--url',$url)
        $alerts = @($budget.properties.notifications.PSObject.Properties | Where-Object {
            $_.Value.enabled -eq $true -and $_.Value.thresholdType -eq 'Actual' -and @($_.Value.contactEmails | Where-Object { $_ }).Count -gt 0
        } | ForEach-Object { [int]$_.Value.threshold } | Sort-Object)
        $currency = $budget.properties.currentSpend.unit
        $valid = $budget.name -eq $budgetNames[$name] -and $budget.properties.amount -eq $amounts[$name] -and $budget.properties.timeGrain -eq 'Monthly' -and ($alerts -join ',') -eq '50,80,100' -and (-not $currency -or $currency -eq 'EUR')
        [pscustomobject]@{
            Subscription=$name
            Budget=$budget.properties.amount
            Currency=if($currency){$currency}else{'Not returned'}
            Period=$budget.properties.timeGrain
            ActualAlerts=($alerts -join ',')
            Expiry=([DateTimeOffset]$budget.properties.timePeriod.endDate).ToString('yyyy-MM-dd')
            Result=if($valid){'PASS'}else{'REVIEW'}
        }
    }
    $results | Format-Table -AutoSize
    if (@($results | Where-Object { $_.Result -ne 'PASS' }).Count -ne 0) { throw 'Budget configuration does not match the reviewed baseline.' }
    Write-Output 'ALZ_BUDGET_VERIFY: PASS all four expected monthly budget amounts and enabled email alert thresholds verified.'
    Write-Output 'Sandbox excluded. Recipient addresses omitted. No changes made. Budget alerts do not stop consumption; delivery not tested.'
    return
}
$start = [DateTime]::UtcNow.ToString('yyyy-MM-01T00:00:00Z')
$end = ([DateTime]::Parse($start)).AddMonths(12).AddDays(-1).ToString('yyyy-MM-ddT00:00:00Z')
$thresholds = @(50,80,100)
Write-Output 'ALZ_BUDGET: REVIEW - monthly EUR alert budgets; no hard spending cap'

# Format all planned budgets together, not raw API data or private recipients.
$plan = foreach ($name in $amounts.Keys) {
    [pscustomobject]@{Subscription=$name;Budget=$budgetNames[$name];AmountEUR=$amounts[$name];Period='Monthly';ActualAlertPercent='50,80,100'}
}
$plan | Format-Table -AutoSize
Write-Output "Start: $start; expiration: $end; total nominal thresholds EUR 25/month across four separate scopes."

function Assert-NoExistingBudgets {
    param([string]$Name)
    $scope = "/subscriptions/$($subscriptions[$Name])"
    $url = "https://management.azure.com$scope/providers/Microsoft.Consumption/budgets?api-version=$api"
    $list = Invoke-AzJson -Arguments @('rest','--method','get','--subscription',$subscriptions[$Name],'--url',$url)
    if ($null -eq $list -or $null -eq $list.PSObject.Properties['value'] -or $list.nextLink) { throw "Incomplete budget inventory for $Name. Review in portal." }
    if (@($list.value | Where-Object { $null -ne $_ }).Count -ne 0) { throw "Existing budget(s) in $Name. No overwrite or duplicate creation authorised; review before proceeding." }
}
foreach ($name in $amounts.Keys) { Assert-NoExistingBudgets -Name $name }
Write-Output 'ALZ_BUDGET: PASS all four project budget inventories empty; Sandbox excluded.'
if (-not $Apply) {
    Write-Output 'REVIEW ONLY: no new budgets or notifications created. Confirm EUR billing currency separately.'
    return
}

# Recipient is entered locally; never stored in tracked code or printed by this script.
$recipient = Read-Host 'Enter your budget notification email locally (do not capture this input in evidence)'
try {
    $address = [System.Net.Mail.MailAddress]::new($recipient)
    if ($address.Address -ne $recipient.Trim()) { throw 'Enter a single email address.' }
} catch { throw 'Invalid budget notification email.' }
$confirmation = Read-Host 'Create the four reviewed budgets and their email alerts? Type CREATE'
if ($confirmation -cne 'CREATE') { Write-Output 'Cancelled; no budgets created.'; return }

# The request body is a short-lived private temp file for Windows PowerShell CLI quoting.
# It contains only budget configuration and the locally supplied email address.
foreach ($name in $amounts.Keys) {
    # Re-check before each mutation so partial/concurrent creations never trigger an intended overwrite.
    Assert-NoExistingBudgets -Name $name
    $notifications = @{}
    foreach ($threshold in $thresholds) {
        $notifications["Actual$threshold"] = @{
            enabled=$true; operator='GreaterThanOrEqualTo'; threshold=$threshold; thresholdType='Actual'; contactEmails=@($address.Address)
        }
    }
    $body = @{properties=@{category='Cost';amount=$amounts[$name];timeGrain='Monthly';timePeriod=@{startDate=$start;endDate=$end};notifications=$notifications}} | ConvertTo-Json -Depth 10 -Compress
    $scope = "/subscriptions/$($subscriptions[$name])"
    $url = "https://management.azure.com$scope/providers/Microsoft.Consumption/budgets/$($budgetNames[$name])?api-version=$api"
    $temp = New-TemporaryFile
    try {
        [IO.File]::WriteAllText($temp.FullName,$body,[Text.UTF8Encoding]::new($false))
        & az rest --method put --subscription $subscriptions[$name] --url $url --body "@$($temp.FullName)" --only-show-errors --output none
        if ($LASTEXITCODE -ne 0) { throw "Budget creation failed for $name. Stop and inspect existing budgets; do not blindly retry." }
    } finally { Remove-Item -LiteralPath $temp.FullName -Force -ErrorAction SilentlyContinue }
    $verified = Invoke-AzJson -Arguments @('rest','--method','get','--subscription',$subscriptions[$name],'--url',$url)
    $actualAlerts = @($verified.properties.notifications.PSObject.Properties | Where-Object { $_.Value.enabled -eq $true -and $_.Value.thresholdType -eq 'Actual' -and $_.Value.contactEmails -contains $address.Address } | ForEach-Object { [int]$_.Value.threshold } | Sort-Object)
    if ($verified.name -ne $budgetNames[$name] -or $verified.properties.amount -ne $amounts[$name] -or $verified.properties.timeGrain -ne 'Monthly' -or ($actualAlerts -join ',') -ne '50,80,100') { throw "Budget readback did not match in $name. Inspect privately; no further changes applied." }
    $currency = $verified.properties.currentSpend.unit
    if ($currency -and $currency -ne 'EUR') { throw "Unexpected billing currency for $name. Stop and review the created budget in portal." }
    Write-Output "ALZ_BUDGET: PASS $name - monthly threshold $($amounts[$name]), actual alert thresholds 50/80/100 verified; recipient omitted."
}
Write-Output 'ALZ_BUDGET: COMPLETE - four subscription budgets created and configuration readback verified. Alerts do not stop Azure consumption. No compute/storage/network changes.'
