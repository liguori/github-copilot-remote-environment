param(
    [Parameter(Mandatory, Position = 0)] [string] $Name
)
. "$PSScriptRoot\common.ps1"
$container = Get-ContainerName $Name
if (@(Get-ManagedContainer $container).Count -ne 0) {
    throw "Container $container already exists."
}
Invoke-Wslc build --tag copilot-env-sdk:1 "$PSScriptRoot"
Invoke-Wslc run --detach --name $container --label 'copilot-env.managed=true' copilot-env-sdk:1
Write-Host "Created $container. Run .\start-env.ps1 $Name -Login to authenticate and start the host."
