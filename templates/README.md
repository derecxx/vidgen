# Vidgen Reusable Reel Templates

All templates are `1080×1920`, `30 fps` HyperFrames (`0.8.143`) projects.

| Template ID | Path | Duration | Best For | Key Scene Archetypes |
| --- | --- | --- | --- | --- |
| `job-alert-3d` | `templates/job-alert-3d/` | 15s | GitCommitCareer hiring & internship reels | 3D character pedestal, company logo card, role/stipend badges, smartphone Follow CTA |
| `ui-explainer-grid` | `templates/ui-explainer-grid/` | 44s | AI tools, dev stacks, workflow & product explainers | Hook pill + 4-icon tray, 3-step checklist, GitHub repo card, 4-tile quota meter, scrolling code overlay, orbital loop, dark browser hero, code review diff, typing comment CTA, synced dark-pill captions |

## 1-Command Pipeline

```powershell
# 1. Scaffold a new reel
.\scripts\new-reel.ps1 -Template ui-explainer-grid -Slug cursor-4-plugins

# 2. Build voiceover (from voice-inbox/ OR Kokoro TTS) + word timestamps
.\scripts\build-voice.ps1 -Slug cursor-4-plugins -ScriptText "Your narration..."

# 3. Check & render final MP4 into exports/cursor-4-plugins.mp4
.\scripts\render-reel.ps1 -Slug cursor-4-plugins
```
