#!/bin/bash
export PATH="/usr/local/bin:/usr/bin:/bin"

MODEL="$HOME/.local/share/piper/en_US-lessac-medium.onnx"
CONF="$HOME/.local/share/piper/en_US-lessac-medium.onnx.json"
HORN="$HOME/.local/share/sfx/war_horn.wav"

VOICE="/tmp/dunst_voice.wav"
MIX="/tmp/dunst_mix.wav"
LOG="/tmp/dunst_sound.log"

echo "$(date) urgency=${DUNST_URGENCY:-unset} summary=${DUNST_SUMMARY:-unset}" >> "$LOG"

[ -f "$MODEL" ] || exit 0
[ -f "$CONF" ]  || exit 0

# pick line
urg="${DUNST_URGENCY:-normal}"
if [ "$urg" = "critical" ] || [ "$urg" = "CRITICAL" ]; then
  line="Compilation error detected."
else
  line="Notification received."
fi

# generate voice (slightly smoother)
echo "$line" | /usr/bin/piper-tts \
  --model "$MODEL" \
  --config "$CONF" \
  --length-scale 1.06 \
  --noise-scale 0.55 \
  --sentence-silence 0.10 \
  --output_file "$VOICE" >/dev/null 2>&1

[ -s "$VOICE" ] || exit 0

# if horn missing, just play voice
if [ ! -f "$HORN" ]; then
  (/usr/bin/pw-cat -p "$VOICE" >/dev/null 2>&1) &
  exit 0
fi

# Mix: horn low + voice boosted (so you always hear her)
# horn volume 0.22 is "mission/war bed" level; voice volume 1.35 keeps her present.
# duration=first keeps it as long as the voice (prevents long horn after)
 /usr/bin/ffmpeg -y -loglevel error \
  -i "$VOICE" -i "$HORN" \
  -filter_complex "\
[0:a]volume=1.35[vc]; \
[1:a]volume=0.22[hn]; \
[vc][hn]amix=inputs=2:duration=first:dropout_transition=0,alimiter=limit=0.95" \
  -c:a pcm_s16le "$MIX" || { (/usr/bin/pw-cat -p "$VOICE" >/dev/null 2>&1) & exit 0; }

[ -s "$MIX" ] || { (/usr/bin/pw-cat -p "$VOICE" >/dev/null 2>&1) & exit 0; }

/usr/bin/pw-cat -p "$VOICE" >/dev/null 2>&1 &
exit 0
