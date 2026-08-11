$ErrorActionPreference = 'Stop'

function Assert-True([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw "ASSERTION FAILED: $Message" }
}

function Assert-Equal($Actual, $Expected, [string]$Message) {
    if ($Actual -ne $Expected) {
        throw "ASSERTION FAILED: $Message. Expected '$Expected', got '$Actual'."
    }
}

function Assert-Contains([string]$Text, [string]$Needle) {
    Assert-True ($Text.Contains($Needle)) "Missing literal: $Needle"
}

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$builder = Join-Path $repoRoot 'plugins\aac-card-maker\scripts\build-aac-html.ps1'
if (-not (Test-Path -LiteralPath $builder)) {
    throw "Builder does not exist: $builder"
}

$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("aac-card-tests-" + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tempRoot | Out-Null

try {
    $fixtureJson = Join-Path $PSScriptRoot 'fixtures\cards.json'
    $fixtureImage = Join-Path $PSScriptRoot 'fixtures\card.svg'
    $inputJson = Join-Path $tempRoot 'cards.json'
    $imagePath = Join-Path $tempRoot 'card.svg'
    $outputHtml = Join-Path $tempRoot 'cards.html'
    Copy-Item -LiteralPath $fixtureJson -Destination $inputJson
    Copy-Item -LiteralPath $fixtureImage -Destination $imagePath

    & powershell -NoProfile -ExecutionPolicy Bypass -File $builder -InputJson $inputJson -OutputHtml $outputHtml
    Assert-Equal $LASTEXITCODE 0 'Valid build exits successfully'
    Assert-True (Test-Path -LiteralPath $outputHtml) 'Valid build creates output HTML'

    $html = Get-Content -Raw -Encoding UTF8 -LiteralPath $outputHtml
    $input = Get-Content -Raw -Encoding UTF8 -LiteralPath $inputJson | ConvertFrom-Json
    $required = @(
        'data:image/svg+xml;base64,',
        $input.cards[0].label,
        '@page',
        'A4 portrait',
        'window.print()',
        'object-fit: contain',
        'border: 2px dashed #d22',
        '@media print',
        'data-layout="1"',
        'data-layout="2"',
        'data-layout="4"',
        'data-layout="8"',
        'contenteditable',
        'replaceImage',
        'updateLabel',
        'addCard',
        'cloneCard',
        'deleteCard',
        'moveCard',
        'saveHtml',
        'fontSize',
        'setFontSize',
        'fontFamily',
        'setFontFamily',
        'setCardFontSize',
        'setCardFontFamily',
        'resetCardStyle',
        'applyStyleToAll',
        'card-style-controls',
        'imageTransform',
        'dblclick',
        'pointerdown',
        'resize-handle',
        'startImageDrag',
        'startImageResize'
    )
    foreach ($needle in $required) { Assert-Contains $html $needle }

    $stateMatch = [regex]::Match(
        $html,
        '/\*__AAC_STATE_START__\*/const state = (?<json>\{.*?\});/\*__AAC_STATE_END__\*/',
        [System.Text.RegularExpressions.RegexOptions]::Singleline
    )
    Assert-True $stateMatch.Success 'Generated HTML contains serialized editor state'
    $embeddedState = $stateMatch.Groups['json'].Value | ConvertFrom-Json
    Assert-Equal $embeddedState.fontSize 32 'Default global font size is serialized'
    Assert-Equal $embeddedState.fontFamily 'Noto Sans KR, Arial, sans-serif' 'Default global font family is serialized'
    Assert-Equal $embeddedState.cards[0].imageTransform.scale 1 'Default image scale is serialized'
    Assert-Equal $embeddedState.cards[0].imageTransform.x 0 'Default image X position is serialized'
    Assert-Equal $embeddedState.cards[0].imageTransform.y 0 'Default image Y position is serialized'

    $missingJson = Join-Path $tempRoot 'missing.json'
    $missingOutput = Join-Path $tempRoot 'missing.html'
    $missing = Get-Content -Raw -Encoding UTF8 -LiteralPath $inputJson | ConvertFrom-Json
    $missing.cards[0].image_path = 'not-found.svg'
    $missing | ConvertTo-Json -Depth 8 | Set-Content -Encoding UTF8 -LiteralPath $missingJson
    $previousPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    & powershell -NoProfile -ExecutionPolicy Bypass -File $builder -InputJson $missingJson -OutputHtml $missingOutput 2>$null
    $missingExitCode = $LASTEXITCODE
    $ErrorActionPreference = $previousPreference
    Assert-True ($missingExitCode -ne 0) 'Missing image returns nonzero'
    Assert-True (-not (Test-Path -LiteralPath $missingOutput)) 'Missing image does not create output'

    $existingOutput = Join-Path $tempRoot 'existing.html'
    Set-Content -Encoding ASCII -LiteralPath $existingOutput -Value 'sentinel'
    $ErrorActionPreference = 'Continue'
    & powershell -NoProfile -ExecutionPolicy Bypass -File $builder -InputJson $inputJson -OutputHtml $existingOutput 2>$null
    $existingExitCode = $LASTEXITCODE
    $ErrorActionPreference = $previousPreference
    Assert-True ($existingExitCode -ne 0) 'Existing output returns nonzero'
    Assert-Equal ((Get-Content -Raw -LiteralPath $existingOutput).Trim()) 'sentinel' 'Existing output is preserved'

    Write-Output 'PASS: build-aac-html contract'
}
finally {
    if (Test-Path -LiteralPath $tempRoot) {
        Remove-Item -Recurse -Force -LiteralPath $tempRoot
    }
}
