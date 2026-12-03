#!/usr/bin/env python3
"""Verify NotificationPlatterGlass package metadata, paths, resources and Mach-O slices."""
import plistlib
import subprocess
import sys
import tempfile
from pathlib import Path

package = Path(sys.argv[1]).resolve()
arch = sys.argv[2]
version = sys.argv[3]
assert arch in ("arm64", "arm64e")
expected_control_arch = f"iphoneos-{arch}"
root_prefix = Path("var/jb") if arch == "arm64" else Path()


def run(*args):
    return subprocess.check_output(args, text=True).strip()

fields = run("dpkg-deb", "-f", str(package), "Package", "Version", "Architecture").splitlines()
fields = [line.split(": ", 1)[-1] for line in fields]
assert fields == ["com.ning.notificationplatterglass", version, expected_control_arch], fields
with tempfile.TemporaryDirectory(prefix="npg-deb-check-") as temp:
    root = Path(temp) / "root"
    subprocess.check_call(["dpkg-deb", "-x", str(package), str(root)])
    library = root / root_prefix / "Library"
    tweak = library / "MobileSubstrate/DynamicLibraries/NotificationPlatterGlass.dylib"
    filter_plist = tweak.with_suffix(".plist")
    prefs = library / "PreferenceBundles/NotificationPlatterGlassPrefs.bundle"
    executable = prefs / "NotificationPlatterGlassPrefs"
    info_path = prefs / "Info.plist"
    root_path = prefs / "Root.plist"
    entry_path = library / "PreferenceLoader/Preferences/NotificationPlatterGlass.plist"
    for path in (tweak, filter_plist, executable, info_path, root_path, entry_path):
        assert path.is_file(), f"missing package payload: {path.relative_to(root)}"

    info = plistlib.loads(info_path.read_bytes())
    assert info["CFBundleExecutable"] == executable.name
    assert info["CFBundleShortVersionString"] == info["CFBundleVersion"] == version
    plistlib.loads(root_path.read_bytes())
    entry = plistlib.loads(entry_path.read_bytes())["entry"]
    assert entry["bundle"] == prefs.name.removesuffix(".bundle")
    assert entry["detail"] == "NPGRootListController" and entry["isController"] is True
    assert plistlib.loads(filter_plist.read_bytes())["Filter"]["Bundles"] == ["com.apple.springboard"]

    for binary in (tweak, executable):
        subprocess.check_call(["lipo", "-verify_arch", arch, str(binary)])
    undefined = run("nm", "-u", str(executable))
    forbidden = "_OBJC_IVAR_$_PSListController._specifiers"
    assert forbidden not in undefined, f"prefs binary directly links private ivar: {forbidden}"

print(f"PACKAGE VERIFIED: {package.name}")
print(f"Version {version}; Debian architecture {expected_control_arch}; Mach-O slice {arch}")
print("Preference bundle resources, entry, filter and private-ivar linkage verified")
