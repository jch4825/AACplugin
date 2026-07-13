$ErrorActionPreference = 'Continue'
$failures = 0

Get-ChildItem -LiteralPath $PSScriptRoot -Filter '*.Tests.ps1' | ForEach-Object {
    $testFile = $_
    try {
        & powershell -NoProfile -ExecutionPolicy Bypass -File $testFile.FullName
        if ($LASTEXITCODE -ne 0) { throw "Exit code $LASTEXITCODE" }
        Write-Output "PASS: $($testFile.Name)"
    }
    catch {
        $failures++
        Write-Error "FAIL: $($testFile.Name): $($_.Exception.Message)"
    }
}

if ($failures -gt 0) {
    Write-Error "$failures test file(s) failed."
    exit 1
}

Write-Output 'PASS: all test files'
