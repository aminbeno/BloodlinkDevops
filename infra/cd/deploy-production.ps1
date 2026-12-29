param([switch]$ApproveProduction)
. (Join-Path $PSScriptRoot 'common.ps1')
if (!$ApproveProduction) { throw 'La validation manuelle est requise avec -ApproveProduction.' }
$state = Read-DeploymentState
if (!$state.staging) { throw 'Aucune version de recette enregistrée.' }
$image = Get-WebImage $state.staging
Invoke-BloodlinkTerraform -Directory $ProdRoot -Arguments @('init')
Invoke-BloodlinkTerraform -Directory $ProdRoot -Arguments @('apply', "-var=web_image=$image")
$state.production = $state.staging
Save-DeploymentState $state
Write-Output "Production déployée : $($state.production)"
