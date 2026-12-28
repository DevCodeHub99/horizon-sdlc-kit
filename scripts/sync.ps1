param(
  [Parameter(Mandatory = $true)]
  [string[]]$TargetDirs
)
$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path -Parent $PSScriptRoot
$Src = Join-Path $RepoRoot 'skills/horizon-sdlc'
$Version = (Get-Content (Join-Path $RepoRoot 'VERSION') -Raw).Trim()
$Files = @('references/playbook.md', 'references/security.md', 'references/reference.md','references/autonomy.md','references/technology.md', 'SKILL.md')

function Assert-SafePath([string]$Path, [bool]$Directory, [bool]$Required = $false) {
  $Item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
  if ($null -eq $Item) {
    if ($Required) { throw "Path missing: $Path" }
    return
  }
  if (($Item.Attributes -band [IO.FileAttributes]::ReparsePoint) -or ($Item.PSIsContainer -ne $Directory)) {
    throw "Unsafe path: $Path"
  }
}
foreach ($File in $Files) { Assert-SafePath (Join-Path $Src $File) $false $true }
# Preflight all destinations before writes. Owner pauses agents and verifies paths.
foreach ($Dir in $TargetDirs) {
  Assert-SafePath $Dir $true $true
  foreach ($Rel in @('.agents','.agents/skills','.agents/skills/horizon-sdlc','.agents/skills/horizon-sdlc/references','.horizon-backups')) {
    Assert-SafePath (Join-Path $Dir $Rel) $true
  }
  foreach ($File in $Files) { Assert-SafePath (Join-Path $Dir ".agents/skills/horizon-sdlc/$File") $false }
}
foreach ($Dir in $TargetDirs) {
  $Dir = (Resolve-Path -LiteralPath $Dir).ProviderPath
  $Dest = Join-Path $Dir '.agents/skills/horizon-sdlc'
  New-Item -ItemType Directory -Path (Join-Path $Dest 'references') -Force | Out-Null
  $Backup = $null
  $Changed = 0
  foreach ($File in $Files) {
    $Source = Join-Path $Src $File
    $Target = Join-Path $Dest $File
    $Hash = (Get-FileHash -LiteralPath $Source).Hash
    $Exists = Test-Path -LiteralPath $Target -PathType Leaf
    if ($Exists -and ((Get-FileHash -LiteralPath $Target).Hash -eq $Hash)) { continue }
    if ($Exists) {
      if ($null -eq $Backup) {
        $Backup = Join-Path $Dir ".horizon-backups/horizon-$([guid]::NewGuid())"
        New-Item -ItemType Directory -Path $Backup -Force | Out-Null
      }
      $BackupFile = Join-Path $Backup $File
      New-Item -ItemType Directory -Path (Split-Path -Parent $BackupFile) -Force | Out-Null
    }
    $Temp = Join-Path (Split-Path -Parent $Target) ".horizon-sync-$([guid]::NewGuid())"
    try {
      Copy-Item -LiteralPath $Source -Destination $Temp
      if ((Get-FileHash -LiteralPath $Temp).Hash -ne $Hash) { throw "Skill mismatch: $Temp" }
      if ($Exists) { [IO.File]::Replace([IO.Path]::GetFullPath($Temp), [IO.Path]::GetFullPath($Target), [IO.Path]::GetFullPath($BackupFile)) }
      else { [IO.File]::Move([IO.Path]::GetFullPath($Temp), [IO.Path]::GetFullPath($Target)) }
      if ((Get-FileHash -LiteralPath $Target).Hash -ne $Hash) { throw "Skill mismatch: $Target" }
      $Changed++
    } finally {
      if (Test-Path -LiteralPath $Temp -PathType Leaf) { Remove-Item -LiteralPath $Temp -Force }
    }
  }
  Write-Output "Horizon v${Version}: verified $($Files.Count) files, changed $Changed -> $Dest"
  if ($Backup) { Write-Output "Previous managed files: $Backup" }
}
