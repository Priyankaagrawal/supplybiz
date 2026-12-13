"""Inspect actual APK ZIP payloads without extra dependencies or build changes."""

import argparse
import hashlib
import json
from collections import defaultdict
from pathlib import Path
from zipfile import ZipFile


def inspect(apk: Path) -> dict:
    groups = defaultdict(lambda: {"uncompressedBytes": 0, "packedBytes": 0})
    with ZipFile(apk) as archive:
        bad = archive.testzip()
        if bad:
            raise ValueError(f"Corrupt APK entry: {bad}")
        entries = []
        for entry in archive.infolist():
            name = entry.filename
            if name.startswith("lib/"):
                group = "/".join(name.split("/")[:2])
            elif name.endswith(".dex"):
                group = "DEX"
            elif name.startswith("assets/flutter_assets/packages/"):
                group = "Flutter package assets/fonts"
            elif name.startswith("assets/flutter_assets/"):
                group = "Flutter runtime, Dart and assets"
            else:
                group = "Android resources/metadata"
            groups[group]["uncompressedBytes"] += entry.file_size
            groups[group]["packedBytes"] += entry.compress_size
            entries.append({"name": name, "bytes": entry.file_size,
                            "packedBytes": entry.compress_size,
                            "compression": entry.compress_type})
        abis = sorted({name.split("/")[1] for name in archive.namelist()
                       if name.startswith("lib/") and name.endswith(".so")})
    with apk.open("rb") as stream:
        digest = hashlib.file_digest(stream, "sha256").hexdigest()
    packed = sum(group["packedBytes"] for group in groups.values())
    return {"apk": str(apk.resolve()), "bytes": apk.stat().st_size,
            "sha256": digest, "packedPayloadBytes": packed,
            "archiveOverheadBytes": apk.stat().st_size - packed,
            "abis": abis, "groups": dict(groups),
            "largestEntries": sorted(entries, key=lambda x: x["packedBytes"],
                                     reverse=True)[:25]}


def compare_payloads(before: Path, after: Path) -> dict:
    with ZipFile(before) as left, ZipFile(after) as right:
        old, new = set(left.namelist()), set(right.namelist())
        changed = [name for name in sorted(old & new)
                   if left.getinfo(name).CRC != right.getinfo(name).CRC
                   or left.read(name) != right.read(name)]
        return {"added": sorted(new - old), "removed": sorted(old - new),
                "changed": changed}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("apk", type=Path)
    parser.add_argument("--compare", type=Path,
                        help="Compare uncompressed entry payloads with an earlier APK")
    parser.add_argument("--expect-arm64-debug", action="store_true")
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    report = inspect(args.apk)
    if args.expect_arm64_debug:
        if report["abis"] != ["arm64-v8a"]:
            raise ValueError(f"Expected ARM64 only, found {report['abis']}")
        with ZipFile(args.apk) as archive:
            for name in ["lib/arm64-v8a/libflutter.so",
                         "lib/arm64-v8a/libsqlcipher.so",
                         "lib/arm64-v8a/libVkLayer_khronos_validation.so",
                         "assets/flutter_assets/kernel_blob.bin"]:
                if name not in archive.namelist():
                    raise ValueError(f"Required debug/runtime payload missing: {name}")
    if args.compare:
        report["payloadComparison"] = compare_payloads(args.compare, args.apk)
    result = json.dumps(report, indent=2)
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(result + "\n", encoding="utf-8")
    print(result)


if __name__ == "__main__":
    main()
