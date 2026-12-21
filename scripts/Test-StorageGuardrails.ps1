# Requires a signed-in Azure CLI operator with permission to create/delete a
# disposable resource group and storage accounts in the intended lab workload subscription.
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string] $Subscription
)

$ErrorActionPreference = 'Stop'

function Invoke-AzCheckedOutput {
    param([string[]] $CliArguments)

    # Azure CLI writes expected policy denials to stderr. Capture the native exit
    # code instead of treating every stderr line as a PowerShell exception.
    $ErrorActionPreference = 'Continue'
    $PSNativeCommandUseErrorActionPreference = $false
    $lines = & az @CliArguments 2>&1
    $exitCode = $LASTEXITCODE
    [pscustomobject]@{
        ExitCode = $exitCode
        Text = (($lines | ForEach-Object { $_.ToString() }) -join "`n")
    }
}

function Write-Result {
    param([string] $Message)
    Write-Host "ALZ_GUARDRAIL: $Message"
}

if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    throw 'Azure CLI is required.'
}

$account = Invoke-AzCheckedOutput -CliArguments @('account', 'show', '--subscription', $Subscription, '--only-show-errors', '-o', 'json')
if ($account.ExitCode -ne 0) { throw 'Unable to resolve the requested subscription; verify Azure CLI login.' }
$subscriptionInfo = $account.Text | ConvertFrom-Json
if ($subscriptionInfo.state -ne 'Enabled') { throw 'The target subscription is not enabled.' }
$subscriptionId = $subscriptionInfo.id

$suffix = [guid]::NewGuid().ToString('N').Substring(0, 12)
$rg = "rg-alz-guardrail-test-$suffix"
$location = 'westeurope'
$ownedGroup = $false
$cleanupPassed = $false
$testsPassed = $true

# Only work in a newly created, randomly named group. Never touch real workload data.
$exists = Invoke-AzCheckedOutput -CliArguments @('group', 'exists', '--name', $rg, '--subscription', $subscriptionId, '--only-show-errors', '-o', 'tsv')
if ($exists.ExitCode -ne 0 -or $exists.Text.Trim() -ne 'false') {
    throw 'Could not confirm the disposable resource group is new; stopping.'
}

Write-Result "START Subscription=$($subscriptionInfo.name) Region=$location ResourceGroup=$rg"

try {
    $createGroup = Invoke-AzCheckedOutput -CliArguments @('group', 'create', '--name', $rg, '--location', $location, '--subscription', $subscriptionId, '--tags', 'project=enterprise-azure-secure-landing-zone', 'environment=lab', 'owner=platform-team', 'purpose=temporary-policy-validation', 'managed-by=validation-script', '--only-show-errors', '-o', 'none')
    if ($createGroup.ExitCode -ne 0) { throw 'Unable to create the disposable resource group.' }
    $ownedGroup = $true

    # Even the public-network negative canary has a default-deny network ACL and
    # no bypass, anonymous access, data or allowed public IPs. The second canary
    # disables public network access, and no account keys are requested or used.
    $cases = @(
        @{ Label = 'Public network access'; Name = "stnet$suffix"; Network = 'Enabled'; SharedKey = 'false'; PolicyId = 'b2982f36-99f2-4db5-8eff-283140c09693'; Reference = 'restrict-public-network' },
        @{ Label = 'Shared key access'; Name = "stkey$suffix"; Network = 'Disabled'; SharedKey = 'true'; PolicyId = '8c6a50c6-9ffd-4ae7-986f-5fa6111f9a54'; Reference = 'restrict-shared-key' },
        @{ Label = 'Compliant storage'; Name = "stok$suffix"; Network = 'Disabled'; SharedKey = 'false'; PolicyId = ''; Reference = '' }
    )

    foreach ($case in $cases) {
        $result = Invoke-AzCheckedOutput -CliArguments @(
            'storage', 'account', 'create', '--name', $case.Name, '--resource-group', $rg,
            '--subscription', $subscriptionId, '--location', $location, '--sku', 'Standard_LRS',
            '--kind', 'StorageV2', '--https-only', 'true', '--min-tls-version', 'TLS1_2',
            '--allow-blob-public-access', 'false', '--public-network-access', $case.Network,
            '--allow-shared-key-access', $case.SharedKey, '--default-action', 'Deny', '--bypass', 'None',
            '--tags', 'project=enterprise-azure-secure-landing-zone', 'environment=lab', 'owner=platform-team', 'purpose=temporary-policy-validation', 'managed-by=validation-script',
            '--only-show-errors', '-o', 'none'
        )

        if ($case.PolicyId) {
            if ($result.ExitCode -eq 0) {
                Write-Result "FAIL $($case.Label) unexpectedly allowed; aborting and removing the canaries."
                $testsPassed = $false
                break
            }
            # Do not mistake unrelated authorization, capacity, or policy errors for a pass.
            if ($result.Text -match 'RequestDisallowedByPolicy' -and
                $result.Text -match [regex]::Escape($case.PolicyId) -and
                $result.Text -match 'storage-baseline') {
                Write-Result "PASS $($case.Label) RequestDisallowedByPolicy (reference=$($case.Reference); definition=$($case.PolicyId); assignment=storage-baseline)"
            }
            else {
                Write-Result "INCONCLUSIVE $($case.Label): CLI failed but the intended policy denial could not be verified."
                $testsPassed = $false
            }
        }
        else {
            if ($result.ExitCode -ne 0) {
                Write-Result 'FAIL compliant storage creation did not succeed.'
                $testsPassed = $false
                continue
            }
            $show = Invoke-AzCheckedOutput -CliArguments @('storage', 'account', 'show', '--name', $case.Name, '--resource-group', $rg, '--subscription', $subscriptionId, '--only-show-errors', '-o', 'json')
            if ($show.ExitCode -ne 0) { throw 'Could not verify the compliant storage configuration.' }
            $storage = $show.Text | ConvertFrom-Json
            if ($storage.publicNetworkAccess -eq 'Disabled' -and $storage.allowSharedKeyAccess -eq $false -and
                $storage.allowBlobPublicAccess -eq $false -and $storage.enableHttpsTrafficOnly -eq $true -and
                $storage.minimumTlsVersion -eq 'TLS1_2') {
                Write-Result 'PASS compliant storage created; public network, shared key and anonymous access disabled; HTTPS required; TLS1_2.'
            }
            else {
                Write-Result 'FAIL compliant storage live configuration did not match the requested security settings.'
                $testsPassed = $false
            }
        }
    }
}
finally {
    if ($ownedGroup) {
        # Delete only the group created by this invocation, and wait for confirmation.
        $delete = Invoke-AzCheckedOutput -CliArguments @('group', 'delete', '--name', $rg, '--subscription', $subscriptionId, '--yes', '--only-show-errors', '-o', 'none')
        $remaining = Invoke-AzCheckedOutput -CliArguments @('group', 'exists', '--name', $rg, '--subscription', $subscriptionId, '--only-show-errors', '-o', 'tsv')
        if ($delete.ExitCode -eq 0 -and $remaining.ExitCode -eq 0 -and $remaining.Text.Trim() -eq 'false') {
            $cleanupPassed = $true
            Write-Result 'PASS disposable resource group removed.'
        }
        else {
            Write-Result "FAIL cleanup not confirmed; inspect $rg in $($subscriptionInfo.name)."
        }
    }
}

if (-not ($testsPassed -and $cleanupPassed)) { throw 'One or more guardrail checks are incomplete. Review the results before retrying.' }
Write-Result 'COMPLETE all positive/negative policy checks and cleanup passed.'
