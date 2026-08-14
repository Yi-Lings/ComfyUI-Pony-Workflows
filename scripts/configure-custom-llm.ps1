[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$NodeDirectory
)

$ErrorActionPreference = 'Stop'

$resolvedNodeDirectory = (Resolve-Path -LiteralPath $NodeDirectory).Path
$configPath = Join-Path $resolvedNodeDirectory 'config.json'
$keyPath = Join-Path $resolvedNodeDirectory 'api_key.txt'

$current = [ordered]@{
    base_url = ''
    model = ''
    timeout_seconds = 90
}

if (Test-Path -LiteralPath $configPath) {
    $loaded = Get-Content -Raw -Encoding UTF8 -LiteralPath $configPath | ConvertFrom-Json
    if ($loaded.base_url) { $current.base_url = [string]$loaded.base_url }
    if ($loaded.model) { $current.model = [string]$loaded.model }
    if ($loaded.timeout_seconds) { $current.timeout_seconds = [int]$loaded.timeout_seconds }
}

$baseUrlInput = Read-Host "OpenAI-compatible base URL [$($current.base_url)]"
$modelInput = Read-Host "Model [$($current.model)]"
$timeoutInput = Read-Host "Timeout seconds [$($current.timeout_seconds)]"

$baseUrl = if ([string]::IsNullOrWhiteSpace($baseUrlInput)) { $current.base_url } else { $baseUrlInput.TrimEnd('/') }
$model = if ([string]::IsNullOrWhiteSpace($modelInput)) { $current.model } else { $modelInput.Trim() }
$timeoutSeconds = if ([string]::IsNullOrWhiteSpace($timeoutInput)) { $current.timeout_seconds } else { [int]$timeoutInput }

$uri = $null
if (-not [Uri]::TryCreate($baseUrl, [UriKind]::Absolute, [ref]$uri) -or $uri.Scheme -notin @('http', 'https')) {
    throw 'Base URL must be an absolute HTTP or HTTPS URL.'
}
if ([string]::IsNullOrWhiteSpace($model)) {
    throw 'Model cannot be empty.'
}
if ($timeoutSeconds -lt 1) {
    throw 'Timeout must be at least one second.'
}

$config = [ordered]@{
    base_url = $baseUrl
    model = $model
    timeout_seconds = $timeoutSeconds
}
$configJson = $config | ConvertTo-Json
[IO.File]::WriteAllText($configPath, $configJson + [Environment]::NewLine, [Text.UTF8Encoding]::new($false))

$saveKey = Read-Host 'Save an API key in local api_key.txt? [y/N]'
if ($saveKey -match '^(?i)y(es)?$') {
    $secureKey = Read-Host 'API key' -AsSecureString
    $pointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureKey)
    try {
        $plainKey = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointer)
        [IO.File]::WriteAllText($keyPath, $plainKey, [Text.UTF8Encoding]::new($false))
    } finally {
        if ($pointer -ne [IntPtr]::Zero) {
            [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer)
        }
    }
}

Write-Host "Saved config: $configPath"
Write-Host 'Restart ComfyUI to refresh node defaults.'
