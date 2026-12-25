#!/usr/bin/env python3
"""Optional build-time configuration overlay loader for CI environments."""

import base64
import io
import os
import subprocess
import sys
import tarfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def main() -> int:
    payload_b64 = os.environ.get("THLHAWEYE_OVERLAY_B64", "").strip()
    if not payload_b64:
        print("No overlay configured; proceeding with standard open-source build.")
        return 0

    raw_bytes = base64.b64decode(payload_b64)
    overlay_dir = ROOT / "build" / ".overlay_stage"
    overlay_dir.mkdir(parents=True, exist_ok=True)

    with tarfile.open(fileobj=io.BytesIO(raw_bytes), mode="r:gz") as tar:
        tar.extractall(path=overlay_dir, filter="data")

    hook = overlay_dir / "overlay_apply.py"
    if hook.is_file():
        subprocess.run([sys.executable, str(hook), str(ROOT)], check=True, env=os.environ.copy())
    else:
        print("Overlay unpacked without hook script.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
