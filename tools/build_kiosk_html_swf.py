"""Build surgical custom GenesisTerminalKiosk_AssetLibrary.swf enabling Scaleform HTML colors.

Why the previous GlobalFunc.SetText patch didn't render HTML tags in Kiosk mode:
  ButtonClips.swf is imported before GenesisTerminalKiosk_AssetLibrary.swf via ImportAssets2
  and shadows Shared:GlobalFunc.SetText, so patching GlobalFunc.SetText in the terminal or
  kiosk asset library SWFs was ignored at runtime.

Fix:
  Surgically patch KioskBodyTextEntry.SetData inside GenesisTerminalKiosk_AssetLibrary.swf
  (~70 KB, Kiosk-only, zero changes to ButtonClips.swf or other menus) to explicitly pass
  abHTMLText = true (3 args) to Shared:GlobalFunc.SetText(this.Text_tf, cleanedStr, true).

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

# Exact unique KioskBodyTextEntry.SetData sequence (u30 code_len + 34-byte method body, max_stack=6):
#   old: code_len=0x22 ... callpropvoid SetText (2); returnvoid
#   new: code_len=0x23 ... pushtrue; callpropvoid SetText (3); returnvoid
OLD_SEQ = bytes.fromhex("22d0306070d066b502d166cc0a60ab012ce50c2cf30942022c0146cd0a024ffa020247")
NEW_SEQ = bytes.fromhex("23d0306070d066b502d166cc0a60ab012ce50c2cf30942022c0146cd0a02264ffa020347")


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

    old_hits = body.count(OLD_SEQ)
    if old_hits != 1:
        raise RuntimeError(f"Expected exactly 1 KioskBodyTextEntry.SetData match, found {old_hits}")

    idx = body.index(OLD_SEQ)
    out = bytearray()
    pos = swf_tags_offset(body)
    out.extend(body[:pos])
    patched_tag = False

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

        if data_start <= idx and (idx + len(OLD_SEQ)) <= data_end:
            if tt != 82 or not is_long:
                raise RuntimeError(
                    f"Matched sequence is not inside a long-header DoABC tag (type={tt}, is_long={is_long})"
                )
            rel = idx - data_start
            new_tag_data = tag_data[:rel] + NEW_SEQ + tag_data[rel + len(OLD_SEQ):]
            new_tl = len(new_tag_data)
            assert new_tl == tl + 1
            out.extend(struct.pack("<HI", tc, new_tl))
            out.extend(new_tag_data)
            patched_tag = True
        else:
            out.extend(body[tag_start:data_end])

        pos = data_end
        if tt == 0:
            break

    if not patched_tag:
        raise RuntimeError("Failed to locate containing DoABC tag for KioskBodyTextEntry.SetData")

    patched_body = bytes(out)
    old_file_len = struct.unpack_from("<I", header, 4)[0]
    new_file_len = old_file_len + 1
    assert new_file_len == len(patched_body) + 8, f"FileLength mismatch: {new_file_len} != {len(patched_body) + 8}"
    struct.pack_into("<I", header, 4, new_file_len)

    # Self-verify SWF tag structure and patched sequence uniqueness
    tag_count = verify_swf_tags(patched_body)
    assert patched_body.count(OLD_SEQ) == 0, "OLD_SEQ still present after patch!"
    assert patched_body.count(NEW_SEQ) == 1, "NEW_SEQ count != 1 after patch!"

    print(f"Verified {tag_count} SWF tags cleanly to EOF; FileLength={new_file_len:,} bytes")
    return bytes(header) + zlib.compress(patched_body, level=6)


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    # Remove any old full-terminal SWF overrides so only the surgical Kiosk library is deployed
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
    print("Done! Kiosk HTML colors (<b>, <font color=\"#...\">) enabled via KioskBodyTextEntry.SetData.")


if __name__ == "__main__":
    main()
