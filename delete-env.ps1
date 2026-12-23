param(
    [Parameter(Mandatory, Position = 0)] [string] $Name
)
. "$PSScriptRoot\common.ps1"
$container = Get-ContainerName $Name
if (@(Get-ManagedContainer $container).Count -ne 1) {
    throw "Container $container not found."
}
$state = & wslc inspect --format json $container | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) { throw "Unable to inspect $container." }
if ($state.Config.Labels.'copilot-env.managed' -ne 'true') {
    throw "Container $container is not managed by these scripts."
}
Write-Warning "Permanently deleting $container and all files and credentials inside it."
$answer = Read-Host "Type $container exactly to confirm"
if ($answer -cne $container) { throw 'Deletion cancelled.' }
Invoke-Wslc remove --force $container
Write-Host "Deleted $container. The shared image and remote registrations were not removed."
