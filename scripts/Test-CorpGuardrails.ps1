# Live policy canaries. Run only in the intended owned Corp lab subscription.
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string] $Subscription
)

$ErrorActionPreference = 'Stop'

function Invoke-AzCheckedOutput {
    param([string[]] $CliArguments)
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
    Write-Host "ALZ_CORP_GUARDRAIL: $Message"
}

function Test-ExpectedDenial {
    param($Result, [string] $Label, [string] $Assignment, [string] $Definition)
    if ($Result.ExitCode -eq 0) {
        Write-Result "FAIL $Label unexpectedly allowed; aborting and removing canaries."
        return $false
    }
    if ($Result.Text -match 'RequestDisallowedByPolicy' -and
        $Result.Text -match [regex]::Escape($Assignment) -and
        $Result.Text -match [regex]::Escape($Definition)) {
        Write-Result "PASS $Label RequestDisallowedByPolicy (assignment=$Assignment; definition=$Definition)"
        return $true
    }
    Write-Result "INCONCLUSIVE $Label failed, but the intended policy denial could not be verified."
    return $false
}

if (-not (Get-Command az -ErrorAction SilentlyContinue)) { throw 'Azure CLI is required.' }
$account = Invoke-AzCheckedOutput -CliArguments @('account', 'show', '--subscription', $Subscription, '--only-show-errors', '-o', 'json')
if ($account.ExitCode -ne 0) { throw 'Unable to resolve the requested subscription.' }
$subscriptionInfo = $account.Text | ConvertFrom-Json
if ($subscriptionInfo.state -ne 'Enabled') { throw 'The target subscription is not enabled.' }
$subscriptionId = $subscriptionInfo.id

$suffix = [guid]::NewGuid().ToString('N').Substring(0, 12)
$location = 'westeurope'
$projectTag = 'project=enterprise-azure-secure-landing-zone'
$otherTags = @('environment=lab', 'owner=platform-team', 'purpose=temporary-policy-validation', 'managed-by=validation-script')
$tagAssignment = 'corp-rg-project-tag'
$tagDefinition = 'require-rg-project-tag'
$cases = @(
    @{ Label = 'Missing project tag'; Name = "rg-alz-tag-missing-$suffix"; Tags = $otherTags; Denied = $true },
    @{ Label = 'Incorrect project tag'; Name = "rg-alz-tag-wrong-$suffix"; Tags = @('project=invalid-canary-project') + $otherTags; Denied = $true },
    @{ Label = 'Correct project tag'; Name = "rg-alz-tag-valid-$suffix"; Tags = @($projectTag) + $otherTags; Denied = $false }
)
$attempted = [System.Collections.Generic.List[string]]::new()
$testsPassed = $true
$cleanupPassed = $true
Write-Result "START Subscription=$($subscriptionInfo.name) Region=$location Run=$suffix"

try {
    foreach ($case in $cases) {
        $rg = $case.Name
        $exists = Invoke-AzCheckedOutput -CliArguments @('group', 'exists', '--name', $rg, '--subscription', $subscriptionId, '--only-show-errors', '-o', 'tsv')
        if ($exists.ExitCode -ne 0 -or $exists.Text.Trim() -ne 'false') {
            throw 'Cannot confirm the generated resource group is new; stopping.'
        }
        # Track only unique, confirmed-absent groups immediately before a creation attempt.
        $attempted.Add($rg)
        $create = Invoke-AzCheckedOutput -CliArguments (@('group', 'create', '--name', $rg, '--location', $location, '--subscription', $subscriptionId, '--tags') + $case.Tags + @('--only-show-errors', '-o', 'none'))
        if ($case.Denied) {
            if (-not (Test-ExpectedDenial -Result $create -Label $case.Label -Assignment $tagAssignment -Definition $tagDefinition)) {
                $testsPassed = $false
                break
            }
            continue
        }

        if ($create.ExitCode -ne 0) {
            Write-Result 'FAIL correctly tagged resource group creation did not succeed.'
            $testsPassed = $false
            break
        }
        $show = Invoke-AzCheckedOutput -CliArguments @('group', 'show', '--name', $rg, '--subscription', $subscriptionId, '--only-show-errors', '-o', 'json')
        if ($show.ExitCode -ne 0) { throw 'Could not verify the compliant resource group.' }
        $group = $show.Text | ConvertFrom-Json
        if ($group.tags.project -ne 'enterprise-azure-secure-landing-zone') {
            Write-Result 'FAIL the live resource group project tag did not match the approved value.'
            $testsPassed = $false
            break
        }
        Write-Result 'PASS correctly tagged resource group created and live project tag verified.'

        # Use the compliant group to isolate the networking guardrail. Even an
        # unexpected success creates only an unassociated IP, not a public service.
        $pip = Invoke-AzCheckedOutput -CliArguments (@('network', 'public-ip', 'create', '--name', "pip-alz-canary-$suffix", '--resource-group', $rg, '--subscription', $subscriptionId, '--location', $location, '--sku', 'Standard', '--allocation-method', 'Static', '--version', 'IPv4', '--tags', $projectTag) + $otherTags + @('--only-show-errors', '-o', 'none'))
        if (-not (Test-ExpectedDenial -Result $pip -Label 'Public IP creation' -Assignment 'corp-deny-public-ip' -Definition '6c112d4e-5bc7-47ae-a041-ea2d9dccd749')) {
            $testsPassed = $false
        }
    }
}
finally {
    foreach ($rg in $attempted) {
        $exists = Invoke-AzCheckedOutput -CliArguments @('group', 'exists', '--name', $rg, '--subscription', $subscriptionId, '--only-show-errors', '-o', 'tsv')
        if ($exists.ExitCode -ne 0) {
            Write-Result "FAIL cleanup inventory unavailable for $rg."
            $cleanupPassed = $false
            continue
        }
        if ($exists.Text.Trim() -eq 'true') {
            $delete = Invoke-AzCheckedOutput -CliArguments @('group', 'delete', '--name', $rg, '--subscription', $subscriptionId, '--yes', '--only-show-errors', '-o', 'none')
            $remaining = Invoke-AzCheckedOutput -CliArguments @('group', 'exists', '--name', $rg, '--subscription', $subscriptionId, '--only-show-errors', '-o', 'tsv')
            if ($delete.ExitCode -ne 0 -or $remaining.ExitCode -ne 0 -or $remaining.Text.Trim() -ne 'false') {
                Write-Result "FAIL cleanup not confirmed for $rg."
                $cleanupPassed = $false
            }
        }
        elseif ($exists.Text.Trim() -ne 'false') {
            Write-Result "FAIL cleanup state could not be interpreted for $rg."
            $cleanupPassed = $false
        }
    }
    if ($cleanupPassed) { Write-Result 'PASS all attempted disposable resource groups absent.' }
}

if (-not ($testsPassed -and $cleanupPassed)) { throw 'One or more guardrail checks are incomplete. Review the status before retrying.' }
Write-Result 'COMPLETE all positive/negative policy checks and cleanup passed.'
