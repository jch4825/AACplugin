$ErrorActionPreference = 'Stop'

$skillPath = Join-Path $PSScriptRoot '..\plugins\aac-card-maker\skills\create-aac-cards\SKILL.md'
if (-not (Test-Path -LiteralPath $skillPath)) {
    throw "Skill file does not exist: $skillPath"
}

$content = Get-Content -Raw -Encoding UTF8 -LiteralPath $skillPath
$required = @(
    'name: create-aac-cards',
    'Use when',
    'Existing profile',
    'New profile',
    'Default profile',
    'alias',
    'visual_style',
    'visual_complexity',
    'concept_range',
    'sensory_constraints',
    'card_size_constraints',
    'Unknown',
    'one question at a time',
    'image generation',
    'build-aac-html.ps1',
    'profile-schema.md',
    'aac-image-guidance.md'
)

foreach ($needle in $required) {
    if (-not $content.Contains($needle)) {
        throw "Skill contract missing: $needle"
    }
}

$placeholderPattern = '\[' + 'TO' + 'DO|' + 'T' + 'BD|Structuring This ' + 'Skill'
if ($content -match $placeholderPattern) {
    throw 'Skill still contains a placeholder.'
}

Write-Output 'PASS: create-aac-cards skill contract'
