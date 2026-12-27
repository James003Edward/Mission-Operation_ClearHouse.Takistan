$ErrorActionPreference = 'Stop'

$workspaceRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$missionFolderName = Split-Path -Leaf $workspaceRoot

$buildRoot = Join-Path $workspaceRoot '_build'
$stageRoot = Join-Path $buildRoot 'stage'
$stageMissionPath = Join-Path $stageRoot $missionFolderName
$outputRoot = Join-Path $buildRoot 'output'
$expectedPboPath = Join-Path $outputRoot ($missionFolderName + '.pbo')

$excludeDirectories = @(
    '_build',
    '.git',
    '.vscode',
    '.github',
    'Mission-Operation_ClearHouse.Takistan'
)

$excludeFiles = @(
    '*.RPT',
    '*.mdmp',
    '*.tmp',
    '*.bak',
    '*.code-workspace',
    '.gitignore',
    'Thumbs.db',
    'Desktop.ini'
)

# Edit the two exclusion lists above to include/exclude additional folders or files.

function Get-SteamLibraryRoots {
    $roots = New-Object System.Collections.Generic.List[string]

    $steamPathCandidates = @()
    try {
        $steamPathCandidates += (Get-ItemProperty -Path 'HKCU:\Software\Valve\Steam' -ErrorAction Stop).SteamPath
    } catch { }
    try {
        $steamPathCandidates += (Get-ItemProperty -Path 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam' -ErrorAction Stop).InstallPath
    } catch { }
    try {
        $steamPathCandidates += (Get-ItemProperty -Path 'HKLM:\SOFTWARE\Valve\Steam' -ErrorAction Stop).InstallPath
    } catch { }

    foreach ($candidate in $steamPathCandidates) {
        if (-not [string]::IsNullOrWhiteSpace($candidate)) {
            $normalized = $candidate -replace '/', '\'
            if (-not $roots.Contains($normalized)) {
                $roots.Add($normalized)
            }
        }
    }

    foreach ($root in @($roots.ToArray())) {
        $libraryFile = Join-Path $root 'steamapps\libraryfolders.vdf'
        if (-not (Test-Path -LiteralPath $libraryFile)) {
            continue
        }

        $libraryContent = Get-Content -LiteralPath $libraryFile -Raw
        $matches = [regex]::Matches($libraryContent, '"path"\s+"([^"]+)"')
        foreach ($match in $matches) {
            $pathValue = $match.Groups[1].Value -replace '\\\\', '\'
            if (-not [string]::IsNullOrWhiteSpace($pathValue) -and -not $roots.Contains($pathValue)) {
                $roots.Add($pathValue)
            }
        }
    }

    return $roots.ToArray()
}

function Get-FileBankPath {
    $fromEnv = $env:ARMA2_FILEBANK_EXE
    if ($fromEnv -and (Test-Path -LiteralPath $fromEnv)) {
        return (Resolve-Path -LiteralPath $fromEnv).Path
    }

    $armaDevConfigPath = Join-Path $workspaceRoot '.vscode\arma-dev.json'
    if (Test-Path -LiteralPath $armaDevConfigPath) {
        try {
            $armaDevConfig = Get-Content -LiteralPath $armaDevConfigPath -Raw | ConvertFrom-Json
            if ($armaDevConfig.steamPath) {
                $fromArmaDev = Join-Path $armaDevConfig.steamPath 'steamapps\common\Arma 3 Tools\FileBank\FileBank.exe'
                if (Test-Path -LiteralPath $fromArmaDev) {
                    return (Resolve-Path -LiteralPath $fromArmaDev).Path
                }
            }
        } catch {
            throw "Could not parse .vscode\arma-dev.json: $($_.Exception.Message)"
        }
    }

    $candidates = @(
        'C:\Program Files (x86)\Steam\steamapps\common\Arma 3 Tools\FileBank\FileBank.exe',
        'C:\Program Files\Steam\steamapps\common\Arma 3 Tools\FileBank\FileBank.exe',
        'C:\Program Files (x86)\Bohemia Interactive\Tools\FileBank\FileBank.exe',
        'C:\Program Files\Bohemia Interactive\Tools\FileBank\FileBank.exe'
    )

    $steamRoots = Get-SteamLibraryRoots
    foreach ($steamRoot in $steamRoots) {
        $candidates += (Join-Path $steamRoot 'steamapps\common\Arma 3 Tools\FileBank\FileBank.exe')
    }

    foreach ($candidate in $candidates) {
        if (Test-Path -LiteralPath $candidate) {
            return (Resolve-Path -LiteralPath $candidate).Path
        }
    }

    throw "FileBank.exe not found. Set ARMA2_FILEBANK_EXE to the full FileBank.exe path."
}

if (Test-Path -LiteralPath $stageMissionPath) {
    Remove-Item -LiteralPath $stageMissionPath -Recurse -Force
}

New-Item -ItemType Directory -Path $stageMissionPath -Force | Out-Null
New-Item -ItemType Directory -Path $outputRoot -Force | Out-Null

$robocopyArgs = @(
    $workspaceRoot,
    $stageMissionPath,
    '/E',
    '/R:1',
    '/W:1',
    '/NFL',
    '/NDL',
    '/NJH',
    '/NJS',
    '/NP'
)

if ($excludeDirectories.Count -gt 0) {
    $robocopyArgs += '/XD'
    $robocopyArgs += $excludeDirectories
}

if ($excludeFiles.Count -gt 0) {
    $robocopyArgs += '/XF'
    $robocopyArgs += $excludeFiles
}

& robocopy @robocopyArgs | Out-Null
$robocopyExitCode = $LASTEXITCODE
if ($robocopyExitCode -ge 8) {
    throw "Staging copy failed with Robocopy exit code $robocopyExitCode."
}

if (Test-Path -LiteralPath $expectedPboPath) {
    Remove-Item -LiteralPath $expectedPboPath -Force
}

$fileBankPath = Get-FileBankPath
& $fileBankPath '-dst' $outputRoot $stageMissionPath
if ($LASTEXITCODE -ne 0) {
    throw "FileBank failed with exit code $LASTEXITCODE."
}

if (-not (Test-Path -LiteralPath $expectedPboPath)) {
    throw "Build ran but output PBO was not found at: $expectedPboPath"
}

Write-Host "Mission staged at: $stageMissionPath"
Write-Host "PBO created at:     $expectedPboPath"
