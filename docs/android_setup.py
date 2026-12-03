#!/usr/bin/env python3
"""Apply the Android settings for the Quran app after `flutter create`."""

import base64
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ANDROID = os.path.join(ROOT, "android")

BUILD_GRADLE = os.path.join(ANDROID, "app", "build.gradle.kts")
MANIFEST = os.path.join(ANDROID, "app", "src", "main", "AndroidManifest.xml")
MAIN_ACTIVITY = os.path.join(
    ANDROID, "app", "src", "main", "kotlin", "com", "egyptstudio", "quran_app", "MainActivity.kt"
)
NEW_ACTIVITY_DIR = os.path.join(
    ANDROID, "app", "src", "main", "kotlin", "com", "egyptstudio", "quran"
)

ICON_TAR = os.path.join(ROOT, "docs", "icons.tar.b64")
ICON_SIZES = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}


def patch_gradle() -> None:
    with open(BUILD_GRADLE, encoding="utf-8") as f:
        text = f.read()

    text = text.replace('namespace = "com.egyptstudio.quran_app"', 'namespace = "com.egyptstudio.quran"')
    text = text.replace('applicationId = "com.egyptstudio.quran_app"', 'applicationId = "com.egyptstudio.quran"')
    text = text.replace("minSdk = flutter.minSdkVersion", "minSdk = 24")

    if "keystoreProperties" not in text:
        text = text.replace(
            "plugins {",
            "import java.io.FileInputStream\nimport java.util.Properties\n\nplugins {",
            1,
        )
        text = text.replace(
            "android {",
            "val keystoreProperties = Properties()\n"
            "val keystorePropertiesFile = rootProject.file(\"key.properties\")\n"
            "if (keystorePropertiesFile.exists()) {\n"
            "    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }\n"
            "}\n\n"
            "android {",
            1,
        )
        text = re.sub(
            r"    buildTypes \{\n        release \{.*?\n        \}\n    \}",
            "    signingConfigs {\n"
            "        create(\"release\") {\n"
            "            if (keystorePropertiesFile.exists()) {\n"
            "                storeFile = file(keystoreProperties.getProperty(\"storeFile\"))\n"
            "                storePassword = keystoreProperties.getProperty(\"storePassword\")\n"
            "                keyAlias = keystoreProperties.getProperty(\"keyAlias\")\n"
            "                keyPassword = keystoreProperties.getProperty(\"keyPassword\")\n"
            "            }\n"
            "        }\n"
            "    }\n\n"
            "    buildTypes {\n"
            "        getByName(\"release\") {\n"
            "            signingConfig = if (keystorePropertiesFile.exists()) {\n"
            "                signingConfigs.getByName(\"release\")\n"
            "            } else {\n"
            "                signingConfigs.getByName(\"debug\")\n"
            "            }\n"
            "        }\n"
            "    }",
            text,
            flags=re.S,
        )

    with open(BUILD_GRADLE, "w", encoding="utf-8") as f:
        f.write(text)


def patch_manifest() -> None:
    with open(MANIFEST, encoding="utf-8") as f:
        text = f.read()

    if "android.permission.INTERNET" not in text:
        text = text.replace(
            '<manifest xmlns:android="http://schemas.android.com/apk/res/android">',
            '<manifest xmlns:android="http://schemas.android.com/apk/res/android">\n'
            '    <uses-permission android:name="android.permission.INTERNET" />',
            1,
        )

    text = text.replace('android:label="quran_app"', 'android:label="القرآن الكريم"')

    with open(MANIFEST, "w", encoding="utf-8") as f:
        f.write(text)


def move_main_activity() -> None:
    if not os.path.exists(MAIN_ACTIVITY):
        return
    os.makedirs(NEW_ACTIVITY_DIR, exist_ok=True)
    with open(MAIN_ACTIVITY, encoding="utf-8") as f:
        text = f.read()
    text = text.replace("package com.egyptstudio.quran_app", "package com.egyptstudio.quran")
    with open(os.path.join(NEW_ACTIVITY_DIR, "MainActivity.kt"), "w", encoding="utf-8") as f:
        f.write(text)
    os.remove(MAIN_ACTIVITY)


def write_icons() -> None:
    if not os.path.exists(ICON_TAR):
        return
    try:
        from PIL import Image
    except ImportError:
        return
    import io
    import tarfile

    with open(ICON_TAR, encoding="utf-8") as f:
        raw = base64.b64decode(f.read())

    icon = None
    with tarfile.open(fileobj=io.BytesIO(raw)) as tar:
        for member in tar.getmembers():
            if member.name.endswith("Icon-512.png"):
                icon = Image.open(io.BytesIO(tar.extractfile(member).read())).convert("RGBA")
                break
    if icon is None:
        return

    for density, size in ICON_SIZES.items():
        path = os.path.join(ANDROID, "app", "src", "main", "res", "mipmap-" + density, "ic_launcher.png")
        os.makedirs(os.path.dirname(path), exist_ok=True)
        icon.resize((size, size), Image.LANCZOS).save(path)


if __name__ == "__main__":
    patch_gradle()
    patch_manifest()
    move_main_activity()
    write_icons()
    print("Android settings applied")
