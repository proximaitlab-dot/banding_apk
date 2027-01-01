#!/usr/bin/env python3
# ─────────────────────────────────────────────────────────────
#  REBRAND — এক কমান্ডে পুরো অ্যাপ white-label করে।
#  ব্যবহার:  python3 tool/rebrand.py
#  আগে branding/brand.json এডিট করুন + branding/assets/logo.png বদলান।
#  তারপর কমিট+পুশ করলে GitHub Actions branded APK বানাবে।
#
#  যা বদলায়: app নাম, ট্যাগলাইন, package id, launcher আইকন,
#  native splash (লোগো+রং), in-app লোগো, primary রং।
# ─────────────────────────────────────────────────────────────
import json, os, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
os.chdir(ROOT)

def log(m): print("  •", m)

def hex2rgba(h):
    h = h.lstrip('#')
    return tuple(int(h[i:i+2], 16) for i in (0, 2, 4)) + (255,)

def hex2argb(h):
    return "0xFF" + h.lstrip('#').upper()

cfg = json.loads(Path("branding/brand.json").read_text(encoding="utf-8"))
name        = cfg["appName"]
tagline     = cfg.get("tagline", "")
pkg         = cfg["packageId"]
primary     = cfg.get("primaryColor", "#2563EB")
primaryDeep = cfg.get("primaryDeepColor", "#1E3A8A")
splashColor = cfg.get("splashColor", primary)
logo_path   = cfg.get("logo", "branding/assets/logo.png")

print(f"Rebranding → {name}  ({pkg})")

# 1) Dart branding constants
def dart_escape(s): return s.replace("\\", "\\\\").replace("'", "\\'")
bf = Path("lib/core/branding/app_branding.dart")
s = bf.read_text(encoding="utf-8")
s = re.sub(r"static const String name = '.*?';",
           f"static const String name = '{dart_escape(name)}';", s)
s = re.sub(r"static const String tagline = '.*?';",
           f"static const String tagline = '{dart_escape(tagline)}';", s)
bf.write_text(s, encoding="utf-8"); log("app_branding.dart")

# 2) Android app label
mf = Path("android/app/src/main/AndroidManifest.xml")
s = mf.read_text(encoding="utf-8")
s = re.sub(r'android:label="[^"]*"', f'android:label="{name}"', s, count=1)
mf.write_text(s, encoding="utf-8"); log("AndroidManifest label")

# 3) applicationId শুধু (namespace বদলানো যাবে না — MainActivity ওই package-এ
#    থাকে, namespace বদলালে অ্যাপ খুলেই crash করে। applicationId আলাদা হওয়া বৈধ।)
gf = Path("android/app/build.gradle.kts")
s = gf.read_text(encoding="utf-8")
s = re.sub(r'applicationId = "[^"]*"', f'applicationId = "{pkg}"', s)
gf.write_text(s, encoding="utf-8"); log("build.gradle.kts applicationId")

# 4) primary colours
cf = Path("lib/core/theme/colors.dart")
s = cf.read_text(encoding="utf-8")
s = re.sub(r"static const primary = Color\(0x[0-9A-Fa-f]{8}\);",
           f"static const primary = Color({hex2argb(primary)});", s)
s = re.sub(r"static const primaryDeep = Color\(0x[0-9A-Fa-f]{8}\);",
           f"static const primaryDeep = Color({hex2argb(primaryDeep)});", s)
cf.write_text(s, encoding="utf-8"); log("colors.dart primary")

# 5) splash background colour (both xml spots)
colf = Path("android/app/src/main/res/values/colors.xml")
s = colf.read_text(encoding="utf-8")
s = re.sub(r'(<color name="splash_bg">)#[0-9A-Fa-f]{6}(</color>)',
           rf'\g<1>{splashColor}\g<2>', s)
colf.write_text(s, encoding="utf-8")
for v in ["values-v31/styles.xml", "values-night-v31/styles.xml"]:
    p = Path("android/app/src/main/res") / v
    if p.exists():
        t = p.read_text(encoding="utf-8")
        t = re.sub(r'(windowSplashScreenBackground">)#[0-9A-Fa-f]{6}(<)',
                   rf'\g<1>{splashColor}\g<2>', t)
        p.write_text(t, encoding="utf-8")
log("splash background colour")

# 6) logos / icons (needs Pillow)
try:
    from PIL import Image, ImageDraw
except ImportError:
    print("! Pillow নেই — আইকন/লোগো স্কিপ। ইনস্টল: pip install Pillow")
    sys.exit(0)

logo = Image.open(logo_path).convert("RGBA")
bbox = logo.getbbox(); logo_c = logo.crop(bbox) if bbox else logo
RED = None  # icon background = logo-এর কোণার রং নয়, নিচে red fallback

# in-app logo asset
Image.open(logo_path).convert("RGBA").save("assets/images/logo.png")
log("assets/images/logo.png")

# adaptive foreground (transparent, logo centred ~62%)
for dpi, sz in {"mdpi":108,"hdpi":162,"xhdpi":216,"xxhdpi":324,"xxxhdpi":432}.items():
    c = Image.new("RGBA", (sz, sz), (0,0,0,0))
    k = int(sz*0.62); lg = logo_c.resize((k,k), Image.LANCZOS)
    c.paste(lg, ((sz-k)//2,(sz-k)//2), lg)
    c.save(f"android/app/src/main/res/drawable-{dpi}/ic_launcher_foreground.png")

# icon background colour = logo-র কেন্দ্রের রং
cx, cy = logo_c.size[0]//2, logo_c.size[1]//2
bg = logo_c.getpixel((cx, cy))
bg_hex = "#%02X%02X%02X" % (bg[0], bg[1], bg[2])
icbf = Path("android/app/src/main/res/values/colors.xml")
t = icbf.read_text(encoding="utf-8")
t = re.sub(r'(<color name="ic_launcher_background">)#[0-9A-Fa-f]{6}(</color>)',
           rf'\g<1>{bg_hex}\g<2>', t)
icbf.write_text(t, encoding="utf-8")

# legacy launcher + splash drawables (rounded, logo filled)
def rounded(size, fill):
    img = Image.new("RGBA", (size,size), fill)
    mask = Image.new("L", (size,size), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0,0,size-1,size-1], radius=int(size*0.22), fill=255)
    img.putalpha(mask); return img

for dpi, sz in {"mdpi":48,"hdpi":72,"xhdpi":96,"xxhdpi":144,"xxxhdpi":192}.items():
    img = rounded(sz, bg)
    k = int(sz*0.72); lg = logo_c.resize((k,k), Image.LANCZOS)
    img.paste(lg, ((sz-k)//2,(sz-k)//2), lg)
    img.save(f"android/app/src/main/res/mipmap-{dpi}/ic_launcher.png")
    img.save(f"android/app/src/main/res/mipmap-{dpi}/launcher_icon.png")

# splash আইকন: লোগোকে বৃত্তে মাস্ক করে মাঝখানে ছোট করে বসাই (সাদা বর্গ-কোণা থাকে না)
def circle_icon(canvas, logo_frac):
    c = Image.new("RGBA", (canvas, canvas), (0,0,0,0))
    k = int(canvas * logo_frac)
    lg = logo_c.resize((k, k), Image.LANCZOS)
    # বৃত্তাকার মাস্ক লোগোতে
    m = Image.new("L", (k, k), 0)
    ImageDraw.Draw(m).ellipse([0, 0, k-1, k-1], fill=255)
    la = lg.split()[3]
    m = Image.composite(la, Image.new("L", (k, k), 0), m)
    lg.putalpha(m)
    c.paste(lg, ((canvas-k)//2, (canvas-k)//2), lg)
    return c

# pre-12 native splash (drawable/splash) — ছোট, কেন্দ্রে, বৃত্তাকার
for dpi, sz in {"mdpi":366,"hdpi":549,"xhdpi":732,"xxhdpi":1098,"xxxhdpi":1464}.items():
    circle_icon(sz, 0.34).save(f"android/app/src/main/res/drawable-{dpi}/splash.png")
# android 12 splash icon — ছোট, বৃত্তাকার
for dpi, sz in {"mdpi":256,"hdpi":384,"xhdpi":512,"xxhdpi":768,"xxxhdpi":1024}.items():
    c = circle_icon(sz, 0.60)
    for base in [f"android/app/src/main/res/drawable-{dpi}/android12splash.png",
                 f"android/app/src/main/res/drawable-night-{dpi}/android12splash.png"]:
        if Path(base).parent.exists(): c.save(base)
log("launcher icons + native splash")

print(f"✓ Done. এখন কমিট+পুশ করলে '{name}' branded APK তৈরি হবে।")
