#!/usr/bin/env bash
# ============================================================
# توحيد مقاس كل الصور في مجلد، من غير تشويه
# الصورة بتتحط كاملة في النص، والفراغ بيتملى أسود.
#
# الاستخدام:
#   bash resize_images.sh مجلد-الصور 1080 1920   # ريلز
#   bash resize_images.sh مجلد-الصور 1920 1080   # يوتيوب
# ============================================================
set -euo pipefail

DIR="${1:-}"
W="${2:-1080}"
H="${3:-1920}"

if [ -z "$DIR" ]; then
  echo "الاستخدام: bash resize_images.sh مجلد-الصور [العرض] [الطول]"
  exit 1
fi
[ -d "$DIR" ] || { echo "المجلد مش موجود: $DIR"; exit 1; }
command -v ffmpeg >/dev/null 2>&1 || { echo "FFmpeg مش متثبت. شوف SETUP.md"; exit 1; }

OUT="$DIR/مقاس-${W}x${H}"
mkdir -p "$OUT"

count=0
shopt -s nullglob nocaseglob
for f in "$DIR"/*.png "$DIR"/*.jpg "$DIR"/*.jpeg "$DIR"/*.webp; do
  base="$(basename "${f%.*}")"
  ffmpeg -hide_banner -loglevel error -y -i "$f" \
    -vf "scale=${W}:${H}:force_original_aspect_ratio=decrease,pad=${W}:${H}:(ow-iw)/2:(oh-ih)/2:color=black,setsar=1" \
    -frames:v 1 -q:v 2 "$OUT/${base}.jpg"
  count=$((count+1))
  echo "  ✔ ${base}.jpg"
done

echo "✅ اتعدّل مقاس $count صورة. الناتج في: $OUT"
