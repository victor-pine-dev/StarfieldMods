"""Build surgical custom GenesisTerminalKiosk_AssetLibrary.swf for Starfield Kiosk terminals.

Applies three verified unique patches inside the single long-header DoABC tag (tag 82)
of interface/genesisterminalkiosk_assetlibrary.swf (~70 KB, Kiosk-only, zero changes to
ButtonClips.swf or other menus):

  A) KioskBodyTextEntry.SetData (+1 byte):
     Pass abHTMLText = true (3 args) to Shared:GlobalFunc.SetText so Kiosk body text
     renders real Scaleform HTML colors (<b>, <font color="#...">).
     (Patching GlobalFunc.SetText directly failed because ButtonClips.swf is imported
     first via ImportAssets2 and shadows Shared:GlobalFunc.)

  B) GenesisTerminalShared.SetAndScaleTextfieldText (+1 byte):
     Pass abHTMLText = true (3 args) to Shared:GlobalFunc.SetText so Kiosk button rows
     also render real Scaleform HTML colors.

  C) KioskView.SetData (0 byte delta):
     NOP out the `getlocal_1; getproperty bUseKioskLongEntry; iffalse SHORT` branch so
     Kiosk screens always use the wide 1,391 px KioskButtonListLongEntry table rows
     (2.6x wider than the default 536 px buttons).

Total delta: +2 bytes in DoABC tag length and SWF header FileLength.
Self-verifies all SWF tags cleanly to exact EOF before writing.

No proprietary Bethesda binaries are stored in this repository. Re-run after Starfield
updates if Bethesda updates Starfield - Interface.ba2.
"""
from pathlib import Path
import struct
import zlib

STARFIELD_DATA = Path(r"D:\SteamLibrary\steamapps\common\Starfield\Data")
BA2_PATH = STARFIELD_DATA / "Starfield - Interface.ba2"
OUT_DIR = STARFIELD_DATA / "Interface"
TARGET_ASSET = "interface/genesisterminalkiosk_assetlibrary.swf"
OUT_NAME = "GenesisTerminalKiosk_AssetLibrary.swf"

# A) KioskBodyTextEntry.SetData: u30 code_len 0x22 -> 0x23, insert pushtrue (0x26), args 2 -> 3
BT_OLD = bytes.fromhex("22d0306070d066b502d166cc0a60ab012ce50c2cf30942022c0146cd0a024ffa020247")
BT_NEW = bytes.fromhex("23d0306070d066b502d166cc0a60ab012ce50c2cf30942022c0146cd0a02264ffa020347")

# B) GenesisTerminalShared.SetAndScaleTextfieldText: u30 code_len 0x73 -> 0x74, insert pushtrue (0x26), args 2 -> 3
SS_OLD = bytes.fromhex("73d0306070d1d24ffa0202d146f10800")
SS_NEW = bytes.fromhex("74d0306070d1d2264ffa0203d146f10800")

# C) KioskView.SetData: NOP out `getlocal_1; getproperty bUseKioskLongEntry; iffalse +36` (8 bytes -> 8 NOPs)
KV_OLD = bytes.fromhex("d0d166e50b68eb04d166e60b12240000")
KV_NEW = bytes.fromhex("d0d166e50b68eb040202020202020202")

PATCHES = [
    ("KioskBodyTextEntry.SetData (body HTML)", BT_OLD, BT_NEW),
    ("GenesisTerminalShared.SetAndScaleTextfieldText (row HTML)", SS_OLD, SS_NEW),
    ("KioskView.SetData (1391px wide table rows)", KV_OLD, KV_NEW),
]


def swf_tags_offset(body: bytes) -> int:
    nbits = body[0] >> 3
    rect_bytes = (5 + nbits * 4 + 7) // 8
    return rect_bytes + 4  # frame rate (2) + frame count (2)


def verify_swf_tags(body: bytes) -> int:
    pos = swf_tags_offset(body)
    count = 0
    while pos + 2 <= len(body):
        tc = struct.unpack_from("<H", body, pos)[0]
        pos += 2
        tt, tl = tc >> 6, tc & 0x3F
        if tl == 0x3F:
            if pos + 4 > len(body):
                raise RuntimeError(f"Truncated long tag header at offset {pos - 2}")
            tl = struct.unpack_from("<I", body, pos)[0]
            pos += 4
        if pos + tl > len(body):
            raise RuntimeError(f"Tag {tt} overruns SWF body at offset {pos} (len={tl}, body={len(body)})")
        pos += tl
        count += 1
        if tt == 0:
            if tl != 0:
                raise RuntimeError(f"End tag has non-zero length {tl}")
            if pos != len(body):
                raise RuntimeError(f"End tag ended at {pos}, expected exact EOF {len(body)}")
            return count
    raise RuntimeError("No SWF End tag found")


def extract_target_swf() -> bytes:
    if not BA2_PATH.exists():
        raise FileNotFoundError(f"Could not find {BA2_PATH}")
    with open(BA2_PATH, "rb") as f:
        magic, ver, _typ, count, name_off = struct.unpack("<4sI4sIQ", f.read(24))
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
            if i < len(names) and names[i].lower() == TARGET_ASSET:
                entries.append((names[i], off, psize, rsize))

        if len(entries) != 1:
            raise RuntimeError(f"Expected exactly 1 entry for {TARGET_ASSET}, found {len(entries)}")

        _name, off, psize, rsize = entries[0]
        f.seek(off)
        blob = f.read(psize if psize else rsize)
        if psize:
            blob = zlib.decompress(blob)
        return blob


def patch_kiosk_swf(raw: bytes) -> bytes:
    sig = raw[:3]
    if sig == b"CWS":
        header = bytearray(raw[:8])
        body = zlib.decompress(raw[8:])
    elif sig == b"FWS":
        header = bytearray(b"CWS" + raw[3:8])
        body = raw[8:]
    else:
        raise ValueError(f"Unexpected SWF signature: {raw[:4]!r}")

    # Verify every patch matches exactly once in the decompressed body
    offsets = {}
    for label, old, _new in PATCHES:
        hits = body.count(old)
        if hits != 1:
            raise RuntimeError(f"{label}: expected exactly 1 match, found {hits}")
        offsets[label] = (body.index(old), len(old))

    out = bytearray()
    pos = swf_tags_offset(body)
    out.extend(body[:pos])
    patched_tag = False
    total_delta = sum(len(new) - len(old) for _, old, new in PATCHES)
    assert total_delta == 2, f"Expected total delta +2, got {total_delta}"

    while pos + 2 <= len(body):
        tag_start = pos
        tc = struct.unpack_from("<H", body, pos)[0]
        pos += 2
        tt, tl = tc >> 6, tc & 0x3F
        is_long = (tl == 0x3F)
        if is_long:
            tl = struct.unpack_from("<I", body, pos)[0]
            pos += 4
        data_start = pos
        data_end = pos + tl
        tag_data = body[data_start:data_end]

        in_tag = [
            (data_start <= off and (off + ln) <= data_end)
            for off, ln in offsets.values()
        ]
        if any(in_tag):
            if not all(in_tag):
                raise RuntimeError("Not all 3 patch sequences reside in the same DoABC tag!")
            if tt != 82 or not is_long:
                raise RuntimeError(
                    f"Matched sequences are not inside a long-header DoABC tag (type={tt}, is_long={is_long})"
                )
            new_tag_data = tag_data
            for label, old, new in PATCHES:
                assert new_tag_data.count(old) == 1, f"{label}: duplicate or missing inside DoABC tag"
                new_tag_data = new_tag_data.replace(old, new, 1)
                print(f"  Applied: {label} (delta={len(new) - len(old):+d} B)")

            new_tl = len(new_tag_data)
            assert new_tl == tl + total_delta, f"DoABC length mismatch: {new_tl} != {tl + total_delta}"
            out.extend(struct.pack("<HI", tc, new_tl))
            out.extend(new_tag_data)
            patched_tag = True
        else:
            out.extend(body[tag_start:data_end])

        pos = data_end
        if tt == 0:
            break

    if not patched_tag:
        raise RuntimeError("Failed to locate containing DoABC tag for patches")

    patched_body = bytes(out)
    old_file_len = struct.unpack_from("<I", header, 4)[0]
    new_file_len = old_file_len + total_delta
    assert new_file_len == len(patched_body) + 8, f"FileLength mismatch: {new_file_len} != {len(patched_body) + 8}"
    struct.pack_into("<I", header, 4, new_file_len)

    # Self-verify SWF tag structure and patch uniqueness
    tag_count = verify_swf_tags(patched_body)
    for label, old, new in PATCHES:
        assert patched_body.count(old) == 0, f"{label}: OLD bytes still present!"
        assert patched_body.count(new) == 1, f"{label}: NEW bytes count != 1!"

    print(f"Verified {tag_count} SWF tags cleanly to EOF; FileLength={new_file_len:,} bytes")
    return bytes(header) + zlib.compress(patched_body, level=6)


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for stale in ("genesisterminalmenu.swf", "genesisterminalmenu_lrg.swf"):
        sp = OUT_DIR / stale
        if sp.exists():
            sp.unlink()
            print(f"Removed stale override: {sp}")

    raw = extract_target_swf()
    patched = patch_kiosk_swf(raw)
    out_path = OUT_DIR / OUT_NAME
    out_path.write_bytes(patched)
    print(f"Wrote {out_path} ({len(patched):,} bytes)")
    print("Done! Kiosk HTML colors (body + button rows) and 1,391 px wide table rows enabled.")


if __name__ == "__main__":
    main()
