$ErrorActionPreference = 'Stop'

function Assert-True([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw "ASSERTION FAILED: $Message" }
}

function Assert-Contains([string]$Text, [string]$Needle) {
    Assert-True ($Text.Contains($Needle)) "Missing: $Needle"
}

function Invoke-Builder([string]$InputJson, [string]$OutputHtml) {
    $previousPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    & powershell -NoProfile -ExecutionPolicy Bypass -File $script:Builder -InputJson $InputJson -OutputHtml $OutputHtml *> $null
    $exitCode = $LASTEXITCODE
    $ErrorActionPreference = $previousPreference
    return $exitCode
}

$script:Builder = Join-Path (Split-Path $PSScriptRoot -Parent) 'plugins/aac-card-maker/scripts/build-aac-html.ps1'
Assert-True (Test-Path -LiteralPath $script:Builder) 'Builder script does not exist.'

$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("aac-builder-test-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tempRoot | Out-Null

try {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'fixtures/cards.json') -Destination $tempRoot
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'fixtures/card.svg') -Destination $tempRoot

    $inputPath = Join-Path $tempRoot 'cards.json'
    $outputPath = Join-Path $tempRoot 'cards.html'
    $exitCode = Invoke-Builder $inputPath $outputPath
    Assert-True ($exitCode -eq 0) "Builder returned $exitCode"
    Assert-True (Test-Path -LiteralPath $outputPath) 'Output HTML was not created.'

    $html = Get-Content -LiteralPath $outputPath -Raw -Encoding UTF8
    $fixture = Get-Content -LiteralPath $inputPath -Raw -Encoding UTF8 | ConvertFrom-Json
    @(
        'data:image/svg+xml;base64,', $fixture.cards[0].label, '@page', 'A4 portrait',
        'window.print()', 'object-fit: contain', 'data-layout="1"', 'data-layout="2"',
        'data-layout="4"', 'data-layout="8"', 'saveHtml', 'fontSize', 'setFontSize',
        'imageTransform', 'pointerdown', 'dblclick', 'resize-handle', 'replaceImage',
        'cloneCard', 'deleteCard', 'moveCard'
    ) | ForEach-Object { Assert-Contains $html $_ }

    $missingJson = Join-Path $tempRoot 'missing.json'
    $missingOutput = Join-Path $tempRoot 'missing.html'
    $missing = Get-Content -LiteralPath $inputPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $missing.cards[0].image_path = 'not-found.svg'
    $missing | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $missingJson -Encoding UTF8
    $missingExit = Invoke-Builder $missingJson $missingOutput
    Assert-True ($missingExit -ne 0) 'Missing image must fail.'
    Assert-True (-not (Test-Path -LiteralPath $missingOutput)) 'Missing image must not create output.'

    $preservedPath = Join-Path $tempRoot 'preserved.html'
    [System.IO.File]::WriteAllText($preservedPath, 'preserve-me', [System.Text.UTF8Encoding]::new($false))
    $existingExit = Invoke-Builder $inputPath $preservedPath
    Assert-True ($existingExit -ne 0) 'Existing output must fail.'
    Assert-True ((Get-Content -LiteralPath $preservedPath -Raw) -eq 'preserve-me') 'Existing output was modified.'
}
finally {
    Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
}
