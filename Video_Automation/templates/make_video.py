#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
تجميع فيديو من صور + تعليق صوتي.

بيوزّع الصور على طول الصوت بالتساوي، ويطلع فيديو MP4 جاهز.

الاستخدام:
    python make_video.py --images 03_visuals --audio 02_audio/voice.wav --out draft.mp4

خيارات:
    --size 1080x1920     مقاس الفيديو (الافتراضي 1920x1080)
    --fps 30             عدد الإطارات في الثانية
    --order              ملف نصي فيه أسماء الصور بالترتيب، سطر لكل صورة

بيحتاج FFmpeg متثبت. مفيش أي مكتبة Python خارجية.
"""
import argparse
import os
import subprocess
import sys
import tempfile

IMG_EXT = (".png", ".jpg", ".jpeg", ".webp", ".bmp", ".tif", ".tiff")


def die(msg):
    print("❌ " + msg)
    sys.exit(1)


def run(cmd):
    try:
        subprocess.run(cmd, check=True)
    except FileNotFoundError:
        die("FFmpeg مش موجود. ثبّته من SETUP.md")
    except subprocess.CalledProcessError:
        die("FFmpeg وقف بمشكلة. شوف الرسالة اللي فوق.")


def media_duration(path):
    out = subprocess.check_output(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration",
         "-of", "default=nw=1:nk=1", path],
        text=True,
    )
    return float(out.strip())


def collect_images(folder, order_file=None):
    if order_file:
        with open(order_file, encoding="utf-8") as f:
            names = [line.strip() for line in f if line.strip()]
        files = [os.path.join(folder, n) if not os.path.isabs(n) else n for n in names]
        missing = [p for p in files if not os.path.isfile(p)]
        if missing:
            die("مش لاقي الصور دي: " + ", ".join(missing))
        return files

    files = [
        os.path.join(folder, n)
        for n in sorted(os.listdir(folder))
        if n.lower().endswith(IMG_EXT)
    ]
    if not files:
        die(f"مفيش صور في المجلد: {folder}")
    return files


def concat_escape(path):
    return path.replace("\\", "\\\\").replace("'", "'\\''")


def main():
    ap = argparse.ArgumentParser(description="تجميع صور + صوت في فيديو")
    ap.add_argument("--images", required=True, help="مجلد الصور")
    ap.add_argument("--audio", required=True, help="ملف الصوت")
    ap.add_argument("--out", default="draft.mp4", help="ملف الفيديو الناتج")
    ap.add_argument("--size", default="1920x1080", help="المقاس، مثال 1080x1920")
    ap.add_argument("--fps", default="30", help="عدد الإطارات في الثانية")
    ap.add_argument("--order", default=None, help="ملف نصي بترتيب الصور")
    args = ap.parse_args()

    if not os.path.isdir(args.images):
        die("مجلد الصور مش موجود: " + args.images)
    if not os.path.isfile(args.audio):
        die("ملف الصوت مش موجود: " + args.audio)

    images = collect_images(args.images, args.order)
    total = media_duration(args.audio)
    per = total / len(images)

    w, h = args.size.lower().split("x")
    vf = (
        f"scale={w}:{h}:force_original_aspect_ratio=decrease,"
        f"pad={w}:{h}:(ow-iw)/2:(oh-ih)/2:color=black,"
        f"setsar=1,fps={args.fps},format=yuv420p"
    )

    print(f"🎬 {len(images)} صورة، الصوت {total:.1f} ثانية، كل صورة {per:.1f} ثانية")

    tmpdir = tempfile.mkdtemp(prefix="makevideo-")
    listfile = os.path.join(tmpdir, "list.txt")
    silent = os.path.join(tmpdir, "video.mp4")

    with open(listfile, "w", encoding="utf-8") as f:
        for img in images:
            f.write(f"file '{concat_escape(os.path.abspath(img))}'\n")
            f.write(f"duration {per:.3f}\n")
        # آخر صورة لازم تتكرر مرة بدون مدة، ده شرط في FFmpeg
        f.write(f"file '{concat_escape(os.path.abspath(images[-1]))}'\n")

    run([
        "ffmpeg", "-hide_banner", "-loglevel", "error", "-y",
        "-f", "concat", "-safe", "0", "-i", listfile,
        "-vf", vf, "-c:v", "libx264", "-preset", "medium", "-crf", "20",
        silent,
    ])

    out_dir = os.path.dirname(os.path.abspath(args.out))
    os.makedirs(out_dir, exist_ok=True)

    run([
        "ffmpeg", "-hide_banner", "-loglevel", "error", "-y",
        "-i", silent, "-i", args.audio,
        "-c:v", "copy", "-c:a", "aac", "-b:a", "192k",
        "-shortest", "-movflags", "+faststart",
        args.out,
    ])

    print("✅ الفيديو جاهز: " + args.out)


if __name__ == "__main__":
    main()
