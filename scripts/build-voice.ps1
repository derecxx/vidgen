param(
  [Parameter(Mandatory = $true)]
  [string]$Slug,

  [string]$InboxFile = "",
  [string]$ScriptText = "",
  [string]$Voice = "am_michael",
  [double]$Speed = 1.08
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$reelDir = Join-Path $root "reels\$Slug"
if (-not (Test-Path $reelDir)) {
  throw "Reel project not found: $reelDir"
}

$py = "C:\Users\Dikshant\video-tools\Scripts\python.exe"
$synth = "C:\Users\Dikshant\.cache\hyperframes\tts\synth-v3.py"
$model = "C:\Users\Dikshant\.cache\hyperframes\tts\models\kokoro-v1.0.onnx"
$voices = "C:\Users\Dikshant\.cache\hyperframes\tts\voices\voices-v1.0.bin"
$whisper = "C:\Users\Dikshant\whisper-cpp\Release\whisper-cli.exe"
$wModel = "C:\Users\Dikshant\.cache\hyperframes\whisper\models\ggml-large-v3.bin"

$audioDir = Join-Path $reelDir "assets\audio"
New-Item -ItemType Directory -Force -Path $audioDir | Out-Null

$rawWav = Join-Path $audioDir "vo_raw.wav"
$outMp3 = Join-Path $audioDir "vo.mp3"
$wav16k = Join-Path $audioDir "vo_16k.wav"
$trBase = Join-Path $audioDir "vo_transcript"

if ($InboxFile.Trim().Length -gt 0) {
  $srcAudio = if ([System.IO.Path]::IsPathRooted($InboxFile)) { $InboxFile } else { Join-Path $root "voice-inbox\$InboxFile" }
  if (-not (Test-Path $srcAudio)) {
    throw "Voice inbox file not found: $srcAudio"
  }
  & ffmpeg -y -i $srcAudio -af "silenceremove=start_periods=1:start_threshold=-40dB:stop_periods=-1:stop_duration=0.35:stop_threshold=-40dB,loudnorm=I=-16:TP=-1.5:LRA=11" -ar 44100 -ac 2 $outMp3 2>$null
} elseif ($ScriptText.Trim().Length -gt 0) {
  & $py $synth $model $voices $ScriptText $Voice $Speed $rawWav "en-us"
  & ffmpeg -y -i $rawWav -af "loudnorm=I=-16:TP=-1.5:LRA=11" -ar 44100 -ac 2 $outMp3 2>$null
  Remove-Item $rawWav -Force -ErrorAction SilentlyContinue
} else {
  throw "Provide either -InboxFile or -ScriptText."
}

& ffmpeg -y -i $outMp3 -ar 16000 -ac 1 $wav16k 2>$null
& $whisper -m $wModel -f $wav16k -ojf -of $trBase 2>$null
Remove-Item $wav16k -Force -ErrorAction SilentlyContinue

$dur = & ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 $outMp3
Write-Host "Built voiceover ($dur s): $outMp3"
Write-Host "Timestamps JSON: $trBase.json"
