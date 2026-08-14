[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory)]
    [ValidateRange(1, 65535)]
    [int]$Port
)

$ErrorActionPreference = 'Stop'

$connections = @(Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue)
if ($connections.Count -eq 0) {
    Write-Host "No listening process found on port $Port."
    exit 0
}

$processIds = @($connections | Select-Object -ExpandProperty OwningProcess -Unique)
foreach ($processId in $processIds) {
    $process = Get-Process -Id $processId -ErrorAction Stop
    $target = "$($process.ProcessName) (PID $processId) on port $Port"
    if ($PSCmdlet.ShouldProcess($target, 'Stop process')) {
        Stop-Process -Id $processId
        Write-Host "Stopped $target."
    }
}
