$ErrorActionPreference = 'Stop'

function Assert-True([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw "ASSERTION FAILED: $Message" }
}

function Assert-InOrder([string]$Text, [string[]]$Needles, [string]$Scenario) {
    $previous = -1
    foreach ($needle in $Needles) {
        $current = $Text.IndexOf($needle, [System.StringComparison]::Ordinal)
        Assert-True ($current -gt $previous) "$Scenario missing or out of order: $needle"
        $previous = $current
    }
}

$skillPath = Join-Path $PSScriptRoot '..\plugins\aac-card-maker\skills\create-aac-cards\SKILL.md'
$guidancePath = Join-Path $PSScriptRoot '..\plugins\aac-card-maker\skills\create-aac-cards\references\aac-image-guidance.md'
$skill = Get-Content -Raw -Encoding UTF8 -LiteralPath $skillPath
$guidance = Get-Content -Raw -Encoding UTF8 -LiteralPath $guidancePath
$workflowStart = $skill.IndexOf('## Workflow', [System.StringComparison]::Ordinal)
$workflowEnd = $skill.IndexOf('## Quick reference', [System.StringComparison]::Ordinal)
Assert-True ($workflowStart -ge 0 -and $workflowEnd -gt $workflowStart) 'Workflow section boundaries exist'
$workflow = $skill.Substring($workflowStart, $workflowEnd - $workflowStart)

Assert-InOrder $workflow @('Existing profile', 'New profile', 'Default profile', 'image generation') 'No-profile scenario'
Assert-InOrder $workflow @('alias', 'visual_style', 'visual_complexity', 'concept_range', 'sensory_constraints', 'card_size_constraints') 'New-profile scenario'
Assert-True ($workflow.Contains('one question at a time')) 'New-profile scenario requires one question at a time'
Assert-InOrder $workflow @('image generation is unavailable', 'local image path', 'build-aac-html.ps1') 'Image fallback scenario'
Assert-True ($guidance.Contains('resting')) 'Ambiguity scenario names the resting interpretation'
Assert-True ($guidance.Contains('using the toilet')) 'Ambiguity scenario names the toilet interpretation'
Assert-True ($guidance.Contains('ask one question')) 'Ambiguity scenario limits clarification to one question'

Write-Output 'PASS: no-profile scenario'
Write-Output 'PASS: new-profile scenario'
Write-Output 'PASS: image-generation fallback scenario'
Write-Output 'PASS: ambiguous-meaning scenario'
