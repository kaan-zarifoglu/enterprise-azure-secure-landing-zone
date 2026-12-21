param(
    [switch]$FormatOnly,
    [switch]$SkipInit
)

$ErrorActionPreference = 'Stop'
$terraformRoot = (Resolve-Path (Join-Path $PSScriptRoot '../terraform')).Path

function Invoke-Terraform {
    param([string[]]$Arguments)
    & terraform @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "Terraform failed: $($Arguments -join ' ')"
    }
}

if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
    throw 'Terraform was not found on PATH.'
}

Invoke-Terraform -Arguments @('fmt', '-check', '-recursive', $terraformRoot)

if ($FormatOnly) {
    Write-Output 'Terraform formatting check passed.'
    return
}

$roots = @((Join-Path $terraformRoot 'bootstrap'))
$roots += @(Get-ChildItem -LiteralPath (Join-Path $terraformRoot 'stacks') -Directory |
    Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'versions.tf') } |
    Sort-Object Name |
    ForEach-Object { $_.FullName })

foreach ($root in $roots) {
    Write-Output "Validating: $(Split-Path $root -Leaf)"
    Push-Location -LiteralPath $root
    try {
        # Skip initialisation for already-installed local deployment roots.
        # This leaves their backend configuration untouched.
        if (-not $SkipInit) {
            Invoke-Terraform -Arguments @('init', '-backend=false', '-input=false', '-lockfile=readonly')
        }
        Invoke-Terraform -Arguments @('validate', '-no-color')
    } finally {
        Pop-Location
    }
}
Write-Output 'Terraform validation completed.'
