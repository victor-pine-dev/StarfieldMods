"""Patch Starfield's Genesis terminal & kiosk SWFs to enable Scaleform HTML tags (<b>, <font color='#...'>).

Extracts interface/genesisterminalmenu.swf, interface/genesisterminalmenu_lrg.swf, and
interface/genesisterminalkiosk_assetlibrary.swf from Starfield - Interface.ba2, replaces the
single 5-byte `if (!abHTMLText) jump` check inside each SWF's GlobalFunc.SetText with 5 NOP
bytes (0x02), recompresses as valid CWS, and writes loose overrides into Data\\Interface\\.

No proprietary Bethesda binaries are stored in this repository. Re-run this script after
Starfield game updates if Bethesda updates Starfield - Interface.ba2.
"""
from pathlib import Path
import struct
import zlib

STARFIELD_DATA = Path(r"D:\SteamLibrary\steamapps\common\Starfield\Data")
BA2_PATH = STARFIELD_DATA / "Starfield - Interface.ba2"
OUT_DIR = STARFIELD_DATA / "Interface"

# Verified unique sequences inside each SWF's GlobalFunc.SetText:
#   getlocal_1; callproperty defaultTextFormat; coerce TextFormat; setlocal 11
#   d3 12 62 00 00   (if (!abHTMLText) jump +0x62)
#   enter HTML branch
BRANCH_BYTES = bytes.fromhex("d312620000")
NOP5 = b"\x02\x02\x02\x02\x02"

TARGETS = {
    "interface/genesisterminalmenu.swf": (
        bytes.fromhex("d146ec09008017630b"),
        bytes.fromhex("5d0b620b66e009"),
    ),
    "interface/genesisterminalmenu_lrg.swf": (
        bytes.fromhex("d146ec09008017630b"),
        bytes.fromhex("5d0b620b66e009"),
    ),
    "interface/genesisterminalkiosk_assetlibrary.swf": (
        bytes.fromhex("d6d146f108008011630b"),
        bytes.fromhex("5d05620b66e6084605"),
    ),
}


def patch_swf(name: str, raw: bytes) -> bytes:
    if raw[:3] == b"CWS":
        header = raw[:8]
        body = zlib.decompress(raw[8:])
    elif raw[:3] == b"FWS":
        header = b"CWS" + raw[3:8]
        body = raw[8:]
    else:
        raise ValueError(f"{name}: unexpected SWF signature {raw[:4]!r}")

    prefix, suffix = TARGETS[name.lower()]
    pattern = prefix + BRANCH_BYTES + suffix
    count = body.count(pattern)
    if count != 1:
        raise RuntimeError(f"{name}: expected exactly 1 GlobalFunc.SetText pattern match, found {count}")

    idx = body.index(pattern)
    patched_body = (
        body[:idx + len(prefix)]
        + NOP5
        + body[idx + len(prefix) + len(BRANCH_BYTES):]
    )
    assert len(patched_body) == len(body), "Patch changed decompressed body length!"

    return header + zlib.compress(patched_body, level=6)


def main() -> None:
    if not BA2_PATH.exists():
        raise FileNotFoundError(f"Could not find {BA2_PATH}")
    OUT_DIR.mkdir(parents=True, exist_ok=True)

    found = 0
    with open(BA2_PATH, "rb") as f:
        magic, ver, typ, count, name_off = struct.unpack("<4sI4sIQ", f.read(24))
        if magic != b"BTDX":
            raise RuntimeError(f"Unexpected BA2 magic {magic!r}")
        f.seek(name_off)
        names = [
            f.read(struct.unpack("<H", f.read(2))[0]).decode("latin1", "ignore")
            for _ in range(count)
        ]

        entry_start = 32 if ver >= 2 else 24
        f.seek(entry_start)
        entries = []
        for i in range(count):
            row = f.read(36)
            if len(row) < 36:
                break
            _nhash, _ext, _dhash, _flags, off, psize, rsize, _align = struct.unpack("<I4sIIQIII", row)
            if i < len(names) and names[i].lower() in TARGETS:
                entries.append((names[i], off, psize, rsize))

        for name, off, psize, rsize in entries:
            f.seek(off)
            blob = f.read(psize if psize else rsize)
            if psize:
                blob = zlib.decompress(blob)
            patched = patch_swf(name, blob)
            out_path = OUT_DIR / Path(name).name
            out_path.write_bytes(patched)
            print(f"Patched {name} -> {out_path} ({len(patched):,} bytes)")
            found += 1

    if found != len(TARGETS):
        raise RuntimeError(f"Expected {len(TARGETS)} SWF targets, patched {found}")
    print("Done! Real Scaleform HTML colors (<b>, <font color='#...'>) enabled for all terminals.")


if __name__ == "__main__":
    main()
