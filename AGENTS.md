# Vidgen — Automated Reels Workspace

This repository builds animated Instagram Reels (`1080×1920`, `30 fps`) using **HyperFrames (`0.8.143`)**, **FFmpeg**, **Whisper.cpp**, and **Kokoro ONNX**.

## Folder Structure
- `brands/` — Brand presets (`gitcommitcareer.json`, `tech-explainer.json`, `iron-creator.json`).
- `shared/` — Canonical assets (`avatars/creator-avatar.jpg`, `sfx/pop.mp3`, `sfx/whoosh.mp3`, `lib/three.*`, `logos/`).
- `templates/` — Structured template library (`templates/manifest.json`, `templates/README.md`):
  - `templates/job-alert-3d/` — 15s GitCommitCareer 3D character job alert reel (`bg-stage`, `branding-overlay`, `character-3d`, `scene1`–`scene5`).
  - `templates/ui-explainer-grid/` — 44s 9-scene clean grid UI-card + code/workflow + synced dark-pill captions reel (`template.schema.json` documents every slot).
- `scripts/` — Automation pipeline:
  - `scripts/new-reel.ps1` — Clones any template into `reels/<slug>/` and syncs `shared/` assets.
  - `scripts/build-voice.ps1` — Trims/normalizes `voice-inbox/<file>` OR synthesizes Kokoro TTS (`-16 LUFS`), then runs `whisper-cli.exe` for word timestamps.
  - `scripts/render-reel.ps1` — Runs `hyperframes check --json` gate, renders `--quality delivery`, and copies final MP4 to `exports/<slug>.mp4`.
- `voice-inbox/` — Drop fresh human `.m4a` / `.wav` / `.mp3` recordings here per reel.
- `reels/` — Active working HyperFrames projects (`reels/<slug>/`).
- `exports/` — Final upload-ready `.mp4` files (gitignored).

## Template Reuse Workflow
When the user asks to reuse an older template:
1. Check `templates/manifest.json` (and `templates/<id>/template.schema.json` if present) to match the template (`job-alert-3d` vs `ui-explainer-grid`).
2. Scaffold `reels/<slug>/` using `.\scripts\new-reel.ps1 -Template <id> -Slug <slug>`.
3. Generate or process voiceover via `.\scripts\build-voice.ps1`, sync scene cuts & captions to `vo_transcript.json`, and render via `.\scripts\render-reel.ps1 -Slug <slug>`.
4. For `job-alert-3d` reels, enforce all GitCommitCareer branding rules below. For `ui-explainer-grid` reels, preserve the grid/dark-grid craft and synced dark-pill captions unless the user specifies another brand.

## Non-Negotiable Branding & Accuracy Rules (GitCommitCareer)
1. **Creator Branding**:
   - Page Name: **GitCommitCareer** (`@gitcommitcareer`)
   - Avatar: `shared/avatars/creator-avatar.jpg` (never regenerate or swap unless user provides a new one)
   - Top-left pill: `JOB ALERT | <MONTH YEAR>`
   - Scene 5 end CTA: `"Follow GitCommitCareer for more"` with animated `+ Follow` button and smartphone card showing `GitCommitCareer` / `@gitcommitcareer`.
2. **Company Logos**:
   - Always fetch/use the **real official logo** (from user upload or the company's official website). Never invent or approximate a logo.
3. **Content Accuracy**:
   - Never invent salary/CTC, eligibility, batch, WFH, or requirements. Omit anything not provided.
   - 3D platform badge on the orange pedestal (`character-3d.html`): `"JOB"` by default (or `"WFH"` only when explicitly remote/WFH).
4. **Layout & Contrast**:
   - Keep `character-3d.html` in the lower-middle zone (`y ≈ 920–1580px`) and scene cards above `y ≈ 900px` so there is zero overlap with the character's head or laptop.
   - Always run `npx --yes hyperframes@0.8.143 check --json` after edits and fix any errors or contrast failures before rendering.

## Voiceover & Audio Rules
- **For `job-alert-3d` (GitCommitCareer)**: No synthetic AI voice (Kokoro) and no voice cloning unless explicitly requested. Use the script-first human voice workflow (`voice-inbox/` -> `-16 LUFS` -> `whisper-cli.exe`).
- **For `ui-explainer-grid` / explainers**: Use `voice-inbox/` if provided, otherwise Kokoro ONNX (`am_michael`, `-16 LUFS`) + `whisper-cli.exe` word-level timestamp sync.
- **SFX**: `assets/sfx/pop.mp3` (`data-media-start="0.09"`) and `assets/sfx/whoosh.mp3` (`data-media-start="0.80"`), ducked under voiceover (`data-volume="0.24"`–`"0.36"`).

## Installed Local Tools
- Node.js `v22.20.0`, FFmpeg/FFprobe `9.0.2`, Chrome, Python `3.11.9`
- Python venv: `C:\Users\Dikshant\video-tools\Scripts\python.exe` (`HYPERFRAMES_PYTHON`) with `torch`, `torchaudio`, `librosa`, `demucs`, `kokoro-onnx`, `transformers`
- `whisper-cli.exe`: `C:\Users\Dikshant\whisper-cpp\Release\whisper-cli.exe` (`1.9.6`)
- Whisper model: `C:\Users\Dikshant\.cache\hyperframes\whisper\models\ggml-large-v3.bin`
- HyperFrames CLI pinned in project: `npx --yes hyperframes@0.8.143`
