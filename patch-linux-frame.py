#!/usr/bin/env python3
"""Enable frameless + Window Controls Overlay on Linux for OpenCode Desktop.

Patches two `process.platform === "win32"` guards in the main-process bundle
inside app.asar to "linux" (same length). See README for details.

Usage: quit OpenCode Desktop first, then:  sudo /usr/bin/python3 patch-linux-frame.py
"""
import os
import shutil
import sys
import time

ASAR = "/opt/OpenCode/resources/app.asar"

PATCHES = [
    (
        b"process.platform===`win32`&&(n.frame=!1,n.titleBarStyle=`hidden`,n.titleBarOverlay=Gt(e,t))",
        b"process.platform===`linux`&&(n.frame=!1,n.titleBarStyle=`hidden`,n.titleBarOverlay=Gt(e,t))",
    ),
    (
        b"process.platform===`win32`&&e.setTitleBarOverlay(Rm(vm.get(e),e.webContents.getZoomFactor()))",
        b"process.platform===`linux`&&e.setTitleBarOverlay(Rm(vm.get(e),e.webContents.getZoomFactor()))",
    ),
]


def main() -> int:
    if os.geteuid() != 0:
        print("Run with sudo: quit OpenCode first, then sudo python3 patch-linux-frame.py", file=sys.stderr)
        return 1

    with open(ASAR, "rb") as f:
        data = f.read()

    for old, _new in PATCHES:
        count = data.count(old)
        print(f"needle count={count} for {old[:60]}...")
        if count != 1:
            print("ABORT: needle not unique/absent — bundle shape changed, do not patch blindly.", file=sys.stderr)
            return 1
        if len(old) != len(_new):
            print("ABORT: length mismatch (not a same-length patch).", file=sys.stderr)
            return 1

    backup = f"{ASAR}.bak-{time.strftime('%Y%m%d-%H%M%S')}"
    shutil.copy2(ASAR, backup)
    print(f"backup: {backup}")

    with open(ASAR, "r+b") as f:
        for old, new in PATCHES:
            off = data.find(old)
            f.seek(off)
            f.write(new)
            f.flush()
            os.fsync(f.fileno())
            print(f"patched at offset {off}")
        f.seek(0)
        check = f.read()

    for old, new in PATCHES:
        if check.count(new) != 1 or check.count(old) != 0:
            print("VERIFY FAILED", file=sys.stderr)
            return 1
    print("verified: both patches applied, old bytes gone.")
    print("Now relaunch OpenCode Desktop.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
