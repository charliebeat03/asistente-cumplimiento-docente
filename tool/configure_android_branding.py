#!/usr/bin/env python3
"""Apply DocenTrack native Android identity after flutter create."""
from pathlib import Path
import re

root = Path("android/app/src/main")
res = root / "res"
for folder in ("mipmap-anydpi", "mipmap-anydpi-v26", "drawable", "drawable-v21"):
    (res / folder).mkdir(parents=True, exist_ok=True)

vector = """<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp" android:height="108dp"
    android:viewportWidth="100" android:viewportHeight="100">
    <path android:fillColor="#071A3E" android:pathData="M27,2h46c13.8,0 25,11.2 25,25v46c0,13.8 -11.2,25 -25,25h-46C13.2,98 2,86.8 2,73v-46C2,13.2 13.2,2 27,2z"/>
    <path android:fillColor="#20E3C2" android:pathData="M18,27 C29,8 62,4 82,21" android:strokeColor="#20E3C2" android:strokeWidth="4" android:strokeLineCap="round"/>
    <path android:fillColor="#F5FAFF" android:pathData="M17,39 C33,33 49,39 49,43 L49,79 C32,69 17,69 17,76 Z M51,43 C51,39 67,33 83,39 L83,76 C83,69 68,69 51,79 Z"/>
    <path android:fillColor="#00000000" android:strokeColor="#B7D6F5" android:strokeWidth="2" android:pathData="M50,44 L50,78"/>
    <path android:fillColor="#00000000" android:strokeColor="#00D9B1" android:strokeWidth="7" android:strokeLineCap="round" android:strokeLineJoin="round" android:pathData="M35,56 L45,65 L68,43"/>
</vector>
"""
(res / "drawable" / "ic_docentrack.xml").write_text(vector, encoding="utf-8")
(res / "mipmap-anydpi" / "ic_launcher.xml").write_text(vector, encoding="utf-8")
foreground = """<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp" android:height="108dp"
    android:viewportWidth="100" android:viewportHeight="100">
    <path android:fillColor="#00000000" android:strokeColor="#20E3C2" android:strokeWidth="4" android:strokeLineCap="round" android:pathData="M18,27 C29,8 62,4 82,21"/>
    <path android:fillColor="#F5FAFF" android:pathData="M17,39 C33,33 49,39 49,43 L49,79 C32,69 17,69 17,76 Z M51,43 C51,39 67,33 83,39 L83,76 C83,69 68,69 51,79 Z"/>
    <path android:fillColor="#00000000" android:strokeColor="#B7D6F5" android:strokeWidth="2" android:pathData="M50,44 L50,78"/>
    <path android:fillColor="#00000000" android:strokeColor="#00D9B1" android:strokeWidth="7" android:strokeLineCap="round" android:strokeLineJoin="round" android:pathData="M35,56 L45,65 L68,43"/>
</vector>
"""
(res / "drawable" / "ic_docentrack_foreground.xml").write_text(foreground, encoding="utf-8")
adaptive = """<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/docentrack_icon_background"/>
    <foreground android:drawable="@drawable/ic_docentrack_foreground"/>
</adaptive-icon>
"""
(res / "mipmap-anydpi-v26" / "ic_launcher.xml").write_text(adaptive, encoding="utf-8")
colors = res / "values" / "colors.xml"
colors.parent.mkdir(parents=True, exist_ok=True)
colors.write_text("""<resources><color name="docentrack_icon_background">#071A3E</color></resources>""", encoding="utf-8")
manifest = root / "AndroidManifest.xml"
text = manifest.read_text(encoding="utf-8")
text = re.sub(r'android:label="[^"]+"', 'android:label="DocenTrack"', text, count=1)
text = re.sub(r'android:icon="@mipmap/ic_launcher"', 'android:icon="@mipmap/ic_launcher"', text)
permission = '    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />\\n    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />\\n'
if "android.permission.ACCESS_FINE_LOCATION" not in text:
    text = text.replace("    <application", permission + "    <application", 1)
manifest.write_text(text, encoding="utf-8")

launch = """<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:drawable="@color/docentrack_icon_background"/>
    <item>
        <bitmap android:gravity="center" android:src="@drawable/ic_docentrack"/>
    </item>
</layer-list>
"""
(res / "drawable" / "launch_background.xml").write_text(launch, encoding="utf-8")
(res / "drawable-v21" / "launch_background.xml").write_text(launch, encoding="utf-8")
