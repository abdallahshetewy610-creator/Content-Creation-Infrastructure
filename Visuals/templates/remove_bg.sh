#!/usr/bin/env bash
# ============================================================
# إزالة خلفية صورة أو مجلد صور كامل (rembg)
#
# الاستخدام:
#   bash remove_bg.sh صورة.png
#   bash remove_bg.sh مجلد-الصور/
# الناتج: ملفات PNG بخلفية شفافة
# ============================================================
set -euo pipefail

IN="${1:-}"
OUT="${2:-}"

if [ -z "$IN" ]; then
  echo "الاستخدام: bash remove_bg.sh صورة.png [أو-مجلد]"
  exit 1
fi
[ -e "$IN" ] || { echo "مش موجود: $IN"; exit 1; }

RUN=""
if command -v rembg >/dev/null 2>&1; then
  RUN="rembg"
elif python3 -c "import rembg" >/dev/null 2>&1; then
  RUN="python3 -m rembg"
elif python -c "import rembg" >/dev/null 2>&1; then
  RUN="python -m rembg"
else
  echo "rembg مش متثبت. نزّله بالأمر:"
  echo "  pip install \"rembg[cpu]\""
  exit 1
fi

if [ -d "$IN" ]; then
  OUT="${OUT:-${IN%/}-بدون-خلفية}"
  mkdir -p "$OUT"
  echo "🖼️  بيشيل الخلفية من كل صور: $IN"
  $RUN p "$IN" "$OUT"
  echo "✅ الناتج في: $OUT"
else
  OUT="${OUT:-$(dirname "$IN")/$(basename "${IN%.*}")-بدون-خلفية.png}"
  echo "🖼️  بيشيل الخلفية من: $IN"
  $RUN i "$IN" "$OUT"
  echo "✅ الناتج: $OUT"
fi
