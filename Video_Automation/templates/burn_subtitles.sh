#!/usr/bin/env bash
# ============================================================
# حرق الترجمة العربية على الفيديو (الترجمة تبقى جزء من الصورة)
#
# الاستخدام:
#   bash burn_subtitles.sh الفيديو.mp4 الترجمة.srt [الناتج.mp4]
#   bash burn_subtitles.sh draft.mp4 ترجمة.srt final.mp4
#   FONT_SIZE=14 MARGIN_V=35 bash burn_subtitles.sh reels.mp4 ترجمة.srt reels-بترجمة.mp4
# ============================================================
set -euo pipefail

IN="${1:-}"
SRT="${2:-}"
OUT="${3:-}"

if [ -z "$IN" ] || [ -z "$SRT" ]; then
  echo "الاستخدام: bash burn_subtitles.sh الفيديو.mp4 الترجمة.srt [الناتج.mp4]"
  exit 1
fi
[ -f "$IN" ]  || { echo "الفيديو مش موجود: $IN"; exit 1; }
[ -f "$SRT" ] || { echo "ملف الترجمة مش موجود: $SRT"; exit 1; }
command -v ffmpeg >/dev/null 2>&1 || { echo "FFmpeg مش متثبت. شوف SETUP.md"; exit 1; }

OUT="${OUT:-$(dirname "$IN")/$(basename "${IN%.*}")-بترجمة.mp4}"

# لازم نهرب الحروف الخاصة اللي FFmpeg بيفهمها غلط
ESC=$(printf '%s' "$SRT" | sed "s/\\\\/\\\\\\\\/g; s/:/\\\\:/g; s/'/\\\\'/g")

FONT_SIZE="${FONT_SIZE:-20}"
MARGIN_V="${MARGIN_V:-28}"
STYLE="FontName=Arial,FontSize=${FONT_SIZE},PrimaryColour=&H00FFFFFF,OutlineColour=&H00000000,BorderStyle=1,Outline=2,Shadow=0,MarginV=${MARGIN_V},Alignment=2"

echo "📝 بيحرق الترجمة على: $IN"
ffmpeg -hide_banner -loglevel error -y -i "$IN" \
  -vf "subtitles='${ESC}':force_style='${STYLE}'" \
  -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p \
  -c:a copy -movflags +faststart "$OUT"

echo "✅ جاهز: $OUT"
