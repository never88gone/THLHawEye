#!/usr/bin/env python3
"""tvOS build & archive script for THLHawEye."""

import argparse
import os
import shutil
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
WORKSPACE = ROOT / "THLHawEye.xcworkspace"
SCHEME = "THLHawEye"


def run(cmd, env=None):
    print("+", " ".join(str(c) for c in cmd))
    subprocess.run(cmd, cwd=ROOT, check=True, env=env)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--package", action="store_true", help="Export IPA from xcarchive")
    parser.add_argument("--export-options", type=Path, default=None)
    parser.add_argument("--derived-data", type=Path, default=ROOT / "build/ci-derived")
    parser.add_argument("--archive-path", type=Path, default=ROOT / "build/THLHawEye.xcarchive")
    parser.add_argument("--export-path", type=Path, default=ROOT / "build/export")
    args = parser.parse_args()

    build_number = os.environ.get("BUILD_NUMBER") or os.environ.get("GITHUB_RUN_NUMBER")
    extra = [f"CURRENT_PROJECT_VERSION={build_number}"] if build_number else []

    if args.package:
        if args.archive_path.exists():
            shutil.rmtree(args.archive_path)
        archive_cmd = [
            "xcodebuild",
            "archive",
            "-workspace", str(WORKSPACE),
            "-scheme", SCHEME,
            "-configuration", "Release",
            "-destination", "generic/platform=tvOS",
            "-derivedDataPath", str(args.derived_data),
            "-archivePath", str(args.archive_path),
            "ENABLE_BITCODE=NO",
            *extra,
        ]
        if args.export_options is None:
            archive_cmd.extend([
                "CODE_SIGNING_ALLOWED=NO",
                "CODE_SIGNING_REQUIRED=NO",
                "CODE_SIGN_IDENTITY=",
            ])
        run(archive_cmd)

        if args.export_options and args.export_options.is_file():
            if args.export_path.exists():
                shutil.rmtree(args.export_path)
            run([
                "xcodebuild",
                "-exportArchive",
                "-archivePath", str(args.archive_path),
                "-exportPath", str(args.export_path),
                "-exportOptionsPlist", str(args.export_options),
            ])
    else:
        run([
            "xcodebuild",
            "build",
            "-workspace", str(WORKSPACE),
            "-scheme", SCHEME,
            "-configuration", "Release",
            "-destination", "generic/platform=tvOS Simulator",
            "-derivedDataPath", str(args.derived_data),
            "CODE_SIGN_IDENTITY=-",
            "PROVISIONING_PROFILE_SPECIFIER=",
            *extra,
        ])
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
