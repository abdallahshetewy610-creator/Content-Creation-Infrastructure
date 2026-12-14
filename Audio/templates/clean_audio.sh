#!/usr/bin/env bash
# ============================================================
# تنظيف تسجيل صوتي وتحويله لملف جاهز للمونتاج
#   - يشيل الوشوشة (afftdn)
#   - يقطع الترددات الواطية والعالية الزيادة
#   - يوحّد مستوى الصوت على -14 LUFS (معيار يوتيوب وتيك توك)
#
# الاستخدام:
#   bash clean_audio.sh تسجيلي.m4a [الملف-الناتج.wav]
# ============================================================
set -euo pipefail

IN="${1:-}"
OUT="${2:-}"

if [ -z "$IN" ]; then
  echo "الاستخدام: bash clean_audio.sh تسجيلي.m4a [الناتج.wav]"
  exit 1
fi
[ -f "$IN" ] || { echo "الملف مش موجود: $IN"; exit 1; }
command -v ffmpeg >/dev/null 2>&1 || { echo "FFmpeg مش متثبت. شوف SETUP.md"; exit 1; }

if [ -z "$OUT" ]; then
  OUT="$(dirname "$IN")/$(basename "${IN%.*}")-نظيف.wav"
fi

echo "🎧 بينظّف: $IN"
ffmpeg -hide_banner -loglevel error -y -i "$IN" \
  -af "highpass=f=80,lowpass=f=14000,afftdn=nf=-25,loudnorm=I=-14:TP=-1.5:LRA=11" \
  -ar 48000 -ac 1 -c:a pcm_s16le "$OUT"

echo "✅ خلص: $OUT"
echo "   المستوى اتظبط على -14 LUFS (مناسب للنشر مباشرة)"
