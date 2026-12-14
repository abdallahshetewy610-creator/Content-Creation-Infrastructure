# التثبيت، من الصفر

شرح لويندوز ١٠/١١. كل أمر بيتكتب في نافذة اسمها **PowerShell** (دوس زرار ويندوز، اكتب `powershell`، دوس Enter).

بعد كل أمر، اقفل النافذة وافتحها تاني عشان الأمر يشتغل.

---

## المستوى الأول: الأساسيات (اعملها النهاردة)

### ١. Python
```
winget install Python.Python.3.12
```
ده اللي بيشغّل أغلب الأدوات (Whisper، rembg، MoviePy).

### ٢. FFmpeg
```
winget install Gyan.FFmpeg
```
أهم برنامج في المكتبة كلها. بيقص، بيركّب، بيحرق ترجمة، بيضغط، وبيحوّل أي صيغة.

اتأكد إنه اتثبت:
```
ffmpeg -version
```
لو ظهر رقم إصدار، تمام.

### ٣. Git (اختياري بس مفيد)
```
winget install Git.Git
```

### ٤. مكتبات Python اللي القوالب محتاجاها
```
pip install faster-whisper moviepy pillow
```

---

## المستوى الثاني: الذكاء الاصطناعي على جهازك

### Ollama (كتابة السكربتات والترجمة)
نزّل من [ollama.com/download](https://ollama.com/download) وسطّبه، وبعدها:
```
ollama pull qwen2.5:7b
```
ده موديل بيشتغل على لابتوب عادي، كويس في العربي. لو جهازك قوي:
```
ollama pull qwen2.5:14b
```

### Piper (تحويل النص لصوت)
نزّل نسخة ويندوز من صفحة [piper1-gpl releases](https://github.com/OHF-Voice/piper1-gpl/releases)، وفك الضغط، ونزّل صوت عربي (`.onnx` + `.json`) من صفحة الموديلات في نفس الريبو.

### ComfyUI (توليد الصور)
نزّل الـ Windows portable من [صفحة ComfyUI](https://github.com/Comfy-Org/ComfyUI/releases)، فك الضغط، ودوس `run_nvidia_gpu.bat`. محتاج كارت شاشة NVIDIA. من غير كارت شاشة، استخدم [InvokeAI](https://github.com/invoke-ai/InvokeAI) بوضع المعالج أو [Upscayl](https://github.com/upscayl/upscayl) لتحسين الصور الموجودة.

---

## المستوى الثالث: برامج بالماوس (مش أوامر)

| البرنامج | اللينك | ليه |
|---|---|---|
| Kdenlive | [kdenlive.org](https://kdenlive.org/download/) | مونتاج كامل، بديل مجاني لبرامج المونتاج المدفوعة |
| OBS Studio | [obsproject.com](https://obsproject.com/download) | تسجيل الشاشة والكاميرا |
| Subtitle Edit | [github.com/SubtitleEdit/subtitleedit/releases](https://github.com/SubtitleEdit/subtitleedit/releases) | تعديل الترجمة وتوقيتها |
| LosslessCut | [github.com/mifi/lossless-cut](https://github.com/mifi/lossless-cut/releases) | قص سريع من غير ما تعيد ترميز |
| Audacity | [audacityteam.org](https://www.audacityteam.org/download/) | تنظيف الصوت |
| Upscayl | [upscayl.org](https://upscayl.org) | تكبير الصور |

---

## اختبار سريع: هل كل حاجة شغالة؟

من داخل مجلد الريبو:
```
bash Video_Automation/templates/check_setup.sh
```
السكربت بيقولك إيه اللي متثبت وإيه اللي ناقص. لو ظهر ✅ قدام FFmpeg و Python، تقدر تعمل فيديو كامل.

---

## لو حصلت مشكلة

| المشكلة | الحل |
|---|---|
| `ffmpeg is not recognized` | اقفل PowerShell وافتحها تاني. لو لسه، أعد تشغيل الجهاز. |
| `pip is not recognized` | استخدم `python -m pip install ...` بدل `pip install ...` |
| الموديل بطيء جداً | جرّب موديل أصغر: `ollama pull qwen2.5:3b` |
| ComfyUI مش بيفتح | محتاج كارت NVIDIA. استخدم InvokeAI أو Upscayl بداله. |
| الصوت فيه وشوشة | اشتغل على `Audio/templates/clean_audio.sh` الأول |
