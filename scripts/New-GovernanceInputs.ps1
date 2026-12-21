param(
    [string]$Location = 'westeurope'
)

$ErrorActionPreference = 'Stop'
$stack = (Resolve-Path (Join-Path $PSScriptRoot '../terraform/stacks/01-governance')).Path
$target = Join-Path $stack 'terraform.tfvars.json'
if ((Test-Path -LiteralPath $target) -or (Test-Path -LiteralPath (Join-Path $stack 'terraform.tfvars'))) {
    throw 'Governance input file already exists. Review it manually; no existing inputs were overwritten.'
}

# Read-only Azure CLI inventory; keep GUIDs in a gitignored local file.
$tenantOutput = az account show --query tenantId -o tsv
if ($LASTEXITCODE -ne 0 -or -not $tenantOutput) {
    throw 'Azure CLI is not authenticated. Sign in to the intended lab tenant first.'
}
$tenantGuid = [Guid]::Empty
if (-not [Guid]::TryParse(($tenantOutput -join '').Trim(), [ref]$tenantGuid) -or $tenantGuid -eq [Guid]::Empty) {
    throw 'Azure CLI did not return a valid active tenant ID.'
}
$tenantId = $tenantGuid.ToString()
$raw = az account list --all -o json
if ($LASTEXITCODE -ne 0) { throw 'Unable to list subscriptions.' }
# Materialise JSON first, then wrap its elements. Windows PowerShell 5.1 can
# otherwise emit the entire JSON array as one pipeline object.
$parsedAccounts = ConvertFrom-Json -InputObject ($raw -join [Environment]::NewLine)
$accounts = @($parsedAccounts)
$expected = [ordered]@{
    connectivity = 'sub-platform-connectivity'
    management   = 'sub-platform-management'
    security     = 'sub-platform-security'
    corp         = 'sub-workload-corp-prod'
    sandbox      = 'sandbox-dev'
}
$associations = [ordered]@{}
foreach ($key in $expected.Keys) {
    $name = $expected[$key]
    $matchingAccounts = @($accounts | Where-Object {
        $_.tenantId -eq $tenantId -and $_.name -eq $name -and $_.state -eq 'Enabled'
    })
    if ($matchingAccounts.Count -ne 1) {
        throw "Expected exactly one enabled subscription named '$name' in the active tenant. Verify the CLI tenant and subscription list."
    }
    $subscriptionGuid = [Guid]::Empty
    if (-not [Guid]::TryParse([string]$matchingAccounts[0].id, [ref]$subscriptionGuid) -or $subscriptionGuid -eq [Guid]::Empty) {
        throw "Azure CLI did not return a valid subscription ID for '$name'."
    }
    $associations[$key] = $subscriptionGuid.ToString()
    Write-Output "Verified subscription: $name"
}
if (@($associations.Values | Select-Object -Unique).Count -ne 5) {
    throw 'Expected five distinct subscription IDs.'
}
$inputs = [ordered]@{
    tenant_id = $tenantId
    subscription_id = $associations.management
    location = $Location
    subscription_associations = $associations
}
$json = $inputs | ConvertTo-Json -Depth 5
[System.IO.File]::WriteAllText($target, $json + [Environment]::NewLine, [System.Text.UTF8Encoding]::new($false))
Write-Output 'Created terraform.tfvars.json in the governance stack. Keep it private; do not commit it.'
