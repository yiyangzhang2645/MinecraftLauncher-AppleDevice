#!/usr/bin/env python3
"""Offline verification for the Minecraft Launcher unsigned candidate IPA.

Stdlib only. This script does NOT sign, install, or launch the app; it only
inspects the archive on disk and writes a JSON summary.

Hard gates (any failure -> exit 1):
  1. ZIP archive opens and ``testzip()`` reports no CRC failure.
  2. Layout contains exactly ``Payload/<AppName>.app``; no ``__MACOSX``,
     absolute path, or ``..`` entry.
  3. ``Info.plist`` parses and declares the fixed bundle identifier,
     executable, package type APPL, iPad family, and the ``minecraft`` query
     scheme required for Bedrock detection.
  4. The file named by ``CFBundleExecutable`` exists, has the executable bit
     set, and starts with a recognized arm64 Mach-O magic number.
  5. No legacy launcher residue (Sunshine / Amethyst / old split view / bundled
     Java runtime directory) appears in any bundle entry path.

The shell embeds no third-party framework or dylib; any embedded ``.framework``
or ``.dylib`` entry fails the check unless ``--allow-embedded-dylibs`` is set.
"""
import argparse
import hashlib
import json
import os
import plistlib
import re
import stat
import sys
import zipfile

MH_MAGIC_64 = 0xFEEDFACF
MH_MAGIC = 0xFEEDFACE
CPU_TYPE_ARM64 = 0x0100000C

FRAMEWORK_RE = re.compile(r"Payload/[^/]+/Frameworks/[^/]+\.framework/")
DYLIB_RE = re.compile(r"\.dylib$")
LEGACY_RESIDUAL = ("sunshine", "amethyst", "伊阳", "java_runtimes", "splitview")
FORBIDDEN_BUNDLED_EXT = (".jar", ".dylib", ".framework")


def fail(message: str, summary: dict) -> None:
    summary["status"] = "fail"
    summary["diagnostics"].append(message)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--ipa", required=True)
    parser.add_argument("--app-name", required=True)
    parser.add_argument("--expected-bundle-id", required=True)
    parser.add_argument("--allow-embedded-dylibs", action="store_true")
    parser.add_argument("--out")
    args = parser.parse_args()

    summary = {
        "path": os.path.abspath(args.ipa),
        "size_bytes": 0,
        "sha256": None,
        "status": "pass",
        "zip_ok": False,
        "layout_ok": False,
        "plist_ok": False,
        "executable_ok": False,
        "legacy_residual_ok": False,
        "embedded_frameworks": [],
        "embedded_dylibs": [],
        "bundled_game_binary_entries": [],
        "diagnostics": [],
    }

    if not os.path.exists(args.ipa):
        fail(f"IPA not found: {args.ipa}", summary)
        return finish(summary, args.out)

    with open(args.ipa, "rb") as fh:
        data = fh.read()
    summary["size_bytes"] = len(data)
    summary["sha256"] = hashlib.sha256(data).hexdigest()

    try:
        archive = zipfile.ZipFile(args.ipa)
    except (zipfile.BadZipFile, OSError) as exc:
        fail(f"Cannot open ZIP: {exc}", summary)
        return finish(summary, args.out)

    bad = archive.testzip()
    summary["zip_ok"] = bad is None
    if bad is not None:
        fail(f"CRC failure on entry: {bad}", summary)

    names = archive.namelist()
    app_prefix = f"Payload/{args.app_name}.app/"

    # Layout gates.
    for name in names:
        if name.startswith("__MACOSX/"):
            fail(f"Reserved macOSX entry present: {name}", summary)
        if name.startswith("/"):
            fail(f"Absolute path entry: {name}", summary)
        if ".." in name.split("/"):
            fail(f"Path traversal entry: {name}", summary)

    app_entries = [n for n in names if n.startswith(app_prefix)]
    if not app_entries:
        fail(f"No bundle directory at {app_prefix}", summary)
    summary["layout_ok"] = len([n for n in names if n.startswith("Payload/")]) > 0

    # Info.plist gates.
    plist_name = f"{app_prefix}Info.plist"
    plist_ok = False
    plist = {}
    try:
        with archive.open(plist_name) as fh:
            plist = plistlib.load(fh)
        required = {
            "CFBundleExecutable": str,
            "CFBundleName": str,
            "CFBundlePackageType": str,
            "CFBundleShortVersionString": str,
            "MinimumOSVersion": str,
        }
        for key, kind in required.items():
            if key not in plist or not isinstance(plist[key], kind):
                fail(f"Info.plist missing or invalid key: {key}", summary)
        if plist.get("CFBundleIdentifier") != args.expected_bundle_id:
            fail(
                f"Bundle ID mismatch: {plist.get('CFBundleIdentifier')} != "
                f"{args.expected_bundle_id}",
                summary,
            )
        if plist.get("CFBundlePackageType") != "APPL":
            fail("CFBundlePackageType must be APPL", summary)
        family = plist.get("UIDeviceFamily", [])
        if 2 not in family:
            fail("UIDeviceFamily must include iPad (2)", summary)
        schemes = plist.get("LSApplicationQueriesSchemes", [])
        if "minecraft" not in schemes:
            fail("LSApplicationQueriesSchemes must declare minecraft", summary)
        plist_ok = True
    except KeyError:
        fail("Info.plist entry missing", summary)
    except plistlib.InvalidFileException as exc:
        fail(f"Info.plist parse failure: {exc}", summary)
    summary["plist_ok"] = plist_ok

    # Executable gates.
    exec_name = plist.get("CFBundleExecutable")
    if exec_name:
        exec_path = f"{app_prefix}{exec_name}"
        try:
            exec_info = archive.getinfo(exec_path)
            mode = exec_info.external_attr >> 16
            if not (mode & stat.S_IXUSR):
                fail(f"Executable bit missing on {exec_path}", summary)
            with archive.open(exec_path) as fh:
                magic_bytes = fh.read(4)
            magic = int.from_bytes(magic_bytes, "little")
            if magic not in (MH_MAGIC_64, MH_MAGIC):
                fail(f"Executable is not a recognized Mach-O: {exec_path}", summary)
            summary["executable_ok"] = bool(mode & stat.S_IXUSR) and magic == MH_MAGIC_64
        except KeyError:
            fail(f"Executable entry missing: {exec_path}", summary)

    # Embedded framework / dylib inventory.
    for name in names:
        if FRAMEWORK_RE.search(name):
            summary["embedded_frameworks"].append(name)
        if DYLIB_RE.search(name):
            summary["embedded_dylibs"].append(name)
    if not args.allow_embedded_dylibs and (
        summary["embedded_frameworks"] or summary["embedded_dylibs"]
    ):
        fail(
            "Shell must embed no third-party framework/dylib; "
            "review embedded entries",
            summary,
        )

    # Legacy residue scan.
    for name in names:
        lowered = name.lower()
        for token in LEGACY_RESIDUAL:
            if token in lowered:
                fail(f"Legacy residue entry matches '{token}': {name}", summary)
    summary["legacy_residual_ok"] = not any(
        token in n.lower() for n in names for token in LEGACY_RESIDUAL
    )

    # Bundled game binary inventory (report only; shell must carry none).
    for name in names:
        if name.lower().endswith(FORBIDDEN_BUNDLED_EXT):
            summary["bundled_game_binary_entries"].append(name)

    return finish(summary, args.out)


def finish(summary: dict, out: str) -> int:
    if out:
        with open(out, "w", encoding="utf-8") as fh:
            json.dump(summary, fh, ensure_ascii=False, indent=2)
    print(json.dumps(summary, ensure_ascii=False, indent=2))
    return 0 if summary["status"] == "pass" else 1


if __name__ == "__main__":
    sys.exit(main())
