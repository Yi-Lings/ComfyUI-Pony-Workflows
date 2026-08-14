[CmdletBinding()]
param(
    [string]$RepositoryRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath $RepositoryRoot).Path
$errors = [System.Collections.Generic.List[string]]::new()

$files = @(Get-ChildItem -LiteralPath $root -Recurse -File -Force | Where-Object {
    $_.FullName -notmatch '[\\/]\.git[\\/]'
})

$forbiddenNames = @(
    'api_key.txt',
    'secrets.json',
    'config.json',
    '.pony_v7_launcher_profile.json'
)
$forbiddenExtensions = @(
    '.safetensors',
    '.ckpt',
    '.pt',
    '.pth',
    '.gguf',
    '.db',
    '.sqlite',
    '.log',
    '.pid'
)

foreach ($file in $files) {
    if ($file.Name -in $forbiddenNames) {
        $errors.Add("Forbidden file name: $($file.FullName)")
    }
    if ($file.Extension.ToLowerInvariant() -in $forbiddenExtensions) {
        $errors.Add("Forbidden file type: $($file.FullName)")
    }
    if ($file.Length -gt 10MB) {
        $errors.Add("File exceeds 10 MiB: $($file.FullName)")
    }
}

foreach ($jsonFile in $files | Where-Object Extension -eq '.json') {
    try {
        Get-Content -Raw -Encoding UTF8 -LiteralPath $jsonFile.FullName | ConvertFrom-Json | Out-Null
    } catch {
        $errors.Add("Invalid JSON: $($jsonFile.FullName)")
    }
}

$textExtensions = @('.md', '.txt', '.json', '.py', '.ps1', '.js', '.html', '.patch', '.gitignore', '.gitattributes')
$secretPatterns = @(
    'sk-[A-Za-z0-9_-]{20,}',
    'xai-[A-Za-z0-9_-]{20,}',
    'github_pat_[A-Za-z0-9_]{20,}',
    'gh[opusr]_[A-Za-z0-9]{20,}',
    'AIza[0-9A-Za-z_-]{30,}',
    'D:\\AI_generation',
    'E:\\SillyTavern',
    'C:\\Users\\[^\\\s]+'
)

foreach ($file in $files | Where-Object { $_.Extension.ToLowerInvariant() -in $textExtensions -or $_.Name.StartsWith('.') }) {
    $content = Get-Content -Raw -Encoding UTF8 -LiteralPath $file.FullName
    foreach ($pattern in $secretPatterns) {
        if ($content -match $pattern) {
            $errors.Add("Sensitive pattern '$pattern' in: $($file.FullName)")
        }
    }
}

if ($errors.Count -gt 0) {
    $errors | ForEach-Object { Write-Host "[ERROR] $_" -ForegroundColor Red }
    throw "Release verification failed with $($errors.Count) error(s)."
}

Write-Host "[OK] Checked $($files.Count) files."
Write-Host '[OK] JSON files parse successfully.'
Write-Host '[OK] No forbidden model, runtime, secret, large, or local-path files were found.'
