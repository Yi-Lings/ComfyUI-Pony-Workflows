[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$ComfyUIRoot,

    [Parameter(Mandatory)]
    [string]$PythonPath,

    [Parameter(Mandatory)]
    [string]$BaseDirectory,

    [ValidateRange(1, 65535)]
    [int]$Port = 8188,

    [string]$ListenAddress = '127.0.0.1',

    [ValidateRange(0, 64)]
    [double]$ReserveVram = 1,

    [ValidateSet('none', 'auto', 'latent2rgb', 'taesd')]
    [string]$PreviewMethod = 'none',

    [string[]]$ExtraArguments = @()
)

$ErrorActionPreference = 'Stop'

$resolvedRoot = (Resolve-Path -LiteralPath $ComfyUIRoot).Path
$resolvedBase = (Resolve-Path -LiteralPath $BaseDirectory).Path
$mainPath = Join-Path $resolvedRoot 'main.py'

if (-not (Test-Path -LiteralPath $mainPath -PathType Leaf)) {
    throw "ComfyUI main.py not found: $mainPath"
}

$pythonCommand = Get-Command $PythonPath -ErrorAction Stop
$arguments = @(
    '-B',
    'main.py',
    '--listen', $ListenAddress,
    '--port', $Port,
    '--base-directory', $resolvedBase,
    '--reserve-vram', $ReserveVram,
    '--preview-method', $PreviewMethod
) + $ExtraArguments

Push-Location $resolvedRoot
try {
    & $pythonCommand.Source @arguments
    exit $LASTEXITCODE
} finally {
    Pop-Location
}
