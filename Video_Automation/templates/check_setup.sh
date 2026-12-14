#!/usr/bin/env bash
# ============================================================
# فحص سريع: إيه المتثبت وإيه الناقص
#   bash Video_Automation/templates/check_setup.sh
# ============================================================
set -uo pipefail

ok()   { printf '  ✅ %-22s %s\n' "$1" "${2:-}"; }
bad()  { printf '  ❌ %-22s %s\n' "$1" "$2"; }

echo ""
echo "فحص الأدوات:"
echo "────────────────────────────────────────────────────"

if command -v ffmpeg >/dev/null 2>&1; then
  ok "FFmpeg" "$(ffmpeg -version 2>/dev/null | head -1 | cut -d' ' -f3)"
else
  bad "FFmpeg" "نزّله: winget install Gyan.FFmpeg"
fi

if command -v ffprobe >/dev/null 2>&1; then
  ok "ffprobe" "موجود"
else
  bad "ffprobe" "بييجي مع FFmpeg، أعد تثبيته"
fi

PY="$(command -v python3 || command -v python || true)"
if [ -n "$PY" ]; then
  ok "Python" "$("$PY" --version 2>&1)"
else
  bad "Python" "نزّله: winget install Python.Python.3.12"
fi

if [ -n "$PY" ] && "$PY" -c "import faster_whisper" >/dev/null 2>&1; then
  ok "faster-whisper" "التفريغ شغال"
else
  bad "faster-whisper" "pip install faster-whisper"
fi

if command -v ollama >/dev/null 2>&1; then
  ok "Ollama" "كتابة السكربت شغالة"
else
  bad "Ollama" "نزّله من ollama.com/download"
fi

if [ -n "$PY" ] && "$PY" -c "import rembg" >/dev/null 2>&1; then
  ok "rembg" "إزالة الخلفية شغالة"
else
  bad "rembg" "pip install \"rembg[cpu]\""
fi

if command -v piper >/dev/null 2>&1 || { [ -n "$PY" ] && "$PY" -c "import piper" >/dev/null 2>&1; }; then
  ok "Piper" "تحويل النص لصوت شغال"
else
  bad "Piper" "github.com/OHF-Voice/piper1-gpl/releases"
fi

if command -v auto-editor >/dev/null 2>&1; then
  ok "auto-editor" "قص السكوت شغال"
else
  bad "auto-editor" "pip install auto-editor"
fi

if command -v git >/dev/null 2>&1; then
  ok "Git" "موجود"
else
  bad "Git" "اختياري"
fi

echo "────────────────────────────────────────────────────"
echo "لو FFmpeg و Python عليهم ✅، تقدر تعمل فيديو كامل."
echo ""
