#!/usr/bin/env bash
# ============================================================
# قص فترات السكوت من الفيديو أو الصوت تلقائياً (auto-editor)
#
# الاستخدام:
#   bash cut_silence.sh تسجيلي.mp4 [الناتج.mp4]
#   bash cut_silence.sh تسجيلي.mp4 out.mp4 --margin 0.2s
# ============================================================
set -euo pipefail

IN="${1:-}"
shift || true
OUT="${1:-}"
if [ -n "${OUT:-}" ]; then shift || true; fi
EXTRA=("$@")

if [ -z "$IN" ]; then
  echo "الاستخدام: bash cut_silence.sh تسجيلي.mp4 [الناتج.mp4]"
  exit 1
fi
[ -f "$IN" ] || { echo "مش موجود: $IN"; exit 1; }

if ! command -v auto-editor >/dev/null 2>&1; then
  echo "محتاج auto-editor. نزّله بالأمر:"
  echo "  pip install auto-editor"
  exit 1
fi

if [ -z "${OUT:-}" ]; then
  OUT="$(dirname "$IN")/$(basename "${IN%.*}")-مقصوص.mp4"
fi

echo "✂️  بيقص السكوت من: $IN"
auto-editor "$IN" --output "$OUT" "${EXTRA[@]:-}"
echo "✅ جاهز: $OUT"
