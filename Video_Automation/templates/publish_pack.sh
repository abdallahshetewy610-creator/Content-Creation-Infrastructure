#!/usr/bin/env bash
# ============================================================
# أمر واحد يطلعلك كل ملفات النشر:
#   final.mp4   (أفقي 1920x1080 بترجمة محروقة)
#   reels.mp4   (رأسي 1080x1920 بترجمة محروقة)
#
# الطريقة: الترجمة بتتحرق على كل مقاس لوحده، عشان
# متطلعش نسخة مكررة من النص في خلفية الريلز الضبابية.
#
# الاستخدام:
#   bash publish_pack.sh draft.mp4 ترجمة.srt [مجلد-الناتج]
# ============================================================
set -euo pipefail

DRAFT="${1:-}"
SRT="${2:-}"
OUTDIR="${3:-}"

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ -z "$DRAFT" ] || [ -z "$SRT" ]; then
  echo "الاستخدام: bash publish_pack.sh draft.mp4 ترجمة.srt [مجلد-الناتج]"
  exit 1
fi
[ -f "$DRAFT" ] || { echo "الفيديو مش موجود: $DRAFT"; exit 1; }
[ -f "$SRT" ]   || { echo "الترجمة مش موجودة: $SRT"; exit 1; }

if [ -z "$OUTDIR" ]; then
  OUTDIR="$(dirname "$DRAFT")"
fi
mkdir -p "$OUTDIR"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

echo "① نسخة أفقية بترجمة..."
bash "$HERE/burn_subtitles.sh" "$DRAFT" "$SRT" "$OUTDIR/final.mp4"

echo "② نسخة رأسية من غير ترجمة..."
bash "$HERE/reels_9x16.sh" "$DRAFT" "$WORK/reels-raw.mp4"

echo "③ حرق الترجمة على النسخة الرأسية..."
FONT_SIZE=14 MARGIN_V=35 bash "$HERE/burn_subtitles.sh" "$WORK/reels-raw.mp4" "$SRT" "$OUTDIR/reels.mp4"

echo ""
echo "✅ الملفات الجاهزة للنشر في: $OUTDIR"
ls -lh "$OUTDIR/final.mp4" "$OUTDIR/reels.mp4" | awk '{print "   " $9 "  " $5}'
echo ""
echo "قبل النشر: اتفرّج على الاتنين كامل بالصوت."
