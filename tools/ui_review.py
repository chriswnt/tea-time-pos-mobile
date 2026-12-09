import os
import re
import subprocess
import sys
import time
import xml.etree.ElementTree as ET
from pathlib import Path

sys.stdout.reconfigure(encoding="utf-8")

SERIAL = os.environ.get("ADB_SERIAL", "emulator-5580")
PACKAGE = "com.example.teatime_apk_ui"


def adb(*args):
    return subprocess.check_output(["adb", "-s", SERIAL, *args])


def nodes():
    adb("shell", "uiautomator", "dump", "/data/local/tmp/tea.xml")
    xml = adb("shell", "cat", "/data/local/tmp/tea.xml")
    return list(ET.fromstring(xml).iter("node"))


for arg in sys.argv[1:]:
    if arg.startswith("cap="):
        target = Path("docs/ui-review") / (arg[4:] + ".png")
        target.parent.mkdir(parents=True, exist_ok=True)
        time.sleep(0.6)
        target.write_bytes(adb("exec-out", "screencap", "-p"))
    elif arg == "back":
        adb("shell", "input", "keyevent", "4")
        time.sleep(0.5)
    elif arg == "list":
        print(
            [
                (n.get("content-desc") or n.get("text"))[:90]
                for n in nodes()
                if n.get("package") == PACKAGE
                and (n.get("content-desc") or n.get("text"))
            ]
        )
    elif arg == "down":
        adb("shell", "input", "swipe", "375", "1320", "375", "520", "450")
        time.sleep(0.5)
    elif arg.startswith("type="):
        adb("shell", "input", "text", arg[5:])
        time.sleep(0.5)
    elif arg.startswith("tap="):
        label = arg[4:]
        matches = [
            n
            for n in nodes()
            if n.get("package") == PACKAGE
            and any(
                v == label or v.startswith(label + "\n")
                for v in (n.get("content-desc", ""), n.get("text", ""))
            )
        ]
        if not matches:
            raise RuntimeError(label)
        x, y, r, b = map(int, re.findall(r"\d+", matches[-1].get("bounds")))
        adb("shell", "input", "tap", str((x + r) // 2), str((y + b) // 2))
        time.sleep(0.5)
