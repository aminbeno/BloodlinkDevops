. (Join-Path $PSScriptRoot 'common.ps1')
$state = Read-DeploymentState
if (!($state.PSObject.Properties.Name -contains 'paused')) { $state | Add-Member -NotePropertyName paused -NotePropertyValue $false }
else { $state.paused = $false }
Save-DeploymentState $state
Write-Output 'Recette automatique réactivée.'
