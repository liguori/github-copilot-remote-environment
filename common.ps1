$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

function Get-ContainerName([string] $Name) {
    if ($Name -cnotmatch '^[a-z0-9][a-z0-9-]{0,40}$') {
        throw 'The name must contain only lowercase letters, numbers, and hyphens, and must start with a letter or number (maximum 41 characters).'
    }
    return "copilot-env-$Name"
}

function Invoke-Wslc {
    & wslc @args
    if ($LASTEXITCODE -ne 0) { throw "wslc failed (exit code $LASTEXITCODE)." }
}

function Get-ManagedContainer([string] $ContainerName) {
    $raw = & wslc container list --all --format json
    if ($LASTEXITCODE -ne 0) { throw 'Unable to list wslc containers.' }
    $items = @($raw | ConvertFrom-Json)
    return @($items | Where-Object { $_.Names -eq $ContainerName })
}
