param([string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$failures = New-Object 'System.Collections.Generic.List[string]'
$skillFile = Join-Path $RepoRoot 'SKILL.md'
$version = ''
if (-not (Test-Path -LiteralPath $skillFile)) { $failures.Add('SKILL.md missing') }
else {
    $skill = [IO.File]::ReadAllText($skillFile)
    $front = [regex]::Match($skill, '(?s)\A---\r?\n(.*?)\r?\n---(?:\r?\n|$)')
    if (-not $front.Success) { $failures.Add('Invalid YAML frontmatter boundaries') }
    foreach ($field in @('name', 'description')) {
        if ($front.Groups[1].Value -notmatch "(?m)^${field}:\s*\S+") { $failures.Add("Missing frontmatter $field") }
    }
    $v = [regex]::Match($front.Groups[1].Value, '(?m)^\s*version:\s*["'']?(\d+\.\d+\.\d+)["'']?\s*$')
    if (-not $v.Success) { $failures.Add('Invalid frontmatter version') } else { $version = $v.Groups[1].Value }
}
$readmeFile = Join-Path $RepoRoot 'README.md'
if (-not (Test-Path -LiteralPath $readmeFile)) { $failures.Add('README.md missing') }
else {
    $readme = [IO.File]::ReadAllText($readmeFile)
    if (-not $version -or $readme -notmatch ('badge/version-' + [regex]::Escape($version) + '-')) {
        $failures.Add('README version badge differs from SKILL.md')
    }
}
foreach ($required in @('LICENSE', '.gitignore')) {
    if (-not (Test-Path -LiteralPath (Join-Path $RepoRoot $required) -PathType Leaf)) { $failures.Add("Missing $required") }
}
$cross = 0
Get-ChildItem -LiteralPath $RepoRoot -Recurse -File | Where-Object {
    $_.FullName -notmatch '[\\/]\.git[\\/]' -and $_.Extension -in @('.md', '.yaml', '.json', '.svg')
} | ForEach-Object {
    $content = [IO.File]::ReadAllText($_.FullName)
    # Public repository URLs may contain the author's handle; local paths may not.
    $privacy = [regex]::Replace($content, 'https?://[^\s)"''<>]+', '')
    if ($privacy -match 'C:[\\/]Users[\\/]|\.codex[\\/]attachments' -or ($_.Name -ne 'README.md' -and $privacy -match '17hwliao')) { $failures.Add("Private local path in $($_.Name)") }
    if ($_.Extension -eq '.md') {
        $directory = $_.DirectoryName
        foreach ($m in [regex]::Matches($content, '\]\(([^)]+)\)')) {
            $link = $m.Groups[1].Value.Trim().Trim('<', '>')
            if ($link -match '^(#|[a-zA-Z][a-zA-Z0-9+.-]*:)') { continue }
            $path = ($link -split '#',2)[0]
            if (-not $path) { continue }
            if ($path -match '^\.\./zeleader/') { $cross++; continue }
            $target = Join-Path $directory ([Uri]::UnescapeDataString($path))
            if (-not (Test-Path -LiteralPath $target)) { $failures.Add("Broken link in $($_.Name): $link") }
        }
    }
}
Write-Host "Cross-skill zeleader links: $cross (install zeleader alongside light-code-review)."
if ($failures.Count) {
    $failures | ForEach-Object { Write-Host " - $_" }
    exit 1
}
Write-Host "zeview validation passed ($version)."
