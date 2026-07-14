$ErrorActionPreference = 'Continue'
$failures = 0

Get-ChildItem -LiteralPath $PSScriptRoot -Filter '*.Tests.ps1' | Sort-Object Name | ForEach-Object {
    $testFile = $_
    try {
        & $testFile.FullName
        Write-Output "PASS: $($testFile.Name)"
    }
    catch {
        $failures++
        Write-Output "FAIL: $($testFile.Name)"
        Write-Output $_.Exception.Message
    }
}

if ($failures -gt 0) {
    Write-Output "$failures test file(s) failed."
    exit 1
}

Write-Output 'All test files passed.'
exit 0
