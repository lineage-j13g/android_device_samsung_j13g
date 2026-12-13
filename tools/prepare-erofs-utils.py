#!/usr/bin/env python3

import re
import sys
from pathlib import Path


# Blueprint modules close at the left margin. Match each module independently
# so a checkout that already dropped one of them can still be prepared.
ANDROID_12_MODULES = re.compile(
    r"^(?:(?://[^\n]*\n)+(?=license[ \t]*\{))?"
    r"(?:package|license|sh_binary_host)[ \t]*\{[^\n]*\n.*?^\}[ \t]*(?:\n(?:[ \t]*\n)?|$)",
    re.MULTILINE | re.DOTALL,
)
EROFS_MODULE_NAMES = re.compile(r'"(?:external_erofs-utils_license|mkerofsimage\.sh)"')


def remove_module(match):
    module = match.group()
    return "" if EROFS_MODULE_NAMES.search(module) else module


blueprint = Path(sys.argv[1])
if not blueprint.is_file():
    sys.exit(f"Missing {blueprint}. Sync the lineage-17.1-erofs manifest first.")

source = blueprint.read_text(encoding="utf-8")
if not re.search(r'^cc_binary_host\s*\{\s*name\s*:\s*"mkfs\.erofs"', source, re.MULTILINE):
    sys.exit(f"No mkfs.erofs host module in {blueprint}. Sync the lineage-17.1-erofs manifest first.")

updated = ANDROID_12_MODULES.sub(remove_module, source)
if updated != source:
    blueprint.write_text(updated.rstrip() + "\n", encoding="utf-8")

print("==> external/erofs-utils: mkfs.erofs configured for Android 10")
