"""Build surgical custom GenesisTerminalKiosk_AssetLibrary.swf for Starfield Kiosk terminals.

Resilient to minor Starfield - Interface.ba2 updates: parses the DoABC constant pool,
class/instance traits, and AVM2 method bodies dynamically to locate target methods by
owner name rather than relying on hardcoded constant-pool indices.

Features enabled in the single ~70 KB Kiosk-only override (zero changes to ButtonClips.swf
or other menus, zero Bethesda binaries stored in git):

  1) DoABC patches (dynamic, owner-name lookup):
     - KioskBodyTextEntry.SetData (+1 B): Enable Scaleform HTML colors in Kiosk body text.
     - GenesisTerminalShared [static].SetAndScaleTextfieldText (+1 B): Enable Scaleform
       HTML colors inside clickable Kiosk button rows.
     - KioskView.SetData (0 B): Force 1,104+ px wide KioskButtonListLongEntry table rows.
     - KioskView.SetBodyText (+11 B, branches adjusted): Set tf.width = PageContentMask.width
       dynamically so text wraps cleanly inside BOTH the narrow left column (2-col pages)
       and the full-width centered document pane (read-only pages).

  2) 2-Column Mission-Board Split-Pane Geometry (1920x1080 stage):
     - Interactive pages (Frame 1 ShowBodyText / Short):
       LEFT  (x=80..705,  625x714 px): Details, live status, wallet, news, feedback.
       RIGHT (x=735..1840, 1104x714 px): Tall scrollable list of 8-9 colored clickable rows
                                         at native 1.0x font scale (no font squishing).
     - Read-only doc pages (Frame 2 ShowLargeBodyText / Long):
       Full-width 1,390x650 px centered at x=236 (pixel-aligned with vanilla).

Self-verifies all outer SWF tags, every modified DefineSprite inner tag stream to exact EOF,
and re-parses the patched DoABC bytecode + branch targets before writing.
Pure Python stdlib (zero external dependencies).
"""
from pathlib import Path
import struct
import zlib

STARFIELD_DATA = Path(r"D:\SteamLibrary\steamapps\common\Starfield\Data")
BA2_PATH = STARFIELD_DATA / "Starfield - Interface.ba2"
OUT_DIR = STARFIELD_DATA / "Interface"
TARGET_ASSET = "interface/genesisterminalkiosk_assetlibrary.swf"
OUT_NAME = "GenesisTerminalKiosk_AssetLibrary.swf"

BRANCH_OPS = {
    0x0C, 0x0D, 0x0E, 0x0F, 0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19, 0x1A
}


# ============================================================================
# SWF Bitstream Helpers (RECT / MATRIX / Tag Parsing)
# ============================================================================

class BitReader:
    def __init__(self, data: bytes, pos: int = 0):
        self.d = data
        self.byte = pos
        self.bit = 0

    def u(self, n: int) -> int:
        v = 0
        for _ in range(n):
            v = (v << 1) | ((self.d[self.byte] >> (7 - self.bit)) & 1)
            self.bit += 1
            if self.bit == 8:
                self.bit = 0
                self.byte += 1
        return v

    def s(self, n: int) -> int:
        v = self.u(n)
        if n and (v & (1 << (n - 1))):
            v -= (1 << n)
        return v

    def align(self) -> None:
        if self.bit:
            self.bit = 0
            self.byte += 1

    def skip_rect(self) -> None:
        nb = self.u(5)
        for _ in range(4):
            self.u(nb)
        self.align()

    def skip_matrix(self) -> None:
        if self.u(1):
            nb = self.u(5)
            self.u(nb)
            self.u(nb)
        if self.u(1):
            nb = self.u(5)
            self.u(nb)
            self.u(nb)
        nb = self.u(5)
        self.u(nb)
        self.u(nb)
        self.align()


class BitWriter:
    def __init__(self):
        self.bits = []

    def u(self, val: int, n: int) -> None:
        for i in range(n - 1, -1, -1):
            self.bits.append((val >> i) & 1)

    def s(self, val: int, n: int) -> None:
        if val < 0:
            val = (1 << n) + val
        self.u(val, n)

    def to_bytes(self) -> bytes:
        while len(self.bits) % 8:
            self.bits.append(0)
        out = bytearray()
        for i in range(0, len(self.bits), 8):
            b = 0
            for j in range(8):
                b = (b << 1) | self.bits[i + j]
            out.append(b)
        return bytes(out)


def signed_bits_needed(values) -> int:
    mx = max(abs(v) for v in values)
    if mx == 0:
        return 1
    bits = 1
    while (1 << (bits - 1)) <= mx:
        bits += 1
    return bits


def encode_rect(xmin_px: float, xmax_px: float, ymin_px: float, ymax_px: float) -> bytes:
    vals = [int(round(v * 20)) for v in (xmin_px, xmax_px, ymin_px, ymax_px)]
    nb = signed_bits_needed(vals)
    bw = BitWriter()
    bw.u(nb, 5)
    for v in vals:
        bw.s(v, nb)
    return bw.to_bytes()


def encode_matrix(sx: float, sy: float, tx_px: float, ty_px: float) -> bytes:
    bw = BitWriter()
    has_scale = (abs(sx - 1.0) > 1e-6) or (abs(sy - 1.0) > 1e-6)
    bw.u(1 if has_scale else 0, 1)
    if has_scale:
        fsx = int(round(sx * 65536.0))
        fsy = int(round(sy * 65536.0))
        nb = signed_bits_needed((fsx, fsy))
        bw.u(nb, 5)
        bw.s(fsx, nb)
        bw.s(fsy, nb)
    bw.u(0, 1)  # no rotate/skew
    ftx = int(round(tx_px * 20.0))
    fty = int(round(ty_px * 20.0))
    nb_t = signed_bits_needed((ftx, fty)) if (ftx or fty) else 0
    bw.u(nb_t, 5)
    if nb_t:
        bw.s(ftx, nb_t)
        bw.s(fty, nb_t)
    return bw.to_bytes()


def encode_tag(tt: int, data: bytes, force_long: bool = False) -> bytes:
    tl = len(data)
    if not force_long and tl < 0x3F:
        return struct.pack("<H", (tt << 6) | tl) + data
    return struct.pack("<HI", (tt << 6) | 0x3F, tl) + data


def make_place_object2_move(depth: int, mat: tuple) -> bytes:
    flags = 0x01 | 0x04  # PlaceFlagMove | PlaceFlagHasMatrix
    payload = struct.pack("<BH", flags, depth) + encode_matrix(*mat)
    return encode_tag(26, payload)


def parse_tags(buf: bytes, start: int = 0):
    tags = []
    pos = start
    while pos + 2 <= len(buf):
        tc = struct.unpack_from("<H", buf, pos)[0]
        pos += 2
        tt, tl = tc >> 6, tc & 0x3F
        is_long = (tl == 0x3F)
        if is_long:
            if pos + 4 > len(buf):
                raise RuntimeError(f"Truncated long tag header at offset {pos - 2}")
            tl = struct.unpack_from("<I", buf, pos)[0]
            pos += 4
        if pos + tl > len(buf):
            raise RuntimeError(f"Tag {tt} overruns buffer at {pos} (len={tl}, buf={len(buf)})")
        data = buf[pos:pos + tl]
        pos += tl
        tags.append((tt, is_long, data))
        if tt == 0:
            if tl != 0:
                raise RuntimeError(f"End tag has non-zero length {tl}")
            if pos != len(buf):
                raise RuntimeError(f"End tag ended at {pos}, expected exact EOF {len(buf)}")
            return tags
    raise RuntimeError("No SWF End tag found")


def swf_tags_offset(body: bytes) -> int:
    br = BitReader(body, 0)
    br.skip_rect()
    return br.byte + 4  # frame rate (2) + frame count (2)


def replace_place_matrix(tt: int, td: bytes, new_mat: tuple) -> tuple[int, bytes]:
    """Return (depth, updated_place_object_data) replacing only MATRIX."""
    fl = td[0]
    fl2 = td[1] if tt == 70 else 0
    p = 2 if tt == 70 else 1
    depth = struct.unpack_from("<H", td, p)[0]
    p += 2
    if tt == 70 and ((fl2 & 0x08) or ((fl2 & 0x10) and (fl & 0x02))):
        p = td.index(b"\x00", p) + 1
    if fl & 0x02:  # HasCharacter
        p += 2
    mat_start = p
    if fl & 0x04:  # HasMatrix
        mbr = BitReader(td, p)
        mbr.skip_matrix()
        mat_end = mbr.byte
    else:
        mat_end = mat_start
    new_fl = fl | 0x04
    new_hdr = bytes([new_fl]) + td[1:mat_start]
    return depth, new_hdr + encode_matrix(*new_mat) + td[mat_end:]


def get_place_depth(tt: int, td: bytes) -> int:
    p = 2 if tt == 70 else 1
    return struct.unpack_from("<H", td, p)[0]


# ============================================================================
# DoABC Reader & Dynamic AVM2 Patcher
# ============================================================================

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


def encode_s24(val: int) -> bytes:
    if val < 0:
        val += 0x1000000
    assert 0 <= val <= 0xFFFFFF
    return bytes((val & 0xFF, (val >> 8) & 0xFF, (val >> 16) & 0xFF))


def parse_abc_methods(abc: bytes):
    r = ABCReader(abc)
    r.u16()
    r.u16()

    for _ in range(max(0, r.u30() - 1)):
        r.u30()
    for _ in range(max(0, r.u30() - 1)):
        r.u30()
    for _ in range(max(0, r.u30() - 1)):
        r.p += 8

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
        r.u30()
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
        r.u30()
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
        r.u30()
        r.u30()
        r.u30()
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
        elif op in BRANCH_OPS:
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


def build_settext_html_replacement(label: str, info: dict, multinames):
    if info["max_stack"] < 4:
        raise RuntimeError(f"{label}: max_stack={info['max_stack']} too small")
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
    assert call_bytes[-1] == 0x02
    new_code = code[:s] + b"\x26" + call_bytes[:-1] + b"\x03" + code[e:]
    for bs, be, bop, bargs in ops:
        if bop in BRANCH_OPS:
            tgt = be + bargs[0]
            if (bs < s < tgt) or (tgt <= s < bs):
                raise RuntimeError(f"{label}: branch at {bs} -> {tgt} crosses patch point {s}")
    repl = encode_u30(len(new_code)) + new_code
    delta = len(repl) - (info["code_end"] - info["cl_start"])
    return info["cl_start"], info["code_end"], repl, delta


def build_long_entry_replacement(label: str, info: dict, multinames):
    code = info["code"]
    ops = decode_avm2_ops(code, multinames)
    hits = []
    for i in range(len(ops) - 2):
        s0, _e0, op0, _a0 = ops[i]
        _s1, _e1, op1, a1 = ops[i + 1]
        _s2, e2, op2, _a2 = ops[i + 2]
        if op0 == 0xD1 and op1 == 0x66 and a1[0].endswith("bUseKioskLongEntry") and op2 == 0x12:
            hits.append((s0, e2))
    if len(hits) != 1:
        raise RuntimeError(f"{label}: expected 1 bUseKioskLongEntry branch, found {len(hits)}")
    s, e = hits[0]
    new_code = code[:s] + (b"\x02" * (e - s)) + code[e:]
    assert len(new_code) == len(code)
    return info["code_start"], info["code_end"], new_code, 0


def build_body_width_replacement(label: str, info: dict, ss_info: dict, multinames):
    """Inject `tf.width = this.PageContentMask.width` right before `bottomScrollV` in SetBodyText."""
    if info["exc_count"] != 0:
        raise RuntimeError(f"{label}: unexpected exception handlers ({info['exc_count']})")
    if info["max_stack"] < 4:
        raise RuntimeError(f"{label}: max_stack={info['max_stack']} too small")

    # Dynamically extract exact public `width` multiname bytes from SetAndScaleTextfieldText
    ss_code = ss_info["code"]
    ss_ops = decode_avm2_ops(ss_code, multinames)
    width_mns = {ss_code[s + 1:e] for s, e, op, a in ss_ops if op == 0x66 and a[0] == "width"}
    if len(width_mns) != 1:
        raise RuntimeError(f"Expected 1 public width multiname in SetAndScaleTextfieldText, found {width_mns}")
    width_mn_bytes = next(iter(width_mns))

    code = info["code"]
    ops = decode_avm2_ops(code, multinames)
    mask_mns = {code[s + 1:e] for s, e, op, a in ops if op == 0x66 and a[0] == "PageContentMask"}
    if len(mask_mns) != 1:
        raise RuntimeError(f"Expected 1 PageContentMask multiname in SetBodyText, found {mask_mns}")
    mask_mn_bytes = next(iter(mask_mns))

    bsv_hits = [s for s, _e, op, a in ops if op == 0x66 and a[0] == "bottomScrollV"]
    if len(bsv_hits) != 1:
        raise RuntimeError(f"{label}: expected 1 getproperty bottomScrollV, found {len(bsv_hits)}")
    bsv_pos = bsv_hits[0]

    # Assert no lookupswitch target crosses bsv_pos
    for bs, _be, bop, bargs in ops:
        if bop == 0x1B:
            d, cases = bargs
            for off in (d, *cases):
                tgt = bs + off
                if (bs < bsv_pos < tgt) or (tgt <= bsv_pos < bs):
                    raise RuntimeError(f"{label}: lookupswitch at {bs} -> {tgt} crosses {bsv_pos}")

    # Stack on entry: [tf]; dup -> [tf, tf]; getlocal_0; mask; width -> [tf, tf, w]; setproperty width -> [tf]
    ins = b"\x2a\xd0\x66" + mask_mn_bytes + b"\x66" + width_mn_bytes + b"\x61" + width_mn_bytes
    ins_len = len(ins)

    # Adjust every crossing branch instruction before splicing
    buf = bytearray(code)
    adjusted = 0
    for bs, be, bop, bargs in ops:
        if bop in BRANCH_OPS:
            off = bargs[0]
            tgt = be + off
            new_off = off
            if bs < bsv_pos < tgt:
                new_off = off + ins_len
            elif tgt <= bsv_pos < bs:
                new_off = off - ins_len
            if new_off != off:
                buf[bs + 1:be] = encode_s24(new_off)
                adjusted += 1

    new_code = bytes(buf[:bsv_pos]) + ins + bytes(buf[bsv_pos:])
    assert len(new_code) == len(code) + ins_len
    print(f"    (adjusted {adjusted} crossing branch offsets in {label}, inserted {ins_len} B)")

    repl = encode_u30(len(new_code)) + new_code
    delta = len(repl) - (info["code_end"] - info["cl_start"])
    return info["cl_start"], info["code_end"], repl, delta


def patch_abc(abc: bytes):
    _strings, multinames, bodies = parse_abc_methods(abc)
    t_body = bodies.get("KioskBodyTextEntry.SetData")
    t_btn = bodies.get("GenesisTerminalShared [static].SetAndScaleTextfieldText")
    t_kv = bodies.get("KioskView.SetData")
    t_sbt = bodies.get("KioskView.SetBodyText")
    if not (t_body and t_btn and t_kv and t_sbt):
        raise RuntimeError("Missing expected Kiosk ABC method(s) in DoABC tag!")

    edits = [
        ("KioskBodyTextEntry.SetData (body HTML)", *build_settext_html_replacement("KioskBodyTextEntry.SetData", t_body, multinames)),
        ("GenesisTerminalShared.SetAndScaleTextfieldText (row HTML)", *build_settext_html_replacement("SetAndScaleTextfieldText", t_btn, multinames)),
        ("KioskView.SetData (wide table rows)", *build_long_entry_replacement("KioskView.SetData", t_kv, multinames)),
        ("KioskView.SetBodyText (dynamic TextField width)", *build_body_width_replacement("KioskView.SetBodyText", t_sbt, t_btn, multinames)),
    ]
    edits.sort(key=lambda x: x[1], reverse=True)
    buf = bytearray(abc)
    total_delta = 0
    for label, start, end, repl, delta in edits:
        buf[start:end] = repl
        total_delta += delta
        print(f"  Applied (dynamic): {label} (delta={delta:+d} B)")

    patched_abc = bytes(buf)

    # Post-patch ABC verification
    _ps, p_mns, p_bodies = parse_abc_methods(patched_abc)
    for name in ("KioskBodyTextEntry.SetData", "GenesisTerminalShared [static].SetAndScaleTextfieldText"):
        pops = decode_avm2_ops(p_bodies[name]["code"], p_mns)
        assert any(op == 0x4F and a[0].endswith("SetText") and a[1] == 3 for _, _, op, a in pops), \
            f"Post-check failed: {name} missing SetText(3)"
    kv_ops = decode_avm2_ops(p_bodies["KioskView.SetData"]["code"], p_mns)
    assert not any(op == 0x66 and a[0].endswith("bUseKioskLongEntry") for _, _, op, a in kv_ops), \
        "Post-check failed: KioskView.SetData still branches on bUseKioskLongEntry"

    # Verify EVERY branch target in KioskView.SetBodyText lands on a real instruction start!
    sbt_ops = decode_avm2_ops(p_bodies["KioskView.SetBodyText"]["code"], p_mns)
    valid_starts = {s for s, _e, _op, _a in sbt_ops}
    for bs, be, bop, bargs in sbt_ops:
        if bop in BRANCH_OPS:
            tgt = be + bargs[0]
            assert tgt in valid_starts, f"Invalid branch target {tgt} from {bs} in SetBodyText!"
        elif bop == 0x1B:
            d, cases = bargs
            for off in (d, *cases):
                assert (bs + off) in valid_starts, f"Invalid lookupswitch target {bs + off} from {bs}!"
    assert any(op == 0x61 and a[0] == "width" for _, _, op, a in sbt_ops), \
        "Post-check failed: SetBodyText missing setproperty width"

    return patched_abc, total_delta


# ============================================================================
# 2-Column Mission-Board Split-Pane Geometry Patcher
# ============================================================================

def rewrite_sprite(sid: int, td: bytes) -> bytes:
    """Rewrite inner PlaceObject matrices for the 2-column split-pane layout."""
    hdr = td[:4]
    stags = parse_tags(td, 4)
    out = bytearray(hdr)
    frame = 1

    # Frame -> depth -> (sx, sy, tx, ty)
    rules = {
        74: {  # KioskView
            1: {
                5: (1.0, 1.0, 735.0, 165.0),   # Right: KioskButtonListContainer_mc
                7: (1.0, 1.0, 80.0, 165.0),    # Left:  PageContents_mc
            },
            3: {
                5: (1.0, 1.0, 408.0, 180.0),   # HideBodyText: centered list
            },
        },
        73: {  # PageContents_36
            1: {
                1: (0.43, 1.85, 0.0, 0.0),     # bg panel -> 625 x 714 px
                3: (0.415, 0.96, 24.0, 30.0),  # mask     -> 577 x 635 px
                5: (1.0, 1.0, 24.0, 30.0),     # content origin
                9: (1.0, 1.0, 440.0, 675.0),   # page dots
            },
        },
        67: {  # KioskButtonListContainer_30
            1: {1: (1.0, 1.0, 0.0, 0.0)},
            2: {1: (1.0, 1.0, 0.0, 0.0)},
        },
        66: {  # KioskButtonList
            1: {
                1: (0.76, 2.13, 0.0, 0.0),      # mask   -> 1104 x 714 px
                2: (3.43, 25.48, 10.0, 0.0),    # border -> 1100 x 714 px (8-9 rows!)
                5: (1.0, 1.035, 0.0, 0.0),      # scrollbar -> 714 px tall
            },
            2: {
                1: (0.76, 2.13, 0.0, 0.0),
                2: (3.43, 25.48, 10.0, 0.0),
            },
        },
        33: {  # KioskButtonListLongEntry
            1: {
                1: (3.68, 0.815216, 0.0, 0.0),
                3: (1.53, 1.0, 0.0, 0.0),
                5: (1.53, 1.0, 0.0, 0.0),
                7: (1.53, 1.0, 0.0, 0.0),
                12: (1.0, 1.0, 42.0, 20.0),     # 1.0x native font scale!
            },
        },
    }

    # Extra PlaceObject2 Move tags to insert right before ShowFrame on Frame 2
    frame2_moves = {
        74: (7, (1.0, 1.0, 236.0, 156.0)),  # Full-width read-only docs centered at x=236
        73: (5, (1.0, 1.0, 35.0, 38.0)),    # Full-width read-only doc content aligned at (35, 38)
    }

    sprite_rules = rules[sid]
    applied = 0

    for tt, is_long, data in stags:
        if tt == 1:  # ShowFrame
            if frame == 2 and sid in frame2_moves:
                mv_depth, mv_mat = frame2_moves[sid]
                out.extend(make_place_object2_move(mv_depth, mv_mat))
                applied += 1
            out.extend(encode_tag(tt, data, force_long=is_long))
            frame += 1
        elif tt in (26, 70):
            depth = get_place_depth(tt, data)
            fmap = sprite_rules.get(frame, {})
            if depth in fmap:
                _d, new_data = replace_place_matrix(tt, data, fmap[depth])
                out.extend(encode_tag(tt, new_data))
                applied += 1
            else:
                out.extend(encode_tag(tt, data, force_long=is_long))
        else:
            out.extend(encode_tag(tt, data, force_long=is_long))

    rebuilt = bytes(out)
    # Self-verify rebuilt sprite inner tag stream cleanly to exact EOF
    verify_tags = parse_tags(rebuilt, 4)
    print(f"  Sprite {sid:2d}: {applied:2d} geometry edits, {len(verify_tags)} inner tags verified to EOF")
    return rebuilt


def rewrite_edittext_31(td: bytes) -> bytes:
    """Replace DefineEditText 31 RECT with (-2, 1020, -2, 36) keeping all other fields intact."""
    cid = struct.unpack_from("<H", td, 0)[0]
    assert cid == 31
    br = BitReader(td, 2)
    br.skip_rect()
    rest = td[br.byte:]
    rebuilt = td[:2] + encode_rect(-2.0, 1020.0, -2.0, 36.0) + rest
    print(f"  EditText 31: RECT resized to 1022x38 px (delta={len(rebuilt) - len(td):+d} B)")
    return rebuilt


# ============================================================================
# BA2 Extract & Main Patch Pipeline
# ============================================================================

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

    prefix_len = swf_tags_offset(body)
    tags = parse_tags(body, prefix_len)
    out = bytearray(body[:prefix_len])
    patched_abc = False
    target_sprites = {74, 73, 67, 66, 33}
    patched_sprites = set()
    patched_et31 = False

    print("Applying dynamic DoABC patches:")
    for tt, is_long, td in tags:
        if tt == 82 and not patched_abc:
            z = td.index(b"\x00", 4)
            new_abc, _delta = patch_abc(td[z + 1:])
            out.extend(encode_tag(tt, td[:z + 1] + new_abc, force_long=True))
            patched_abc = True
        elif tt == 37 and struct.unpack_from("<H", td, 0)[0] == 31:
            out.extend(encode_tag(tt, rewrite_edittext_31(td)))
            patched_et31 = True
        elif tt == 39:
            sid = struct.unpack_from("<H", td, 0)[0]
            if sid in target_sprites:
                out.extend(encode_tag(tt, rewrite_sprite(sid, td), force_long=True))
                patched_sprites.add(sid)
            else:
                out.extend(encode_tag(tt, td, force_long=is_long))
        else:
            out.extend(encode_tag(tt, td, force_long=is_long))

    assert patched_abc, "DoABC tag not patched!"
    assert patched_et31, "DefineEditText 31 not patched!"
    assert patched_sprites == target_sprites, f"Missing sprites: {target_sprites - patched_sprites}"

    patched_body = bytes(out)
    new_file_len = len(patched_body) + 8
    struct.pack_into("<I", header, 4, new_file_len)

    # Full outer SWF tag stream EOF verification
    final_tags = parse_tags(patched_body, prefix_len)
    print(f"Verified {len(final_tags)} outer SWF tags cleanly to EOF; FileLength={new_file_len:,} bytes")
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
    print("Done! 2-Column Mission-Board Split-Pane Kiosk SWF built and verified.")


if __name__ == "__main__":
    main()
