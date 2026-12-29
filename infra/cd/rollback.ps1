param(
    [Parameter(Mandatory)][ValidateSet('staging', 'production')][string]$Environment,
    [Parameter(Mandatory)][string]$Revision,
    [switch]$ApproveProduction
)
. (Join-Path $PSScriptRoot 'common.ps1')
$image = Get-WebImage $Revision
$state = Read-DeploymentState
if ($Environment -eq 'production' -and !$ApproveProduction) { throw 'La validation manuelle est requise avec -ApproveProduction.' }
$directory = if ($Environment -eq 'staging') { $StageRoot } else { $ProdRoot }
$timer = [System.Diagnostics.Stopwatch]::StartNew()
Invoke-BloodlinkTerraform -Directory $directory -Arguments @('apply', "-var=web_image=$image")
$state.$Environment = $Revision
if ($Environment -eq 'staging') {
    if (!($state.PSObject.Properties.Name -contains 'paused')) { $state | Add-Member -NotePropertyName paused -NotePropertyValue $true }
    else { $state.paused = $true }
}
Save-DeploymentState $state
$timer.Stop()
Write-Output "Retour arrière terminé en $([math]::Round($timer.Elapsed.TotalSeconds)) secondes."
