#!/usr/bin/env python3
"""Put the built APK in the Telegram group, with the words the owner asked for.

Her order is exact: the description carries the app name, the version and the
signature of whoever sent it, and the old copy is deleted so only one remains.
The send itself is .github/scripts/send_to_telegram.py, which already deletes
earlier messages for the same app: it keys on the second word of the caption
("movingday") and on a " v" version in the text, so the caption below keeps that
shape. Changing the caption's first line breaks the cleanup, and the cleanup is
the part that keeps the group readable.

Usage: python .github/scripts/announce.py [apk_path]
Env: VERSION (v1.0.0+1), SENDER, PROOF (1 for a proof build), APK_GLOB
"""

import glob
import os
import subprocess
import sys

APP_TOKEN = "movingday"
NAME_EN = "Moving Day: Checklist & Boxes"
NAME_AR = "يوم النقل: قائمة وصناديق"
SENDER = os.environ.get("SENDER", "RoidNet build agent (Instinct, movingday task)")


def find_apk() -> str:
    if len(sys.argv) > 1:
        return sys.argv[1]
    pattern = os.environ.get("APK_GLOB", "apk/*.apk")
    found = sorted(glob.glob(pattern), key=os.path.getsize, reverse=True)
    if not found:
        found = sorted(
            glob.glob("build/app/outputs/flutter-apk/*.apk"),
            key=os.path.getsize,
            reverse=True,
        )
    if not found:
        sys.exit("no APK found to send")
    return found[0]


def main() -> int:
    version = os.environ.get("VERSION", "").strip()
    if not version:
        sys.exit("VERSION is empty; a caption without a version cannot be cleaned up later")
    if not version.startswith("v"):
        version = "v" + version
    apk = find_apk()
    size_mb = os.path.getsize(apk) / (1024 * 1024)
    lines = [
        # The first line is the cleanup key: app token, then the version.
        f"🚀 {APP_TOKEN} {version}",
        f"{NAME_EN} — {NAME_AR}",
    ]
    if os.environ.get("PROOF") == "1":
        lines.append("proof build for testing: Google's test ad units, no store build")
    lines.append(f"الحجم / size: {size_mb:.1f} MB")
    lines.append(f"أرسله: {SENDER}")
    caption = "\n".join(lines)
    print("caption:\n" + caption)
    script = os.path.join(os.path.dirname(os.path.abspath(__file__)), "send_to_telegram.py")
    return subprocess.call([sys.executable, script, apk, caption])


if __name__ == "__main__":
    sys.exit(main())
