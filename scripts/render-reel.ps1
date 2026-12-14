param(
  [Parameter(Mandatory = $true)]
  [string]$Slug,

  [switch]$SkipCheck
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$reelDir = Join-Path $root "reels\$Slug"
$exportsDir = Join-Path $root "exports"
$outLocal = Join-Path $reelDir "$Slug.mp4"
$outExport = Join-Path $exportsDir "$Slug.mp4"

if (-not (Test-Path $reelDir)) {
  throw "Reel project not found: $reelDir"
}

Push-Location $reelDir
try {
  if (-not $SkipCheck) {
    $checkJson = npx --yes hyperframes@0.8.143 check --json
    $checkObj = $checkJson | ConvertFrom-Json
    if (-not $checkObj.ok) {
      Write-Error "hyperframes check failed for $Slug. Run 'npx --yes hyperframes@0.8.143 check --json' inside $reelDir."
    }
  }

  npx --yes hyperframes@0.8.143 render --quality delivery -o $outLocal
  if ($LASTEXITCODE -ne 0) {
    throw "Render failed with exit code $LASTEXITCODE"
  }

  New-Item -ItemType Directory -Force -Path $exportsDir | Out-Null
  Copy-Item $outLocal $outExport -Force
  Write-Host "Exported ready MP4: $outExport"
} finally {
  Pop-Location
}
