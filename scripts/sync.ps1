param(
  [Parameter(Mandatory = $true)]
  [string[]]$TargetDirs
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$SkillSrc = Join-Path $RepoRoot "skills\horizon-sdlc\SKILL.md"
$Version = (Get-Content (Join-Path $RepoRoot "VERSION") -Raw).Trim()

foreach ($dir in $TargetDirs) {
  $destDir = Join-Path $dir ".agents\skills\horizon-sdlc"
  New-Item -ItemType Directory -Path $destDir -Force | Out-Null
  Copy-Item -Path $SkillSrc -Destination (Join-Path $destDir "SKILL.md") -Force
  Write-Output "Synced Horizon v$Version -> $destDir\SKILL.md"
}
