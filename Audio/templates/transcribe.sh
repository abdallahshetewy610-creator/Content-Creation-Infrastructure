#!/usr/bin/env bash
# ============================================================
# تحويل الصوت أو الفيديو لنص + ملف ترجمة .srt
# بيستخدم faster-whisper (سريع وبيشتغل على المعالج)
#
# الاستخدام:
#   bash transcribe.sh تسجيلي.m4a [اللغة] 
#   bash transcribe.sh تسجيلي.m4a ar
#   WHISPER_MODEL=medium bash transcribe.sh فيديو.mp4 ar
# ============================================================
set -euo pipefail

IN="${1:-}"
LANG_CODE="${2:-ar}"
MODEL="${WHISPER_MODEL:-small}"

if [ -z "$IN" ]; then
  echo "الاستخدام: bash transcribe.sh ملف-صوت-أو-فيديو [ar]"
  exit 1
fi
[ -f "$IN" ] || { echo "الملف مش موجود: $IN"; exit 1; }

PY="$(command -v python3 || command -v python || true)"
[ -n "$PY" ] || { echo "Python مش متثبت. شوف SETUP.md"; exit 1; }

if ! "$PY" -c "import faster_whisper" >/dev/null 2>&1; then
  echo "محتاج تنزّل المكتبة الأول:"
  echo "  $PY -m pip install faster-whisper"
  exit 1
fi

OUT="${IN%.*}.srt"

echo "🎤 بيفرّغ: $IN  (موديل: $MODEL، لغة: $LANG_CODE)"
"$PY" - "$IN" "$OUT" "$MODEL" "$LANG_CODE" <<'PY_END'
import sys, datetime
from faster_whisper import WhisperModel

src, dst, model_size, lang = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]

def stamp(t):
    ms = int(round(t * 1000))
    h, ms = divmod(ms, 3600000)
    m, ms = divmod(ms, 60000)
    s, ms = divmod(ms, 1000)
    return f"{h:02d}:{m:02d}:{s:02d},{ms:03d}"

model = WhisperModel(model_size, device="cpu", compute_type="int8")
segments, info = model.transcribe(
    src,
    language=None if lang in ("", "auto") else lang,
    vad_filter=True,
    beam_size=5,
)

lines = []
for i, seg in enumerate(segments, 1):
    text = seg.text.strip()
    if not text:
        continue
    lines.append(f"{i}\n{stamp(seg.start)} --> {stamp(seg.end)}\n{text}\n")

with open(dst, "w", encoding="utf-8") as f:
    f.write("\n".join(lines))

print(f"✅ اتحفظ {len(lines)} سطر في: {dst}")
PY_END

echo "   عدّل التوقيت لو محتاج في Subtitle Edit، وبعدها اعمله حرق على الفيديو."
