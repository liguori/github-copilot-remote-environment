param(
    [Parameter(Mandatory, Position = 0)] [string] $Name,
    [switch] $Login,
    [switch] $Tunnel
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
if (-not $state.State.Running) { Invoke-Wslc start $container }
if ($Login) { Invoke-Wslc exec -it $container copilot login --device-code }
& wslc exec $container pgrep -f '^copilot --host-environment ' *> $null
if ($LASTEXITCODE -ne 0) {
    & wslc exec --detach $container sh -c 'exec copilot --host-environment "$1" > "$HOME/copilot-host.log" 2>&1' sh $container
    if ($LASTEXITCODE -ne 0) {
        & wslc exec $container cat /home/developer/copilot-host.log
        throw "Copilot host did not start. If necessary, retry with -Login."
    }
}
Start-Sleep -Seconds 3
& wslc exec $container pgrep -f '^copilot --host-environment ' *> $null
if ($LASTEXITCODE -ne 0) {
    & wslc exec $container cat /home/developer/copilot-host.log
    throw "Copilot host did not start. If necessary, retry with -Login."
}
Write-Host "Host process started. Check the log with: wslc exec $container cat /home/developer/copilot-host.log"
Write-Host "Host availability in the Copilot app and automatic opening in VS Code are not guaranteed."
if ($Tunnel) {
    Write-Host "The tunnel requires sign-in and acceptance of the VS Code Server license; it remains active while this command is open."
    Invoke-Wslc exec -it $container code tunnel --name $container
}
