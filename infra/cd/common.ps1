$ErrorActionPreference = 'Stop'
$script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$script:StageRoot = Join-Path $script:RepoRoot 'infra/terraform/azure'
$script:ProdRoot = Join-Path $script:RepoRoot 'infra/terraform/azure-production'
$script:StatePath = Join-Path $PSScriptRoot 'deployment-state.json'

function Get-TerraformExecutable {
    $command = Get-Command terraform -ErrorAction SilentlyContinue
    if ($command) { return $command.Source }
    $package = Get-ChildItem "$env:LOCALAPPDATA/Microsoft/WinGet/Packages/Hashicorp.Terraform*" -Filter terraform.exe -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    if (!$package) { throw 'Terraform est introuvable.' }
    return $package.FullName
}

function Invoke-BloodlinkTerraform {
    param([string]$Directory, [string[]]$Arguments)
    $cliPath = 'C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin'
    if (Test-Path $cliPath) { $env:Path = "$cliPath;$env:Path" }
    $terraform = Get-TerraformExecutable
    & $terraform "-chdir=$Directory" @Arguments
    if ($LASTEXITCODE -ne 0) { throw "Terraform a échoué ($LASTEXITCODE)." }
}

function Read-DeploymentState {
    if (Test-Path $script:StatePath) {
        return Get-Content -Raw -LiteralPath $script:StatePath | ConvertFrom-Json
    }
    return [pscustomobject]@{ staging = $null; previous = $null; production = $null; paused = $false }
}

function Save-DeploymentState {
    param($State)
    $State | ConvertTo-Json | Set-Content -LiteralPath $script:StatePath -Encoding UTF8
}

function Get-WebImage {
    param([string]$Revision)
    if ($Revision -notmatch '^[0-9a-f]{40}$') { throw 'Une révision Git complète de 40 caractères est requise.' }
    return "ghcr.io/aminbeno/bloodlink-web:$Revision"
}
