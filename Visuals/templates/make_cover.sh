#!/usr/bin/env bash
# ============================================================
# غلاف فيديو جاهز 1280x720 من أي صورة
#   - يقص الصورة صح من غير تشويه
#   - يظبط السطوع والتشبع عشان النص يبان فوقها
#
# الاستخدام:
#   bash make_cover.sh صورة.png [غلاف.jpg]
# ملاحظة: اكتب النص العربي في Kdenlive أو أي محرر صور،
#         مش هنا، لأن FFmpeg بيكسّر حروف العربي.
# ============================================================
set -euo pipefail

IN="${1:-}"
OUT="${2:-}"

if [ -z "$IN" ]; then
  echo "الاستخدام: bash make_cover.sh صورة.png [غلاف.jpg]"
  exit 1
fi
[ -f "$IN" ] || { echo "مش موجود: $IN"; exit 1; }
command -v ffmpeg >/dev/null 2>&1 || { echo "FFmpeg مش متثبت. شوف SETUP.md"; exit 1; }

OUT="${OUT:-$(dirname "$IN")/غلاف.jpg}"

ffmpeg -hide_banner -loglevel error -y -i "$IN" \
  -vf "scale=1280:720:force_original_aspect_ratio=increase,crop=1280:720,eq=brightness=-0.05:contrast=1.05:saturation=1.15,setsar=1" \
  -frames:v 1 -q:v 2 "$OUT"

echo "✅ الغلاف جاهز: $OUT  (1280x720)"
