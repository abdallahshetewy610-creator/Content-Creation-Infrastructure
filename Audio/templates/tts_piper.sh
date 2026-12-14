#!/usr/bin/env bash
# ============================================================
# تحويل نص مكتوب لصوت بشري (Piper)، أوفلاين ومجاني
#
# الاستخدام:
#   bash tts_piper.sh السكربت.txt [الناتج.wav]
#   PIPER_VOICE=/path/ar_JO-kareem-medium.onnx bash tts_piper.sh نص.txt
# ============================================================
set -euo pipefail

TXT="${1:-}"
OUT="${2:-}"
VOICE="${PIPER_VOICE:-}"

if [ -z "$TXT" ]; then
  echo "الاستخدام: bash tts_piper.sh السكربت.txt [الناتج.wav]"
  exit 1
fi
[ -f "$TXT" ] || { echo "الملف مش موجود: $TXT"; exit 1; }

if [ -z "$OUT" ]; then
  OUT="$(dirname "$TXT")/$(basename "${TXT%.*}").wav"
fi

if [ -z "$VOICE" ]; then
  echo "لازم تحدد صوت عربي. نزّل ملف .onnx من صفحة موديلات Piper، وبعدها:"
  echo "  PIPER_VOICE=/path/ar_JO-kareem-medium.onnx bash tts_piper.sh $TXT"
  exit 1
fi
[ -f "$VOICE" ] || { echo "ملف الصوت مش موجود: $VOICE"; exit 1; }

if command -v piper >/dev/null 2>&1; then
  # نسخة Piper القديمة/الويندوز
  piper --model "$VOICE" --output_file "$OUT" < "$TXT"
elif python3 -c "import piper" >/dev/null 2>&1; then
  # piper1-gpl (pip)
  python3 -m piper -m "$VOICE" -f "$OUT" -i "$TXT"
else
  echo "Piper مش متثبت. نزّله من https://github.com/OHF-Voice/piper1-gpl/releases"
  exit 1
fi

echo "✅ الصوت جاهز: $OUT"

# توحيد المستوى عشان يبقى مناسب للنشر
if command -v ffmpeg >/dev/null 2>&1; then
  ffmpeg -hide_banner -loglevel error -y -i "$OUT" \
    -af "loudnorm=I=-14:TP=-1.5:LRA=11" -ar 48000 -ac 1 "$OUT.tmp.wav" \
    && mv "$OUT.tmp.wav" "$OUT"
  echo "   والمستوى اتظبط على -14 LUFS"
fi
