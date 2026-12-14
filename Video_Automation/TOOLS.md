# الأدوات، Video_Automation

كل أداة **مجانية ومفتوحة المصدر**. البيانات اتأكدت من GitHub API يوم ١٤ ديسمبر ٢٠٢٦.

| الأداة | اللينك | الرخصة | آخر تحديث | بتعمل إيه |
|---|---|---|---|---|
| FFmpeg | https://github.com/FFmpeg/FFmpeg | LGPL-2.1+ (وبيبقى GPL-2.0+ لو اتبنى بـ --enable-gpl) | 2026-12-14 | المحرك الأساسي: قص، دمج، ترجمة، ضغط، تحويل صيغ |
| MoviePy | https://github.com/Zulko/moviepy | MIT | 2026-08-26 | بناء فيديو بأوامر Python |
| Subtitle Edit | https://github.com/SubtitleEdit/subtitleedit | MIT | 2026-12-14 | تعديل الترجمة وتوقيتها بالماوس |
| LosslessCut | https://github.com/mifi/lossless-cut | GPL-2.0 | 2026-12-14 | قص سريع من غير إعادة ترميز |
| OBS Studio | https://github.com/obsproject/obs-studio | GPL-2.0 | 2026-12-14 | تسجيل الشاشة والكاميرا والبث |
| Kdenlive | https://github.com/KDE/kdenlive | GPL-3.0 | 2026-12-14 | مونتاج كامل بالماوس |
| HandBrake | https://github.com/HandBrake/HandBrake | GPL-2.0 | 2026-12-14 | ضغط الفيديو بجودة عالية |
| yt-dlp | https://github.com/yt-dlp/yt-dlp | Unlicense (ملك عام) | 2026-12-13 | تنزيل فيديو من منصات كتير |
| auto-editor | https://github.com/WyattBlue/auto-editor | Unlicense (ملك عام) | 2026-12-14 | قص فترات السكوت تلقائياً |

## ملاحظات على الرخصة
- **FFmpeg**: الرخصة الرسمية LGPL v2.1+، ونصّها من ملف `LICENSE.md` في الريبو نفسه: "Most files in FFmpeg are under the GNU Lesser General Public License version 2.1 or later". الأجزاء اللي بتبقى GPL v2+ مش بتشتغل غير لو اتبنى بـ `--enable-gpl`، والبناء الافتراضي LGPL. GitHub بيعرضها "Other" لأنه فيه أكتر من ملف رخصة في المشروع.
- **Unlicense**: ملك عام، أوسع من MIT، تقدر تعمل أي حاجة. مكتوبة هنا بوضوح عشان متبقاش مفاجأة.
- **GPL**: لو عدّلت البرنامج ووزّعته، لازم تنشر تعديلاتك. للاستخدام الشخصي مفيش قيود.

## أدوات اتشالت من القائمة وليه
| الأداة | السبب |
|---|---|
| ffmpeg-python | آخر تحديث أغسطس ٢٠٢٤، متوقف. القوالب بتستخدم FFmpeg مباشرة |
| PyAV | رخصة BSD-3، مش من الرخص المطلوبة |
| OpenTimelineIO | الريبو مش متاح للفحص وقت التحقق |
| Blender | ضخم وزيادة على احتياج صناعة المحتوى الحالي |
