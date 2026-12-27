$Editor = "notepad"
if (($args.Count -gt 0) -and ![string]::IsNullOrWhiteSpace($args[0])) {
    $Editor = $args[0].ToLower()
}

$ErrorActionPreference = "Stop"

$rptSearchPaths = @(
    "$env:LOCALAPPDATA\ArmA 2 OA\*.RPT",
    "$env:LOCALAPPDATA\ArmA 2\*.RPT"
)

$log = Get-ChildItem -Path $rptSearchPaths -File -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

if ($null -eq $log) {
    Write-Error "No RPT found in ArmA 2 OA or ArmA 2 local appdata folders."
    exit 1
}

Write-Host ("Opening RPT: " + $log.FullName)
if ($Editor -eq "vscode") {
    $codeCmdPath = $null
    $codeCmd = Get-Command code -ErrorAction SilentlyContinue
    if ($null -ne $codeCmd) {
        $codeCmdPath = $codeCmd.Source
    }

    if ([string]::IsNullOrWhiteSpace($codeCmdPath)) {
        $cmdCandidates = @(
            "$env:LOCALAPPDATA\Programs\Microsoft VS Code\bin\code.cmd",
            "$env:ProgramFiles\Microsoft VS Code\bin\code.cmd",
            "$env:ProgramFiles(x86)\Microsoft VS Code\bin\code.cmd"
        )
        foreach ($candidate in $cmdCandidates) {
            if (Test-Path $candidate) {
                $codeCmdPath = $candidate
                break
            }
        }
    }

    if ([string]::IsNullOrWhiteSpace($codeCmdPath)) {
        Write-Error "VS Code CLI 'code' was not found."
        exit 1
    }

    & $codeCmdPath --reuse-window --goto ($log.FullName + ":1")
    if ($LASTEXITCODE -ne 0) {
        Write-Error ("VS Code CLI failed with exit code " + $LASTEXITCODE + ".")
        exit $LASTEXITCODE
    }
}
else {
    Start-Process -FilePath "notepad.exe" -ArgumentList $log.FullName | Out-Null
}
