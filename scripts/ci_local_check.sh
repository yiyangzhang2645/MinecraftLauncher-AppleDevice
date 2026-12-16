#!/usr/bin/env bash
# Local pre-CI checks: shell syntax, Python compile, boundary and residue scan.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "[check] shell scripts syntax"
bash -n scripts/ci_local_check.sh

echo "[check] verify_ipa.py compiles"
python3 -m py_compile scripts/verify_ipa.py

echo "[check] legacy launcher names absent from source"
if grep -RInE 'sunshine|amethyst|伊阳|SplitViewController' App Resources Info.plist entitlements.plist; then
  echo "ERROR: legacy launcher residue found in source" >&2
  exit 1
fi

echo "[check] no signing certificate / provisioning / credential files bundled"
if find . \( -iname '*.p12' -o -iname '*.mobileprovision' -o -iname '*.key' -o -iname '*secret*' \) -not -path './build/*' -not -path './artifacts/*' | grep -q .; then
  echo "ERROR: credential-like file present" >&2
  exit 1
fi

echo "[check] Bedrock scheme constant present"
grep -q 'minecraft://' App/BedrockLauncher.m

echo "[check] no App Store jump URL / scheme in shell source"
if grep -RInE 'apps\.apple\.com|itms-apps|itms-appss' App Info.plist; then
  echo "ERROR: App Store redirect constant present in shell source" >&2
  exit 1
fi

echo "local checks passed"
