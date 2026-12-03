#!/usr/bin/env python3
"""Verify NotificationPlatterGlass package metadata, paths, resources and Mach-O slices."""
import plistlib
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

SUBTYPES = {"arm64": 0, "arm64e": 0x80000002}
PRIVATE_IVAR = b"_OBJC_IVAR_$_PSListController._specifiers\x00"


def verify_macho(binary, arch):
    data = binary.read_bytes()
    assert len(data) >= 32, f"truncated Mach-O: {binary}"
    magic, cpu, subtype, filetype, count, size, _, _ = struct.unpack_from("<8I", data)
    assert (magic, cpu, subtype, filetype) == (0xFEEDFACF, 0x0100000C, SUBTYPES[arch], 6), (
        f"expected thin {arch} dylib in {binary}, got CPU {cpu:#x} subtype {subtype:#x}"
    )
    pos, end, signatures = 32, 32 + size, 0
    assert end <= len(data), f"truncated load commands: {binary}"
    for _ in range(count):
        assert pos + 8 <= end, f"truncated load command: {binary}"
        cmd, length = struct.unpack_from("<II", data, pos)
        assert 8 <= length <= end - pos, f"invalid load command size: {binary}"
        if cmd == 0x1D:  # LC_CODE_SIGNATURE
            assert length >= 16, f"invalid signature command: {binary}"
            off, length_sig = struct.unpack_from("<II", data, pos + 8)
            assert off >= end and length_sig >= 12 and off + length_sig <= len(data), (
                f"invalid signature bounds: {binary}"
            )
            assert data[off:off + 4] == b"\xfa\xde\x0c\xc0", f"missing signature SuperBlob: {binary}"
            signatures += 1
        pos += length
    assert pos == end and signatures == 1, f"invalid load command table or signature: {binary}"
    return data


def verify_payload(root, arch, version):
    root_prefix = Path("var/jb") if arch == "arm64" else Path()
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
    assert entry["detail"] == info["NSPrincipalClass"] == "NPGRootListController"
    assert entry["isController"] is True
    assert plistlib.loads(filter_plist.read_bytes())["Filter"]["Bundles"] == ["com.apple.springboard"]

    verify_macho(tweak, arch)
    assert PRIVATE_IVAR not in verify_macho(executable, arch), "prefs binary directly links private ivar"


def verify_package(package, arch, version):
    assert arch in SUBTYPES
    expected_control_arch = f"iphoneos-{arch}"
    fields = subprocess.check_output(
        ["dpkg-deb", "-f", str(package), "Package", "Version", "Architecture"], text=True
    ).splitlines()
    fields = [line.split(": ", 1)[-1] for line in fields]
    assert fields == ["com.ning.notificationplatterglass", version, expected_control_arch], fields
    with tempfile.TemporaryDirectory(prefix="npg-deb-check-") as temp:
        root = Path(temp) / "root"
        subprocess.check_call(["dpkg-deb", "-x", str(package), str(root)])
        verify_payload(root, arch, version)
    print(f"PACKAGE VERIFIED: {package.name}")
    print(f"Version {version}; Debian architecture {expected_control_arch}; signed Mach-O slice {arch}")
    print("Preference bundle resources, entry, filter and private-ivar linkage verified")


if __name__ == "__main__":
    verify_package(Path(sys.argv[1]).resolve(), sys.argv[2], sys.argv[3])
