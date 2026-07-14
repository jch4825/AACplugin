[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$InputJson,

    [Parameter(Mandatory = $true)]
    [string]$OutputHtml
)

$ErrorActionPreference = 'Stop'

function Resolve-FullPath([string]$PathValue, [string]$BaseDirectory) {
    if ([System.IO.Path]::IsPathRooted($PathValue)) {
        return [System.IO.Path]::GetFullPath($PathValue)
    }
    return [System.IO.Path]::GetFullPath((Join-Path $BaseDirectory $PathValue))
}

function Get-ImageMimeType([string]$PathValue) {
    switch ([System.IO.Path]::GetExtension($PathValue).ToLowerInvariant()) {
        '.png'  { return 'image/png' }
        '.jpg'  { return 'image/jpeg' }
        '.jpeg' { return 'image/jpeg' }
        '.gif'  { return 'image/gif' }
        '.webp' { return 'image/webp' }
        '.svg'  { return 'image/svg+xml' }
        default { throw "Unsupported image extension: $PathValue" }
    }
}

try {
    $workingDirectory = (Get-Location).Path
    $inputPath = Resolve-FullPath $InputJson $workingDirectory
    $outputPath = Resolve-FullPath $OutputHtml $workingDirectory

    if (-not (Test-Path -LiteralPath $inputPath -PathType Leaf)) {
        throw "Input JSON does not exist: $inputPath"
    }
    if (Test-Path -LiteralPath $outputPath) {
        throw "Output already exists: $outputPath"
    }

    $inputDirectory = Split-Path $inputPath -Parent
    $data = Get-Content -LiteralPath $inputPath -Raw -Encoding UTF8 | ConvertFrom-Json

    if ([string]::IsNullOrWhiteSpace([string]$data.title)) { throw 'title is required.' }
    if ([string]::IsNullOrWhiteSpace([string]$data.profile_alias)) { throw 'profile_alias is required.' }
    $layout = [int]$data.cards_per_page
    if ($layout -notin @(1, 2, 4, 8)) { throw 'cards_per_page must be 1, 2, 4, or 8.' }

    $cards = @($data.cards)
    if ($cards.Count -eq 0) { throw 'At least one card is required.' }
    $ids = @{}

    foreach ($card in $cards) {
        if ([string]::IsNullOrWhiteSpace([string]$card.id)) { throw 'Every card requires id.' }
        if ($ids.ContainsKey([string]$card.id)) { throw "Duplicate card id: $($card.id)" }
        $ids[[string]$card.id] = $true
        if ([string]::IsNullOrWhiteSpace([string]$card.label)) { throw "Card label is required: $($card.id)" }
        if ([string]::IsNullOrWhiteSpace([string]$card.image_path)) { throw "Card image_path is required: $($card.id)" }

        $imagePath = Resolve-FullPath ([string]$card.image_path) $inputDirectory
        if (-not (Test-Path -LiteralPath $imagePath -PathType Leaf)) { throw "Image does not exist: $imagePath" }
        $mime = Get-ImageMimeType $imagePath
        $base64 = [Convert]::ToBase64String([System.IO.File]::ReadAllBytes($imagePath))
        $card.PSObject.Properties.Remove('image_path')
        $card | Add-Member -NotePropertyName image_data -NotePropertyValue ("data:$mime;base64,$base64") -Force
        $card | Add-Member -NotePropertyName imageTransform -NotePropertyValue ([pscustomobject]@{ scale = 1; x = 0; y = 0 }) -Force
    }

    $data.cards_per_page = $layout
    if ($null -eq $data.PSObject.Properties['fontSize']) {
        $data | Add-Member -NotePropertyName fontSize -NotePropertyValue 32
    }

    $templatePath = Join-Path (Split-Path $PSScriptRoot -Parent) 'assets/aac-editor-template.html'
    if (-not (Test-Path -LiteralPath $templatePath -PathType Leaf)) { throw "Editor template does not exist: $templatePath" }
    $template = Get-Content -LiteralPath $templatePath -Raw -Encoding UTF8
    $marker = '__AAC_DATA__'
    $firstMarker = $template.IndexOf($marker, [StringComparison]::Ordinal)
    if ($firstMarker -lt 0 -or $template.IndexOf($marker, $firstMarker + $marker.Length, [StringComparison]::Ordinal) -ge 0) {
        throw 'Editor template must contain exactly one data marker.'
    }

    $json = $data | ConvertTo-Json -Depth 10 -Compress
    $json = $json.Replace('<', '\u003c')
    $html = $template.Replace($marker, $json)
    $outputDirectory = Split-Path $outputPath -Parent
    if (-not (Test-Path -LiteralPath $outputDirectory -PathType Container)) {
        [void](New-Item -ItemType Directory -Path $outputDirectory)
    }
    [System.IO.File]::WriteAllText($outputPath, $html, [System.Text.UTF8Encoding]::new($false))
    Write-Output $outputPath
}
catch {
    Write-Error $_.Exception.Message
    exit 1
}
