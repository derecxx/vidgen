# Vidgen — Automated Instagram Reels Studio

Local-first, zero-budget (`1080×1920`, `30 fps`) automated Reels factory powered by **HyperFrames**, **GSAP**, **FFmpeg**, **Whisper.cpp**, and **Kokoro ONNX**.

## Repository Structure

```text
vidgen/
├── AGENTS.md                 # Agent rules, branding constraints & workflow
├── brands/                   # Brand presets (colors, handles, voice defaults)
│   ├── gitcommitcareer.json
│   ├── tech-explainer.json
│   └── iron-creator.json
├── shared/                   # Single source of truth for static assets
│   ├── avatars/              # Creator DP
│   ├── sfx/                  # pop.mp3, whoosh.mp3
│   ├── lib/                  # Three.js runtime for 3D templates
│   └── logos/                # Reusable official company/tool SVGs
├── templates/                # Reusable video templates
│   ├── manifest.json         # Template registry
│   ├── job-alert-3d/         # 15s 3D character job alert reel
│   └── ui-explainer-grid/    # 44s 9-scene UI/code explainer + synced captions
├── scripts/                  # PowerShell automation pipeline
│   ├── new-reel.ps1          # Clone template + refresh shared assets -> reels/<slug>/
│   ├── build-voice.ps1       # Voice-inbox OR Kokoro TTS -> -16 LUFS -> Whisper JSON
│   └── render-reel.ps1       # hyperframes check gate -> render -> exports/<slug>.mp4
├── voice-inbox/              # Drop human recordings here
├── reels/                    # Active HyperFrames reel projects
└── exports/                  # Upload-ready MP4s (gitignored)
```

## Quick Commands

```powershell
# 1. Create a new reel from a saved template
.\scripts\new-reel.ps1 -Template ui-explainer-grid -Slug cursor-4-plugins

# 2. Generate voiceover + Whisper word timestamps (or pass -InboxFile my-voice.m4a)
.\scripts\build-voice.ps1 -Slug cursor-4-plugins -ScriptText "Your script..."

# 3. Verify & render final MP4 into exports/cursor-4-plugins.mp4
.\scripts\render-reel.ps1 -Slug cursor-4-plugins
```

## Local Prerequisites
- Node.js `v22.20.0` + HyperFrames (`npx --yes hyperframes@0.8.143`)
- `ffmpeg` / `ffprobe` (`9.0.2`) + Chrome
- Python venv (`C:\Users\Dikshant\video-tools\Scripts\python.exe`) with `kokoro-onnx`
- `whisper-cli.exe` (`C:\Users\Dikshant\whisper-cpp\Release\whisper-cli.exe`) + `ggml-large-v3.bin`
