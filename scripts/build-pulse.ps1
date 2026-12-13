<#
.SYNOPSIS
  Build PULSE.md, a Markdown snapshot of "today" that Claude Code loads at session start.

.DESCRIPTION
  PowerShell version of build-pulse.sh for Windows (works on PowerShell 5.1 and 7+).
  Reads the same config.env (KEY=VALUE lines) from $env:CODESTART_HOME, default
  ~\.claude-codestart. Every section is optional and only appears when its source
  exists. git and gh are used when present.

.PARAMETER Print
  Also print the pulse to stdout. Use this in the SessionStart hook.

.NOTES
  MIT licensed. https://github.com/codebloodedai/claude-codestart
#>
[CmdletBinding()]
param([switch]$Print)

$ErrorActionPreference = 'Stop'
$OutputEncoding = [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)

$CodestartHome = if ($env:CODESTART_HOME) { $env:CODESTART_HOME } else { Join-Path $HOME '.claude-codestart' }

# Read config.env as plain KEY=VALUE data (never executed). Environment wins.
$cfg = @{}
$cfgFile = Join-Path $CodestartHome 'config.env'
if (Test-Path -LiteralPath $cfgFile) {
  foreach ($line in Get-Content -LiteralPath $cfgFile) {
    if ($line -match '^\s*(CODESTART_[A-Z_]+)\s*=\s*"?(.*?)"?\s*$') {
      $cfg[$Matches[1]] = $Matches[2] -replace '^~', $HOME
    }
  }
}
function Get-Setting([string]$Name, [string]$Default) {
  $envValue = [Environment]::GetEnvironmentVariable($Name)
  if ($envValue) { return $envValue }
  if ($cfg.ContainsKey($Name) -and $cfg[$Name]) { return $cfg[$Name] }
  return $Default
}

$Out        = Get-Setting 'CODESTART_OUT'          (Join-Path $CodestartHome 'PULSE.md')
$Identity   = Get-Setting 'CODESTART_IDENTITY'     (Join-Path $CodestartHome 'identity.md')
$Focus      = Get-Setting 'CODESTART_FOCUS'        (Join-Path $CodestartHome 'focus.md')
$NotesDir   = Get-Setting 'CODESTART_NOTES_DIR'    ''
$NotesCount = [int](Get-Setting 'CODESTART_NOTES_RECENT' '2')
$Repos      = Get-Setting 'CODESTART_REPOS'        ''
$GitHub     = Get-Setting 'CODESTART_GITHUB'       '0'
$KbIndex    = Get-Setting 'CODESTART_KB_INDEX'     ''
$MaxBytes   = [int](Get-Setting 'CODESTART_MAX_BYTES' '102400')

# Run a native command without PowerShell 5.1 turning its stderr into a terminating error.
function Invoke-Native([scriptblock]$Command) {
  $ErrorActionPreference = 'Continue'
  try { & $Command 2>$null } catch { $null }
}

$sb = [System.Text.StringBuilder]::new()
function Add-Line([string]$Text = '') { [void]$sb.Append($Text).Append("`n") }
function Add-FileSection([string]$Title, [string]$Path) {
  if ($Path -and (Test-Path -LiteralPath $Path -PathType Leaf)) {
    Add-Line "## $Title"; Add-Line
    Add-Line ((Get-Content -LiteralPath $Path -Raw -Encoding UTF8).TrimEnd()); Add-Line
  }
}

$today = Get-Date -Format 'yyyy-MM-dd'
Add-Line ("# Pulse: {0}" -f (Get-Date -Format 'dddd yyyy-MM-dd HH:mm zzz')); Add-Line
Add-Line '_Current state, rebuilt at session start. Trust it over older context for anything time-sensitive._'; Add-Line

Add-FileSection 'Who I am' $Identity
Add-FileSection 'Current focus' $Focus

if ($NotesDir -and (Test-Path -LiteralPath $NotesDir -PathType Container)) {
  Add-FileSection "Today's note ($today)" (Join-Path $NotesDir "$today.md")
  Get-ChildItem -LiteralPath $NotesDir -File -Filter '*.md' |
    Where-Object { $_.BaseName -match '^\d{4}-\d{2}-\d{2}$' -and $_.BaseName -ne $today } |
    Sort-Object BaseName -Descending | Select-Object -First $NotesCount |
    ForEach-Object { Add-FileSection "Note $($_.BaseName)" $_.FullName }
}

if ($Repos -and (Get-Command git -ErrorAction SilentlyContinue)) {
  Add-Line '## Repos'; Add-Line
  foreach ($r in ($Repos -split ';' | Where-Object { $_.Trim() })) {
    $r = $r.Trim() -replace '^~', $HOME
    $isRepo = (Test-Path -LiteralPath $r -PathType Container) -and (Invoke-Native { git -C $r rev-parse --git-dir })
    if ($isRepo) {
      $branch = Invoke-Native { git -C $r branch --show-current }
      $dirty  = @(Invoke-Native { git -C $r status --porcelain } | Where-Object { $_ }).Count
      $last   = Invoke-Native { git -C $r log -1 --format='%h %s (%ar)' }
      if (-not $last) { $last = 'none' }
      Add-Line ('- **{0}** on `{1}`: {2} uncommitted, last commit {3}' -f (Split-Path $r -Leaf), $branch, $dirty, $last)
    } else {
      Add-Line "- ${r}: not a git repo"
    }
  }
  Add-Line
}

if ($GitHub -eq '1' -and (Get-Command gh -ErrorAction SilentlyContinue)) {
  Add-Line '## GitHub'; Add-Line
  $prs = Invoke-Native { gh search prs --author '@me' --state open --limit 10 --json repository,title,url `
    --jq '.[] | "- PR \(.repository.nameWithOwner): [\(.title)](\(.url))"' }
  $issues = Invoke-Native { gh search issues --assignee '@me' --state open --limit 10 --json repository,title,url `
    --jq '.[] | "- Issue \(.repository.nameWithOwner): [\(.title)](\(.url))"' }
  foreach ($l in @($prs) + @($issues)) { if ($l) { Add-Line $l } }
  Add-Line
}

Add-FileSection 'Knowledge base map' $KbIndex

$text = $sb.ToString()
$size = [System.Text.Encoding]::UTF8.GetByteCount($text)
if ($size -gt $MaxBytes) {
  $text += "`n> Warning: pulse is $size bytes, over the $MaxBytes-byte soft cap. Trim your sources.`n"
}

$outDir = Split-Path -Parent $Out
if ($outDir -and -not (Test-Path -LiteralPath $outDir)) { New-Item -ItemType Directory -Force -Path $outDir | Out-Null }
$tmp = "$Out.tmp"
[System.IO.File]::WriteAllText($tmp, $text, [System.Text.UTF8Encoding]::new($false))
Move-Item -LiteralPath $tmp -Destination $Out -Force

if ($Print) { Write-Output $text.TrimEnd() }
elseif ([Environment]::UserInteractive -and -not [Console]::IsOutputRedirected) { Write-Host "Wrote $Out ($size bytes)" }
