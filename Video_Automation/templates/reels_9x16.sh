#!/usr/bin/env bash
# ============================================================
# تجهيز نسخة ريلز رأسية 1080x1920 من أي فيديو
#
# الافتراضي: الفيديو الأصلي بيظهر كامل في النص، والخلفية
#            نسخة مكبّرة ومضبّبة منه. كده مفيش حاجة بتتقص
#            والترجمة المحروقة تفضل باينة كلها.
#
# الاستخدام:
#   bash reels_9x16.sh final.mp4 [reels.mp4] [أقصى-مدة-بالثواني]
#   bash reels_9x16.sh final.mp4 reels.mp4 60
#   MODO=crop bash reels_9x16.sh final.mp4     # قص وملء الشاشة
# ============================================================
set -euo pipefail

IN="${1:-}"
OUT="${2:-}"
MAXT="${3:-}"
MODO="${MODO:-fit}"

if [ -z "$IN" ]; then
  echo "الاستخدام: bash reels_9x16.sh final.mp4 [reels.mp4] [أقصى-مدة]"
  echo "  MODO=crop bash reels_9x16.sh final.mp4   # قص وملء الشاشة بدل الخلفية الضبابية"
  exit 1
fi
[ -f "$IN" ] || { echo "الفيديو مش موجود: $IN"; exit 1; }
command -v ffmpeg >/dev/null 2>&1 || { echo "FFmpeg مش متثبت. شوف SETUP.md"; exit 1; }

OUT="${OUT:-$(dirname "$IN")/$(basename "${IN%.*}")-ريلز.mp4}"

T_LIMIT=()
if [ -n "$MAXT" ]; then
  T_LIMIT=(-t "$MAXT")
fi

if [ "$MODO" = "crop" ]; then
  FILTER="scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,setsar=1,fps=30"
  echo "📱 بيحوّل لريلز 1080x1920 (قص وملء): $IN"
  ffmpeg -hide_banner -loglevel error -y -i "$IN" \
    -vf "$FILTER" \
    -c:v libx264 -preset medium -crf 21 -pix_fmt yuv420p \
    -c:a aac -b:a 192k -movflags +faststart \
    "${T_LIMIT[@]}" "$OUT"
else
  echo "📱 بيحوّل لريلز 1080x1920 (الفيديو كامل + خلفية ضبابية): $IN"
  ffmpeg -hide_banner -loglevel error -y -i "$IN" \
    -filter_complex "[0:v]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,gblur=sigma=28,eq=brightness=-0.12[bg];[0:v]scale=1080:1920:force_original_aspect_ratio=decrease[fg];[bg][fg]overlay=(W-w)/2:(H-h)/2,setsar=1,fps=30[v]" \
    -map "[v]" -map 0:a? \
    -c:v libx264 -preset medium -crf 21 -pix_fmt yuv420p \
    -c:a aac -b:a 192k -movflags +faststart \
    "${T_LIMIT[@]}" "$OUT"
fi

echo "✅ جاهز: $OUT"
