# Sci-Fi Notifications on Arch (Dunst + Piper TTS)

A lightweight “ship AI” notification voice system for Arch Linux:
- Reads notifications aloud with a sci-fi tone
- Speaks different lines depending on urgency/type
- Optional hooks for terminal events (git, downloads, errors)

## What this repo contains
- `scripts/sound.sh` — dunst script handler (voice on notify)
- `scripts/explorer-say` — reusable TTS helper
- `config/dunst/dunstrc` — example dunst config with `script = ...`

## Requirements
- `dunst`
- `pipewire` + `wireplumber`
- `piper-tts` (AUR: `piper-tts-git`)
- `pw-cat` (PipeWire tool)

## Install
1) Copy scripts:
```bash
mkdir -p ~/.config/dunst ~/.local/bin
cp scripts/sound.sh ~/.config/dunst/sound.sh
cp scripts/explorer-say ~/.local/bin/explorer-say
chmod +x ~/.config/dunst/sound.sh ~/.local/bin/explorer-say

