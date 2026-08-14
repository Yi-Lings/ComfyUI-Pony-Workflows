[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]
    [ValidateSet('pony-v6', 'pony-v7')]
    [string]$Profile,

    [Parameter(Mandatory)]
    [string]$ComfyUIBase
)

$ErrorActionPreference = 'Stop'

$resolvedBase = (Resolve-Path -LiteralPath $ComfyUIBase).Path
$repositoryRoot = Split-Path -Parent $PSScriptRoot
$workflowSource = Join-Path $repositoryRoot "workflows\$Profile\ui"
$workflowTarget = Join-Path $resolvedBase 'user\default\workflows'

if (-not (Test-Path -LiteralPath $workflowSource)) {
    throw "Workflow source not found: $workflowSource"
}

if ($PSCmdlet.ShouldProcess($workflowTarget, "Install $Profile workflows")) {
    New-Item -ItemType Directory -Force -Path $workflowTarget | Out-Null
    Get-ChildItem -LiteralPath $workflowSource -Filter '*.json' -File |
        Copy-Item -Destination $workflowTarget -Force
}

if ($Profile -eq 'pony-v6') {
    $nodeSource = Join-Path $repositoryRoot 'custom_nodes\custom_llm_prompt'
    $nodeTarget = Join-Path $resolvedBase 'custom_nodes\custom_llm_prompt'

    if ($PSCmdlet.ShouldProcess($nodeTarget, 'Install Custom LLM node')) {
        New-Item -ItemType Directory -Force -Path $nodeTarget | Out-Null
        foreach ($fileName in @('__init__.py', 'custom_llm_prompt.py', 'config.example.json', 'README.md')) {
            Copy-Item -LiteralPath (Join-Path $nodeSource $fileName) -Destination $nodeTarget -Force
        }
    }
}

Write-Host "Installed $Profile assets into: $resolvedBase"
Write-Host 'No model, LoRA, API key, or runtime configuration was copied.'
