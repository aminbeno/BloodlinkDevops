param([string]$Revision)
. (Join-Path $PSScriptRoot 'common.ps1')

if (!$Revision) {
    $uri = 'https://api.github.com/repos/aminbeno/BloodlinkDevops/actions/workflows/docker-build.yml/runs?branch=devops%2Fci&status=success&per_page=1'
    $runs = Invoke-RestMethod -Uri $uri -Headers @{ 'User-Agent' = 'BloodLink-CD' }
    if (!$runs.workflow_runs.Count) { throw 'Aucune exécution réussie disponible.' }
    $Revision = $runs.workflow_runs[0].head_sha
}
$image = Get-WebImage $Revision
$state = Read-DeploymentState
if ($state.paused -and !$PSBoundParameters.ContainsKey('Revision')) { Write-Output 'Recette suspendue après retour arrière.'; exit 0 }
if ($state.staging -eq $Revision) { Write-Output "Recette déjà à $Revision"; exit 0 }

Invoke-BloodlinkTerraform -Directory $StageRoot -Arguments @('apply', '-auto-approve', "-var=web_image=$image")
$state.previous = $state.staging
$state.staging = $Revision
Save-DeploymentState $state
Write-Output "Recette déployée : $Revision"
