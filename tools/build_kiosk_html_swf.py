"""Build surgical custom GenesisTerminalKiosk_AssetLibrary.swf for Starfield Kiosk terminals.

Resilient to minor Starfield - Interface.ba2 updates: parses the DoABC constant pool,
class/instance traits, and AVM2 method bodies dynamically to locate target methods by
owner name rather than relying on hardcoded constant-pool indices.

Applies three verified surgical patches inside the single long-header DoABC tag (tag 82)
of interface/genesisterminalkiosk_assetlibrary.swf (~70 KB, Kiosk-only, zero changes to
ButtonClips.swf or other menus):

  A) KioskBodyTextEntry.SetData (+1 byte):
     Pass abHTMLText = true (3 args) to Shared:GlobalFunc.SetText so Kiosk body text
     renders real Scaleform HTML colors (<b>, <font color="#...">).
     (Patching GlobalFunc.SetText directly failed because ButtonClips.swf is imported
     first via ImportAssets2 and shadows Shared:GlobalFunc.)

  B) GenesisTerminalShared [static].SetAndScaleTextfieldText (+1 byte):
     Pass abHTMLText = true (3 args) to Shared:GlobalFunc.SetText so Kiosk button rows
     also render real Scaleform HTML colors.

  C) KioskView.SetData (0 byte delta):
     NOP out the `getlocal_1; getproperty bUseKioskLongEntry; iffalse SHORT` branch so
     Kiosk screens always use the wide 1,391 px KioskButtonListLongEntry table rows
     (2.6x wider than the default 536 px buttons).

Self-verifies all SWF tags cleanly to exact EOF AND re-parses the patched DoABC bytecode
before writing. Zero external dependencies (pure Python stdlib).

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


class ABCReader:
    def __init__(self, data: bytes):
        self.d = data
        self.p = 0

    def u8(self) -> int:
        v = self.d[self.p]
        self.p += 1
        return v

    def u16(self) -> int:
        v = struct.unpack_from("<H", self.d, self.p)[0]
        self.p += 2
        return v

    def s24(self) -> int:
        b0, b1, b2 = self.d[self.p], self.d[self.p + 1], self.d[self.p + 2]
        self.p += 3
        v = b0 | (b1 << 8) | (b2 << 16)
        return v - 0x1000000 if (v & 0x800000) else v

    def u30(self) -> int:
        res = 0
        shift = 0
        for _ in range(5):
            b = self.d[self.p]
            self.p += 1
            res |= (b & 0x7F) << shift
            if not (b & 0x80):
                break
            shift += 7
        return res

    def raw_bytes(self, n: int) -> bytes:
        v = self.d[self.p:self.p + n]
        self.p += n
        return v


def encode_u30(val: int) -> bytes:
    assert val >= 0
    out = bytearray()
    while True:
        b = val & 0x7F
        val >>= 7
        if val:
            out.append(b | 0x80)
        else:
            out.append(b)
            return bytes(out)


def parse_abc_methods(abc: bytes):
    """Return (strings, multinames, method_bodies_by_owner) with exact byte spans."""
    r = ABCReader(abc)
    r.u16()  # minor
    r.u16()  # major

    for _ in range(max(0, r.u30() - 1)):
        r.u30()  # int
    for _ in range(max(0, r.u30() - 1)):
        r.u30()  # uint
    for _ in range(max(0, r.u30() - 1)):
        r.p += 8  # double

    strings = [""]
    for _ in range(max(0, r.u30() - 1)):
        strings.append(r.raw_bytes(r.u30()).decode("utf-8", "replace"))

    nss = [("", 0)]
    for _ in range(max(0, r.u30() - 1)):
        kind = r.u8()
        name_idx = r.u30()
        nss.append((strings[name_idx] if name_idx < len(strings) else "", kind))

    for _ in range(max(0, r.u30() - 1)):
        for _ in range(r.u30()):
            r.u30()

    multinames = ["*"]
    for _ in range(max(0, r.u30() - 1)):
        kind = r.u8()
        if kind in (0x07, 0x0D):
            ns, nm = r.u30(), r.u30()
            ns_s = nss[ns][0] if ns < len(nss) else ""
            nm_s = strings[nm] if nm < len(strings) else ""
            multinames.append(f"{ns_s}:{nm_s}" if ns_s else nm_s)
        elif kind in (0x0F, 0x10):
            nm = r.u30()
            multinames.append(strings[nm] if nm < len(strings) else "")
        elif kind in (0x11, 0x12):
            multinames.append("<RTQNameL>")
        elif kind in (0x09, 0x0E):
            nm = r.u30()
            r.u30()
            multinames.append(strings[nm] if nm < len(strings) else "")
        elif kind in (0x1B, 0x1C):
            r.u30()
            multinames.append("<MultinameL>")
        elif kind == 0x1D:
            base = r.u30()
            pcnt = r.u30()
            for _ in range(pcnt):
                r.u30()
            multinames.append(f"TypeName({base})")
        else:
            raise ValueError(f"Unsupported multiname kind {hex(kind)}")

    methods = []
    for _ in range(r.u30()):
        pcnt = r.u30()
        r.u30()  # ret_type
        for _ in range(pcnt):
            r.u30()
        mname = r.u30()
        flags = r.u8()
        if flags & 0x08:
            for _ in range(r.u30()):
                r.u30()
                r.u8()
        if flags & 0x80:
            for _ in range(pcnt):
                r.u30()
        methods.append(strings[mname] if mname < len(strings) else "")

    for _ in range(r.u30()):
        r.u30()
        for _ in range(r.u30()):
            r.u30()
            r.u30()

    owner = {}

    def read_traits(owner_name: str):
        for _ in range(r.u30()):
            tname = multinames[r.u30()]
            ka = r.u8()
            k = ka & 0x0F
            if k in (0, 6):
                r.u30()
                r.u30()
                if r.u30() != 0:
                    r.u8()
            elif k in (1, 2, 3):
                r.u30()
                owner[r.u30()] = f"{owner_name}.{tname}"
            elif k == 4:
                r.u30()
                r.u30()
            elif k == 5:
                r.u30()
                owner[r.u30()] = f"{owner_name}.{tname}"
            if ka & 0x40:
                for _ in range(r.u30()):
                    r.u30()

    cls_count = r.u30()
    inst_names = []
    for _ in range(cls_count):
        cname = multinames[r.u30()]
        inst_names.append(cname)
        r.u30()  # super
        fl = r.u8()
        if fl & 0x08:
            r.u30()
        for _ in range(r.u30()):
            r.u30()
        owner[r.u30()] = f"{cname}.<ctor>"
        read_traits(cname)

    for ci in range(cls_count):
        owner[r.u30()] = f"{inst_names[ci]}.<cinit>"
        read_traits(f"{inst_names[ci]} [static]")

    for si in range(r.u30()):
        r.u30()
        read_traits(f"<script {si}>")

    bodies = {}
    for _ in range(r.u30()):
        midx = r.u30()
        max_stack = r.u30()
        r.u30()  # local_count
        r.u30()  # init_scope_depth
        r.u30()  # max_scope_depth
        cl_start = r.p
        code_len = r.u30()
        code_start = r.p
        code = r.raw_bytes(code_len)
        code_end = r.p
        exc_count = r.u30()
        for _ in range(exc_count):
            r.u30()
            r.u30()
            r.u30()
            r.u30()
            r.u30()
        read_traits(f"<body {midx}>")
        name = owner.get(midx, methods[midx])
        bodies[name] = {
            "max_stack": max_stack,
            "exc_count": exc_count,
            "cl_start": cl_start,
            "code_start": code_start,
            "code_end": code_end,
            "code": code,
        }

    return strings, multinames, bodies


def decode_avm2_ops(code: bytes, multinames):
    """Decode instruction stream into list of (start, end, op, args)."""
    r = ABCReader(code)
    ops = []
    simple = {
        0x02, 0x03, 0x09, 0x1C, 0x1D, 0x20, 0x21, 0x26, 0x27, 0x28, 0x29, 0x2A, 0x2B,
        0x30, 0x47, 0x48, 0x64, 0x70, 0x73, 0x74, 0x75, 0x76, 0x82, 0x85, 0x87, 0x90,
        0x91, 0x92, 0x93, 0x95, 0x96, 0xA0, 0xA1, 0xA2, 0xA3, 0xA4, 0xA5, 0xA6, 0xA7,
        0xA8, 0xA9, 0xAA, 0xAB, 0xAC, 0xAD, 0xAE, 0xAF, 0xB0, 0xB1, 0xB2, 0xB3, 0xB4,
        0xC0, 0xC1, 0xC5, 0xD0, 0xD1, 0xD2, 0xD3, 0xD4, 0xD5, 0xD6, 0xD7,
    }
    one_u30 = {
        0x08, 0x25, 0x2C, 0x2D, 0x2E, 0x2F, 0x31, 0x40, 0x41, 0x42, 0x49, 0x55, 0x56,
        0x58, 0x62, 0x63, 0x6C, 0x6D, 0xC2, 0xC3, 0xF0, 0xF1,
    }
    while r.p < len(code):
        start = r.p
        op = r.u8()
        if op in simple:
            args = ()
        elif op in one_u30:
            args = (r.u30(),)
        elif op in (0x24, 0x65):
            args = (r.u8(),)
        elif op in (0x0C, 0x0D, 0x0E, 0x0F, 0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19, 0x1A):
            args = (r.s24(),)
        elif op == 0x1B:
            d = r.s24()
            cnt = r.u30()
            cases = tuple(r.s24() for _ in range(cnt + 1))
            args = (d, cases)
        elif op == 0x32:
            args = (r.u30(), r.u30())
        elif op in (0x45, 0x46, 0x4A, 0x4C, 0x4E, 0x4F):
            mn = r.u30()
            ac = r.u30()
            args = (multinames[mn] if mn < len(multinames) else f"#{mn}", ac)
        elif op in (0x5D, 0x5E, 0x60, 0x61, 0x66, 0x68, 0x6A, 0x80, 0x86):
            mn = r.u30()
            args = (multinames[mn] if mn < len(multinames) else f"#{mn}",)
        elif op == 0xEF:
            r.u8()
            r.u30()
            r.u8()
            r.u30()
            args = ()
        else:
            raise RuntimeError(f"Unsupported AVM2 opcode {hex(op)} at offset {start}")
        ops.append((start, r.p, op, args))
    return ops


def swf_tags_offset(body: bytes) -> int:
    nbits = body[0] >> 3
    rect_bytes = (5 + nbits * 4 + 7) // 8
    return rect_bytes + 4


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


def build_settext_html_replacement(label: str, info: dict, multinames):
    """Patch single `callpropvoid SetText (2)` -> `pushtrue; callpropvoid SetText (3)`."""
    if info["max_stack"] < 4:
        raise RuntimeError(f"{label}: max_stack={info['max_stack']} too small for extra pushtrue")
    code = info["code"]
    ops = decode_avm2_ops(code, multinames)
    hits = [
        (s, e, op, args)
        for s, e, op, args in ops
        if op == 0x4F and args[0].endswith("SetText") and args[1] == 2
    ]
    if len(hits) != 1:
        raise RuntimeError(f"{label}: expected 1 callpropvoid SetText(2), found {len(hits)}")
    s, e, _op, _args = hits[0]
    call_bytes = code[s:e]
    assert call_bytes[-1] == 0x02, f"{label}: unexpected arg count byte {hex(call_bytes[-1])}"
    new_code = code[:s] + b"\x26" + call_bytes[:-1] + b"\x03" + code[e:]
    # Confirm no branch target crosses insertion point s
    for bs, be, bop, bargs in ops:
        if bop in (0x0C, 0x0D, 0x0E, 0x0F, 0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19, 0x1A):
            tgt = be + bargs[0]
            if (bs < s < tgt) or (tgt <= s < bs):
                raise RuntimeError(f"{label}: branch at {bs} -> {tgt} crosses patch point {s}")
    repl = encode_u30(len(new_code)) + new_code
    delta = len(repl) - (info["code_end"] - info["cl_start"])
    return info["cl_start"], info["code_end"], repl, delta


def build_long_entry_replacement(label: str, info: dict, multinames):
    """NOP out `getlocal_1; getproperty bUseKioskLongEntry; iffalse <s24>` in KioskView.SetData."""
    code = info["code"]
    ops = decode_avm2_ops(code, multinames)
    hits = []
    for i in range(len(ops) - 2):
        s0, e0, op0, _a0 = ops[i]
        s1, e1, op1, a1 = ops[i + 1]
        s2, e2, op2, _a2 = ops[i + 2]
        if op0 == 0xD1 and op1 == 0x66 and a1[0].endswith("bUseKioskLongEntry") and op2 == 0x12:
            hits.append((s0, e2))
    if len(hits) != 1:
        raise RuntimeError(f"{label}: expected 1 bUseKioskLongEntry branch, found {len(hits)}")
    s, e = hits[0]
    new_code = code[:s] + (b"\x02" * (e - s)) + code[e:]
    assert len(new_code) == len(code)
    return info["code_start"], info["code_end"], new_code, 0


def patch_abc(abc: bytes):
    _strings, multinames, bodies = parse_abc_methods(abc)
    t_body = bodies.get("KioskBodyTextEntry.SetData")
    t_btn = bodies.get("GenesisTerminalShared [static].SetAndScaleTextfieldText")
    t_kv = bodies.get("KioskView.SetData")
    if not (t_body and t_btn and t_kv):
        raise RuntimeError("Missing expected Kiosk ABC method(s) in DoABC tag!")

    edits = [
        ("KioskBodyTextEntry.SetData (body HTML)", *build_settext_html_replacement("KioskBodyTextEntry.SetData", t_body, multinames)),
        ("GenesisTerminalShared.SetAndScaleTextfieldText (row HTML)", *build_settext_html_replacement("SetAndScaleTextfieldText", t_btn, multinames)),
        ("KioskView.SetData (1391px wide table rows)", *build_long_entry_replacement("KioskView.SetData", t_kv, multinames)),
    ]
    # Apply from highest byte offset to lowest so earlier offsets stay valid
    edits.sort(key=lambda x: x[1], reverse=True)
    buf = bytearray(abc)
    total_delta = 0
    for label, start, end, repl, delta in edits:
        buf[start:end] = repl
        total_delta += delta
        print(f"  Applied (dynamic): {label} (delta={delta:+d} B)")

    patched_abc = bytes(buf)

    # Post-patch ABC verification: re-parse and verify all 3 target methods decode cleanly
    _ps, p_mns, p_bodies = parse_abc_methods(patched_abc)
    for name in ("KioskBodyTextEntry.SetData", "GenesisTerminalShared [static].SetAndScaleTextfieldText"):
        pops = decode_avm2_ops(p_bodies[name]["code"], p_mns)
        assert any(op == 0x4F and a[0].endswith("SetText") and a[1] == 3 for _, _, op, a in pops), \
            f"Post-check failed: {name} missing SetText(3)"
    kv_ops = decode_avm2_ops(p_bodies["KioskView.SetData"]["code"], p_mns)
    assert not any(op == 0x66 and a[0].endswith("bUseKioskLongEntry") for _, _, op, a in kv_ops), \
        "Post-check failed: KioskView.SetData still branches on bUseKioskLongEntry"

    return patched_abc, total_delta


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

    out = bytearray()
    pos = swf_tags_offset(body)
    out.extend(body[:pos])
    patched_tag = False
    total_delta = 0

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

        if tt == 82 and not patched_tag:
            z = tag_data.index(b"\x00", 4)
            prefix = tag_data[:z + 1]
            abc = tag_data[z + 1:]
            new_abc, delta = patch_abc(abc)
            new_tag_data = prefix + new_abc
            if is_long:
                out.extend(struct.pack("<HI", tc, len(new_tag_data)))
            else:
                assert len(new_tag_data) < 0x3F
                out.extend(struct.pack("<H", (tt << 6) | len(new_tag_data)))
            out.extend(new_tag_data)
            total_delta = delta
            patched_tag = True
        else:
            out.extend(body[tag_start:data_end])

        pos = data_end
        if tt == 0:
            break

    if not patched_tag:
        raise RuntimeError("No DoABC tag found in SWF!")

    patched_body = bytes(out)
    old_file_len = struct.unpack_from("<I", header, 4)[0]
    new_file_len = old_file_len + total_delta
    assert new_file_len == len(patched_body) + 8, f"FileLength mismatch: {new_file_len} != {len(patched_body) + 8}"
    struct.pack_into("<I", header, 4, new_file_len)

    tag_count = verify_swf_tags(patched_body)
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
    print("Done! Dynamic BA2-resilient Kiosk SWF built and verified.")


if __name__ == "__main__":
    main()
