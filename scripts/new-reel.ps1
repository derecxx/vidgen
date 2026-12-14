param(
  [Parameter(Mandatory = $true)]
  [ValidateSet("job-alert-3d", "ui-explainer-grid")]
  [string]$Template,

  [Parameter(Mandatory = $true)]
  [ValidatePattern("^[a-z0-9][a-z0-9-]{1,60}$")]
  [string]$Slug,

  [string]$Brand = "",
  [string]$ScriptText = "",
  [string]$Voice = "am_michael",
  [double]$Speed = 1.08
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$src = Join-Path $root "templates\$Template"
$dst = Join-Path $root "reels\$Slug"

if (-not (Test-Path $src)) {
  throw "Template folder not found: $src"
}
if (Test-Path $dst) {
  throw "Target reel folder already exists: $dst"
}

New-Item -ItemType Directory -Force -Path $dst | Out-Null

# Clone template cleanly without caches or rendered MP4s
$rcArgs = @($src, $dst, "/E", "/NFL", "/NDL", "/NJH", "/NJS", "/XD", ".hyperframes", "node_modules", "/XF", "*.mp4", "vo_raw.wav", "vo_16k.wav", "vo_transcript.json")
& robocopy @rcArgs | Out-Null
if ($LASTEXITCODE -gt 7) {
  throw "robocopy failed with exit code $LASTEXITCODE"
}

# Refresh canonical shared assets into project
$sfxDir = Join-Path $dst "assets\sfx"
New-Item -ItemType Directory -Force -Path $sfxDir | Out-Null
Copy-Item (Join-Path $root "shared\sfx\*") $sfxDir -Force

if ($Template -eq "job-alert-3d") {
  Copy-Item (Join-Path $root "shared\avatars\creator-avatar.jpg") (Join-Path $dst "assets\creator-avatar.jpg") -Force
  $libDir = Join-Path $dst "lib"
  New-Item -ItemType Directory -Force -Path $libDir | Out-Null
  Copy-Item (Join-Path $root "shared\lib\*") $libDir -Force
}

# Update meta.json and package.json
$brandName = if ($Brand) { $Brand } elseif ($Template -eq "job-alert-3d") { "gitcommitcareer" } else { "tech-explainer" }
@{ id = $Slug; name = $Slug; basedOn = $Template; brand = $brandName } | ConvertTo-Json | Set-Content (Join-Path $dst "meta.json") -Encoding UTF8

$pkgPath = Join-Path $dst "package.json"
if (Test-Path $pkgPath) {
  $pkg = Get-Content $pkgPath -Raw | ConvertFrom-Json
  $pkg.name = $Slug
  $pkg | ConvertTo-Json -Depth 10 | Set-Content $pkgPath -Encoding UTF8
}

if ($ScriptText.Trim().Length -gt 0) {
  & (Join-Path $PSScriptRoot "build-voice.ps1") -Slug $Slug -ScriptText $ScriptText -Voice $Voice -Speed $Speed
}

Write-Host "Scaffolded reel: $dst (template=$Template, brand=$brandName)"
