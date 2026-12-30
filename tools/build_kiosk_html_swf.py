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
     - KioskView.SetData (dynamic conditional layout, branches adjusted): Keep vanilla door
       terminals & vanilla kiosks (bUseKioskLongEntry == false) 100% vanilla; activate the
       2-column split-pane layout ONLY for opt-in menus (MenuButtonStyle: UseLongKioskEntry).
     - KioskView.SetBodyText (+11 B, branches adjusted): Set tf.width = PageContentMask.width
       dynamically so text wraps cleanly inside BOTH the narrow left column (2-col pages)
       and the full-width centered document pane (read-only / vanilla pages).
     - KioskButtonListEntry.Label (0 B): Override DEFAULT_TEXT_SIZE (34 -> 25 px) for crisp rows.

  2) Opt-In 2-Column Mission-Board Split-Pane Geometry (1920x1080 stage):
     - Vanilla Kiosks / Door Terminals (bUseKioskLongEntry == false):
       100% untouched vanilla geometry, centered short buttons (Sprite 66/67 Frame 1,
       Sprite 73/74 untouched).
     - Opt-In Mod Menus (MenuButtonStyle: UseLongKioskEntry -> Frame 2 of Sprite 66/67):
       LEFT  (x=55..764,  709x710 px, 655 px text @ 26 px, 6 px leading): Details & live status.
       RIGHT (x=780..1816, 1,036x68 px buttons @ 25 px, 26 px symmetrical padding).
     - Read-only doc pages (Frame 2 ShowLargeBodyText / Long):
       Full-width 1,390x564 px centered at x=236 (@ 26 px).

Self-verifies all outer SWF tags, every modified DefineSprite inner tag stream to exact EOF,
and re-parses the patched DoABC bytecode + branch targets before writing.
Pure Python stdlib (zero external dependencies).
"""
from pathlib import Path
import struct
import subprocess
import zlib

REPO_ROOT = Path(__file__).resolve().parent.parent
TOOLS_DIR = REPO_ROOT / "tools"
ASSETS_EXCHANGE_DIR = TOOLS_DIR / "assets" / "exchange"
AS3_SRC = TOOLS_DIR / "as3" / "ExchangeTradeCard.hx"
HAXE_EXE = REPO_ROOT / ".tools" / "haxe" / "haxe.exe"
CARD_SWF_OUT = REPO_ROOT / ".tools" / "ExchangeTradeCard.swf"
THUMB_BASE_CID = 500
THUMB_COUNT = 20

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
    public_qnames = {}
    for _ in range(max(0, r.u30() - 1)):
        idx = len(multinames)
        kind = r.u8()
        if kind in (0x07, 0x0D):
            ns, nm = r.u30(), r.u30()
            ns_s = nss[ns][0] if ns < len(nss) else ""
            ns_k = nss[ns][1] if ns < len(nss) else 0
            nm_s = strings[nm] if nm < len(strings) else ""
            multinames.append(f"{ns_s}:{nm_s}" if ns_s else nm_s)
            if kind == 0x07 and ns_s == "" and ns_k == 22 and nm_s not in public_qnames:
                public_qnames[nm_s] = idx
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
        ms_start = r.p
        max_stack = r.u30()
        ms_end = r.p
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
            "ms_start": ms_start,
            "ms_end": ms_end,
            "exc_count": exc_count,
            "cl_start": cl_start,
            "code_start": code_start,
            "code_end": code_end,
            "code": code,
        }

    return strings, multinames, public_qnames, bodies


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


def _push_int(val: int) -> bytes:
    if -128 <= val <= 127:
        return bytes((0x24, val & 0xFF))
    return b"\x25" + encode_u30(val)


def build_conditional_layout_replacement(label: str, info: dict, multinames, public_qnames: dict, strings):
    """Inject opt-in 2-column split-pane layout into KioskView.SetData ONLY when bUseKioskLongEntry is true.

    Leaves vanilla door terminals and vanilla kiosks (bUseKioskLongEntry == false) 100% vanilla.
    All injected ops stay within max_stack <= 2.
    """
    if info["exc_count"] != 0:
        raise RuntimeError(f"{label}: unexpected exception handlers ({info['exc_count']})")
    if info["max_stack"] < 2:
        raise RuntimeError(f"{label}: max_stack={info['max_stack']} too small")

    req = (
        "PageContents_mc",
        "PageContentMask",
        "PageIndicator",
        "KioskButtonListContainer_mc",
        "x",
        "y",
        "width",
        "height",
        "getChildAt",
        "gotoAndStop",
    )
    mn = {}
    for name in req:
        if name not in public_qnames:
            raise RuntimeError(f"{label}: missing public QName {name!r} in DoABC")
        mn[name] = encode_u30(public_qnames[name])

    code = info["code"]
    ops = decode_avm2_ops(code, multinames)

    # Locate bUseKioskLongEntry multiname bytes directly from KioskView.SetData
    long_mns = {code[s + 1:e] for s, e, op, a in ops if op == 0x66 and a[0].endswith("bUseKioskLongEntry")}
    if len(long_mns) != 1:
        raise RuntimeError(f"{label}: expected 1 bUseKioskLongEntry property, found {len(long_mns)}")
    mn_buse = next(iter(long_mns))

    # Locate pushstring "Long" bytes directly from KioskView.SetData
    long_str_ops = [
        code[s:e]
        for s, e, op, a in ops
        if op == 0x2C and a[0] < len(strings) and strings[a[0]] == "Long"
    ]
    if len(long_str_ops) != 1:
        raise RuntimeError(f"{label}: expected 1 pushstring 'Long', found {len(long_str_ops)}")
    push_long = long_str_ops[0]

    # Locate the 3 splice offsets dynamically:
    # A: the `jump` right after PageContents_mc.gotoAndStop("Long") in SHOW_LARGE_BODY_TEXT
    # B: `getlocal_0; getlocal_1; getproperty sBody; callpropvoid SetBodyText(1)`
    # C: `getlocal_0; getproperty PageIndicator` right after HIDE_BODY_TEXT
    pos_a = pos_b = pos_c = None
    for i in range(len(ops) - 3):
        s0, _e0, op0, a0 = ops[i]
        s1, _e1, op1, a1 = ops[i + 1]
        s2, _e2, op2, a2 = ops[i + 2]
        s3, _e3, op3, a3 = ops[i + 3]
        if op0 == 0x2C and a0[0] < len(strings) and strings[a0[0]] == "Long" and op1 == 0x4F and a1[0].endswith("gotoAndStop") and op2 == 0x10:
            pos_a = s2
        if op0 == 0xD0 and op1 == 0xD1 and op2 == 0x66 and a2[0].endswith("sBody") and op3 == 0x4F and a3[0].endswith("SetBodyText"):
            pos_b = s0
        if op0 == 0x4F and a0[0].endswith("gotoAndStop") and op1 == 0xD0 and op2 == 0x66 and a2[0].endswith("PageIndicator"):
            pos_c = s1

    if pos_a is None or pos_b is None or pos_c is None or not (pos_a < pos_b < pos_c):
        raise RuntimeError(f"{label}: failed to locate splice points (A={pos_a}, B={pos_b}, C={pos_c})")

    def set_prop(obj_name: str, prop_name: str, val: int) -> bytes:
        return b"\xd0\x66" + mn[obj_name] + _push_int(val) + b"\x61" + mn[prop_name]

    def set_bg_width(val: int) -> bytes:
        # this.PageContents_mc.getChildAt(0).width = val  (max_stack = 2!)
        return b"\xd0\x66" + mn["PageContents_mc"] + b"\x24\x00\x46" + mn["getChildAt"] + b"\x01" + _push_int(val) + b"\x61" + mn["width"]

    def make_if_long(then_body: bytes, else_body: bytes) -> bytes:
        # if (data.bUseKioskLongEntry) { then_body } else { else_body }
        jump_over_else = b"\x10" + encode_s24(len(else_body))
        then_full = then_body + jump_over_else
        cond = b"\xd1\x66" + mn_buse + b"\x12" + encode_s24(len(then_full))
        return cond + then_full + else_body

    # Block A: SHOW_LARGE_BODY_TEXT (read-only full-width docs) -> reset full-width centered layout
    block_a = (
        set_prop("PageContents_mc", "x", 236)
        + set_prop("PageContents_mc", "y", 156)
        + set_bg_width(1453)
        + set_prop("PageContentMask", "width", 1390)
        + set_prop("PageContentMask", "height", 564)
        + set_prop("PageIndicator", "x", 1188)
    )

    # Block B: SHOW_BODY_TEXT -> 2-column split-pane ONLY if bUseKioskLongEntry, else 100% vanilla
    b_then = (
        b"\xd0\x66" + mn["PageContents_mc"] + push_long + b"\x4f" + mn["gotoAndStop"] + b"\x01"
        + set_prop("PageContents_mc", "x", 55)
        + set_prop("PageContents_mc", "y", 156)
        + set_bg_width(709)
        + set_prop("PageContentMask", "width", 655)
        + set_prop("PageContentMask", "height", 648)
        + set_prop("PageIndicator", "x", 520)
        + set_prop("KioskButtonListContainer_mc", "x", 770)
        + set_prop("KioskButtonListContainer_mc", "y", 165)
    )
    b_else = (
        set_prop("PageContents_mc", "x", 236)
        + set_prop("PageContents_mc", "y", 156)
        + set_bg_width(1453)
        + set_prop("PageContentMask", "width", 1390)
        + set_prop("PageContentMask", "height", 242)
        + set_prop("PageIndicator", "x", 1188)
        + set_prop("KioskButtonListContainer_mc", "x", 591)
        + set_prop("KioskButtonListContainer_mc", "y", 561)
    )
    block_b = make_if_long(b_then, b_else)

    # Block C: HIDE_BODY_TEXT -> centered wide list if bUseKioskLongEntry, else exact vanilla (590, 337)
    c_then = (
        set_prop("KioskButtonListContainer_mc", "x", 432)
        + set_prop("KioskButtonListContainer_mc", "y", 180)
    )
    c_else = (
        set_prop("KioskButtonListContainer_mc", "x", 590)
        + set_prop("KioskButtonListContainer_mc", "y", 337)
    )
    block_c = make_if_long(c_then, c_else)

    splices = [(pos_a, block_a), (pos_b, block_b), (pos_c, block_c)]

    def mapped_pos(orig_off: int) -> int:
        return orig_off + sum(len(blk) for sp, blk in splices if sp <= orig_off)

    # Assert no lookupswitch exists in KioskView.SetData
    for _bs, _be, bop, _bargs in ops:
        if bop == 0x1B:
            raise RuntimeError(f"{label}: unexpected lookupswitch")

    # Adjust every existing branch in KioskView.SetData to point to mapped_pos(orig_target)
    buf = bytearray(code)
    adjusted = 0
    for bs, be, bop, bargs in ops:
        if bop in BRANCH_OPS:
            orig_tgt = be + bargs[0]
            new_be = mapped_pos(bs) + (be - bs)
            new_tgt = mapped_pos(orig_tgt)
            new_off = new_tgt - new_be
            if new_off != bargs[0]:
                buf[bs + 1:be] = encode_s24(new_off)
                adjusted += 1

    # Splice blocks in reverse offset order
    for sp, blk in reversed(splices):
        buf[sp:sp] = blk

    new_code = bytes(buf)
    ins_total = sum(len(blk) for _, blk in splices)
    assert len(new_code) == len(code) + ins_total
    print(f"    (adjusted {adjusted} crossing branch offsets in {label}, inserted {ins_total} B across 3 blocks)")

    repl = encode_u30(len(new_code)) + new_code
    delta = len(repl) - (info["code_end"] - info["cl_start"])
    return info["cl_start"], info["code_end"], repl, delta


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


def build_button_default_size_replacement(label: str, info: dict, multinames, target_size: int = 25):
    """Replace `getlocal_0; getproperty DEFAULT_TEXT_SIZE` with `pushbyte <target_size>` (0 B delta)."""
    code = info["code"]
    ops = decode_avm2_ops(code, multinames)
    hits = []
    for i in range(len(ops) - 2):
        s0, _e0, op0, _a0 = ops[i]
        _s1, e1, op1, a1 = ops[i + 1]
        _s2, _e2, op2, a2 = ops[i + 2]
        if (
            op0 == 0xD0
            and op1 == 0x66
            and a1[0].endswith("DEFAULT_TEXT_SIZE")
            and op2 == 0x4F
            and a2[0].endswith("SetAndScaleTextfieldText")
            and a2[1] == 3
        ):
            hits.append((s0, e1))
    if len(hits) != 1:
        raise RuntimeError(f"{label}: expected 1 DEFAULT_TEXT_SIZE before SetAndScaleTextfieldText(3), found {len(hits)}")
    s, e = hits[0]
    span = e - s
    if span < 2:
        raise RuntimeError(f"{label}: byte span {span} too small for pushbyte")
    for bs, be, bop, bargs in ops:
        if bop in BRANCH_OPS:
            tgt = be + bargs[0]
            if (bs < s < tgt) or (tgt <= e < bs):
                raise RuntimeError(f"{label}: branch at {bs} -> {tgt} crosses patch span [{s}:{e}]")
    repl = bytes((0x24, target_size)) + (b"\x02" * (span - 2))
    new_code = code[:s] + repl + code[e:]
    assert len(new_code) == len(code)
    return info["code_start"], info["code_end"], new_code, 0


def patch_abc(abc: bytes):
    strings, multinames, public_qnames, bodies = parse_abc_methods(abc)
    t_body = bodies.get("KioskBodyTextEntry.SetData")
    t_btn = bodies.get("GenesisTerminalShared [static].SetAndScaleTextfieldText")
    t_kv = bodies.get("KioskView.SetData")
    t_sbt = bodies.get("KioskView.SetBodyText")
    t_lbl = bodies.get("KioskButtonListEntry.Label")
    if not (t_body and t_btn and t_kv and t_sbt and t_lbl):
        raise RuntimeError("Missing expected Kiosk ABC method(s) in DoABC tag!")

    edits = [
        ("KioskBodyTextEntry.SetData (body HTML)", *build_settext_html_replacement("KioskBodyTextEntry.SetData", t_body, multinames)),
        ("GenesisTerminalShared.SetAndScaleTextfieldText (row HTML)", *build_settext_html_replacement("SetAndScaleTextfieldText", t_btn, multinames)),
        ("KioskView.SetData (opt-in 2-col layout)", *build_conditional_layout_replacement("KioskView.SetData", t_kv, multinames, public_qnames, strings)),
        ("KioskView.SetBodyText (dynamic TextField width)", *build_body_width_replacement("KioskView.SetBodyText", t_sbt, t_btn, multinames)),
        ("KioskButtonListEntry.Label (DEFAULT_TEXT_SIZE=25)", *build_button_default_size_replacement("KioskButtonListEntry.Label", t_lbl, multinames, 25)),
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
    _ps, p_mns, _pq, p_bodies = parse_abc_methods(patched_abc)
    for name in ("KioskBodyTextEntry.SetData", "GenesisTerminalShared [static].SetAndScaleTextfieldText"):
        pops = decode_avm2_ops(p_bodies[name]["code"], p_mns)
        assert any(op == 0x4F and a[0].endswith("SetText") and a[1] == 3 for _, _, op, a in pops), \
            f"Post-check failed: {name} missing SetText(3)"

    # Verify EVERY branch target in BOTH KioskView.SetData and KioskView.SetBodyText!
    for mname in ("KioskView.SetData", "KioskView.SetBodyText"):
        mops = decode_avm2_ops(p_bodies[mname]["code"], p_mns)
        valid_starts = {s for s, _e, _op, _a in mops}
        for bs, be, bop, bargs in mops:
            if bop in BRANCH_OPS:
                tgt = be + bargs[0]
                assert tgt in valid_starts, f"Invalid branch target {tgt} from {bs} in {mname}!"
            elif bop == 0x1B:
                d, cases = bargs
                for off in (d, *cases):
                    assert (bs + off) in valid_starts, f"Invalid lookupswitch target {bs + off} from {bs} in {mname}!"

    kv_ops = decode_avm2_ops(p_bodies["KioskView.SetData"]["code"], p_mns)
    assert sum(1 for _, _, op, a in kv_ops if op == 0x66 and a[0].endswith("bUseKioskLongEntry")) == 3, \
        "Post-check failed: KioskView.SetData should have 3 bUseKioskLongEntry checks (entry class + ShowBody + HideBody)"

    lbl_ops = decode_avm2_ops(p_bodies["KioskButtonListEntry.Label"]["code"], p_mns)
    assert not any(op == 0x66 and a[0].endswith("DEFAULT_TEXT_SIZE") for _, _, op, a in lbl_ops), \
        "Post-check failed: KioskButtonListEntry.Label still references DEFAULT_TEXT_SIZE"
    assert any(op == 0x24 and a == (25,) for _, _, op, a in lbl_ops), \
        "Post-check failed: KioskButtonListEntry.Label missing pushbyte 25"

    sbt_ops = decode_avm2_ops(p_bodies["KioskView.SetBodyText"]["code"], p_mns)
    assert any(op == 0x61 and a[0] == "width" for _, _, op, a in sbt_ops), \
        "Post-check failed: SetBodyText missing setproperty width"

    # Phase 2: Append ExchangeTradeCard public QNames + wire KioskView.SetData & onKioskListPlayFocusSound hooks
    patched_abc = append_abc_public_qnames(patched_abc, ["ExchangeTradeCard", "onSetData", "onFocusChanged"])
    patched_abc = inject_trade_card_hooks(patched_abc)

    return patched_abc, len(patched_abc) - len(abc)


def append_abc_public_qnames(abc: bytes, names: list[str]) -> bytes:
    """Append new UTF-8 strings + public package QNames to the END of an ABC constant pool (0 existing indices shifted)."""
    r = ABCReader(abc)
    r.u16()
    r.u16()
    for _ in range(max(0, r.u30() - 1)):
        r.u30()
    for _ in range(max(0, r.u30() - 1)):
        r.u30()
    for _ in range(max(0, r.u30() - 1)):
        r.p += 8

    str_cnt_start = r.p
    str_cnt = r.u30()
    str_cnt_end = r.p
    strings = [""]
    for _ in range(max(0, str_cnt - 1)):
        strings.append(r.raw_bytes(r.u30()).decode("utf-8", "replace"))
    str_end = r.p

    ns_cnt = r.u30()
    pub_pkg_ns_idx = None
    for idx in range(1, ns_cnt):
        kind = r.u8()
        nm_idx = r.u30()
        nm_s = strings[nm_idx] if nm_idx < len(strings) else ""
        if kind == 22 and nm_s == "" and pub_pkg_ns_idx is None:
            pub_pkg_ns_idx = idx
    if pub_pkg_ns_idx is None:
        raise RuntimeError("Could not locate public package namespace (kind=22, name='') in DoABC")

    for _ in range(max(0, r.u30() - 1)):
        for _ in range(r.u30()):
            r.u30()

    mn_cnt_start = r.p
    mn_cnt = r.u30()
    mn_cnt_end = r.p
    for _ in range(max(0, mn_cnt - 1)):
        kind = r.u8()
        if kind in (0x07, 0x0D):
            r.u30(); r.u30()
        elif kind in (0x0F, 0x10):
            r.u30()
        elif kind in (0x11, 0x12):
            pass
        elif kind in (0x09, 0x0E):
            r.u30(); r.u30()
        elif kind in (0x1B, 0x1C):
            r.u30()
        elif kind == 0x1D:
            r.u30()
            for _ in range(r.u30()):
                r.u30()
        else:
            raise ValueError(f"Unsupported multiname kind {hex(kind)}")
    mn_end = r.p

    # Determine which strings need adding
    str_to_idx = {s: i for i, s in enumerate(strings)}
    add_str_bytes = bytearray()
    added_str_count = 0
    resolved_str_idx = {}
    for nm in names:
        if nm in str_to_idx:
            resolved_str_idx[nm] = str_to_idx[nm]
        else:
            new_idx = len(strings) + added_str_count
            raw = nm.encode("utf-8")
            add_str_bytes.extend(encode_u30(len(raw)) + raw)
            resolved_str_idx[nm] = new_idx
            added_str_count += 1

    # Always append QNames (0x07, pub_pkg_ns_idx, str_idx) for the requested names
    add_mn_bytes = bytearray()
    for nm in names:
        add_mn_bytes.append(0x07)
        add_mn_bytes.extend(encode_u30(pub_pkg_ns_idx))
        add_mn_bytes.extend(encode_u30(resolved_str_idx[nm]))

    new_str_cnt = (str_cnt if str_cnt > 0 else 1) + added_str_count
    new_mn_cnt = (mn_cnt if mn_cnt > 0 else 1) + len(names)

    # Apply replacements from back to front so offsets stay exact
    buf = bytearray(abc)
    buf[mn_end:mn_end] = add_mn_bytes
    buf[mn_cnt_start:mn_cnt_end] = encode_u30(new_mn_cnt)
    buf[str_end:str_end] = add_str_bytes
    buf[str_cnt_start:str_cnt_end] = encode_u30(new_str_cnt)

    out = bytes(buf)
    _s, _m, pq, _b = parse_abc_methods(out)
    for nm in names:
        assert nm in pq, f"Failed to append public QName {nm!r}"
    print(f"  Appended {added_str_count} string(s) & {len(names)} public QName(s) to Kiosk DoABC")
    return out


def inject_trade_card_hooks(abc: bytes) -> bytes:
    """Inject static calls to ExchangeTradeCard.onSetData & onFocusChanged right before returnvoid."""
    _s, mns, pq, bodies = parse_abc_methods(abc)
    mn_cls = encode_u30(pq["ExchangeTradeCard"])
    mn_set = encode_u30(pq["onSetData"])
    mn_foc = encode_u30(pq["onFocusChanged"])

    # Hook payloads (inserted directly before final 0x47 returnvoid so branches jumping to returnvoid also invoke hook)
    hook_set = b"\x60" + mn_cls + b"\xd0\xd1\x4f" + mn_set + b"\x02"
    hook_foc = b"\x60" + mn_cls + b"\xd0\x4f" + mn_foc + b"\x01"

    edits = []
    for label, mname, payload, min_stack in (
        ("KioskView.SetData (ExchangeTradeCard.onSetData hook)", "KioskView.SetData", hook_set, 4),
        ("KioskView.onKioskListPlayFocusSound (ExchangeTradeCard.onFocusChanged hook)", "KioskView.onKioskListPlayFocusSound", hook_foc, 3),
    ):
        info = bodies[mname]
        code = info["code"]
        assert code.endswith(b"\x47"), f"{label}: expected trailing returnvoid (0x47)"
        ops = decode_avm2_ops(code, mns)
        ins_pos = len(code) - 1  # right before final 0x47
        ins_len = len(payload)

        # No branch can cross ins_pos since ins_pos is the very last instruction (0x47); branches TO ins_pos stay at ins_pos!
        for bs, be, bop, bargs in ops:
            if bop in BRANCH_OPS:
                tgt = be + bargs[0]
                if tgt > ins_pos:
                    raise RuntimeError(f"{label}: branch at {bs} targets past returnvoid ({tgt})")

        new_code = code[:ins_pos] + payload + code[ins_pos:]
        repl_code = encode_u30(len(new_code)) + new_code
        edits.append((label, info["cl_start"], info["code_end"], repl_code))

        if info["max_stack"] < min_stack:
            edits.append((f"{mname} max_stack={min_stack}", info["ms_start"], info["ms_end"], encode_u30(min_stack)))

    edits.sort(key=lambda x: x[1], reverse=True)
    buf = bytearray(abc)
    for label, s, e, repl in edits:
        buf[s:e] = repl
        print(f"  Applied (hook): {label} (delta={len(repl) - (e - s):+d} B)")

    out = bytes(buf)
    _ps, p_mns, _pq, p_bodies = parse_abc_methods(out)
    for mname, min_stack, expected_fn in (
        ("KioskView.SetData", 4, "onSetData"),
        ("KioskView.onKioskListPlayFocusSound", 3, "onFocusChanged"),
    ):
        binfo = p_bodies[mname]
        assert binfo["max_stack"] >= min_stack, f"{mname} max_stack too low: {binfo['max_stack']}"
        mops = decode_avm2_ops(binfo["code"], p_mns)
        valid_starts = {s for s, _e, _op, _a in mops}
        for bs, be, bop, bargs in mops:
            if bop in BRANCH_OPS:
                tgt = be + bargs[0]
                assert tgt in valid_starts, f"Invalid branch target {tgt} from {bs} in {mname}!"
        assert any(op == 0x4F and a[0].endswith(expected_fn) for _, _, op, a in mops), \
            f"{mname} missing {expected_fn} hook call"
    return out


def compile_exchange_trade_card_abc() -> bytes:
    """Compile tools/as3/ExchangeTradeCard.hx via Haxe and return its raw DoABC bytecode."""
    if not AS3_SRC.exists():
        raise FileNotFoundError(f"Missing {AS3_SRC}")
    if not HAXE_EXE.exists():
        raise FileNotFoundError(f"Missing portable Haxe compiler at {HAXE_EXE}")
    CARD_SWF_OUT.parent.mkdir(parents=True, exist_ok=True)
    cmd = [
        str(HAXE_EXE),
        "-cp", str(AS3_SRC.parent),
        "-main", "ExchangeTradeCard",
        "-swf", str(CARD_SWF_OUT),
        "-swf-version", "11.1",
        "-D", "no-traces",
    ]
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode != 0:
        raise RuntimeError(f"Haxe compile failed:\n{res.stdout}\n{res.stderr}")
    raw = CARD_SWF_OUT.read_bytes()
    body = zlib.decompress(raw[8:]) if raw[:3] == b"CWS" else raw[8:]
    tags = parse_tags(body, swf_tags_offset(body))
    abcs = [td for tt, _, td in tags if tt == 82]
    if len(abcs) != 1:
        raise RuntimeError(f"Expected 1 DoABC tag in {CARD_SWF_OUT}, found {len(abcs)}")
    td = abcs[0]
    z = td.index(b"\x00", 4)
    abc_bytes = td[z + 1:]
    minor, major = struct.unpack_from("<HH", abc_bytes, 0)
    assert (minor, major) == (16, 46), f"Unexpected Haxe ABC version {major}.{minor}"
    _s, _m, _pq, hbodies = parse_abc_methods(abc_bytes)
    assert "ExchangeTradeCard [static].onSetData" in hbodies, "Missing ExchangeTradeCard.onSetData"
    assert "ExchangeTradeCard [static].onFocusChanged" in hbodies, "Missing ExchangeTradeCard.onFocusChanged"
    print(f"  Compiled ExchangeTradeCard.hx -> DoABC ({len(abc_bytes):,} B, ABC {major}.{minor}, {len(hbodies)} methods)")
    return abc_bytes


def load_exchange_thumbnails() -> list[bytes]:
    thumbs = []
    for i in range(THUMB_COUNT):
        p = ASSETS_EXCHANGE_DIR / f"g{i}.jpg"
        if not p.exists():
            raise FileNotFoundError(f"Missing studio thumbnail {p}")
        data = p.read_bytes()
        assert data[:2] == b"\xFF\xD8" and data[-2:] == b"\xFF\xD9", f"Invalid JPEG framing in {p}"
        thumbs.append(data)
    print(f"  Loaded {len(thumbs)} studio commodity thumbnails ({sum(len(x) for x in thumbs) / 1024:.1f} KB total)")
    return thumbs


def extend_symbol_class(td: bytes) -> bytes:
    """Append ExchangeThumb_0..19 bindings (CIDs 500..519) to existing SymbolClass tag."""
    cnt = struct.unpack_from("<H", td, 0)[0]
    out = bytearray()
    out.extend(struct.pack("<H", cnt + THUMB_COUNT))
    out.extend(td[2:])
    for i in range(THUMB_COUNT):
        out.extend(struct.pack("<H", THUMB_BASE_CID + i))
        out.extend(f"ExchangeThumb_{i}".encode("ascii") + b"\x00")
    print(f"  SymbolClass: extended {cnt} -> {cnt + THUMB_COUNT} symbols (added ExchangeThumb_0..{THUMB_COUNT - 1})")
    return bytes(out)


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
    # Only touch Frame 2 of Sprite 67/66 (LONG_ENTRY_CLASS) and Sprite 33/32.
    # Leave Frame 1 of Sprite 67/66 and ALL of Sprite 73/74 100% VANILLA!
    rules = {
        67: {  # KioskButtonListContainer_30 (Frame 1 = vanilla; Frame 2 = opt-in 2-col)
            2: {1: (1.0, 1.0, 0.0, 0.0)},
        },
        66: {  # KioskButtonList (Frame 1 = vanilla; Frame 2 = opt-in 2-col)
            2: {
                1: (0.725, 2.13, 0.0, 0.0),     # mask   -> 1053 x 714 px
                2: (3.24, 25.48, 10.0, 0.0),    # border -> 1043 x 714 px
            },
        },
        33: {  # KioskButtonListLongEntry (1,036 x 68 px buttons, opt-in only)
            1: {
                1: (3.4533, 0.739130, 0.0, 0.0),
                3: (1.4349, 0.906667, 0.0, 0.0),
                5: (1.4349, 0.906667, 0.0, 0.0),
                7: (1.4349, 0.906667, 0.0, 0.0),
                12: (1.0, 1.0, 26.0, 19.0),     # 26 px left padding, vertically centered
            },
        },
        32: {  # Label_mc (remove vanilla +37.6 px offset so padding is symmetrical)
            1: {
                1: (1.0, 1.0, 0.0, 0.0),
            },
        },
    }

    # Extra PlaceObject2 Move tags to insert right before ShowFrame on Frame 2
    frame2_moves = {
        66: (5, (1.0, 1.035, 0.0, 0.0)),  # Tall 714px scrollbar ONLY on Frame 2 (opt-in)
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


def parse_edittext_offsets(td: bytes):
    """Parse DefineEditText field offsets and values for safe surgical rewriting."""
    cid = struct.unpack_from("<H", td, 0)[0]
    br = BitReader(td, 2)
    br.skip_rect()
    rect_end = br.byte
    p = rect_end
    f1, f2 = td[p], td[p + 1]
    p += 2
    has_text = bool(f1 & 0x80)
    has_color = bool(f1 & 0x04)
    has_max = bool(f1 & 0x02)
    has_font = bool(f1 & 0x01)
    has_fc = bool(f2 & 0x80)
    has_layout = bool(f2 & 0x20)
    if has_font:
        p += 2
    if has_fc:
        p = td.index(b"\x00", p) + 1
    fh_off = None
    fh_val = None
    if has_font or has_fc:
        fh_off = p
        fh_val = struct.unpack_from("<H", td, p)[0]
        p += 2
    if has_color:
        p += 4
    if has_max:
        p += 2
    leading_off = None
    leading_val = None
    if has_layout:
        # align(1) + leftMargin(2) + rightMargin(2) + indent(2) + leading(2)
        leading_off = p + 7
        leading_val = struct.unpack_from("<h", td, leading_off)[0]
        p += 9
    p = td.index(b"\x00", p) + 1  # VariableName
    init_off = None
    init_end = None
    init_text = None
    if has_text:
        init_off = p
        init_end = td.index(b"\x00", p)
        init_text = td[init_off:init_end].decode("latin1")
    return {
        "cid": cid,
        "rect_end": rect_end,
        "fh_off": fh_off,
        "fh_val": fh_val,
        "leading_off": leading_off,
        "leading_val": leading_val,
        "init_off": init_off,
        "init_end": init_end,
        "init_text": init_text,
    }


def rewrite_edittext(td: bytes) -> bytes:
    """Tune font sizes, leading, and button row RECT for DefineEditText 31 and 34."""
    info = parse_edittext_offsets(td)
    cid = info["cid"]
    if cid == 31:
        new_rect = encode_rect(-2.0, 984.0, -2.0, 32.0)
        target_px = 25
        target_leading_twips = None
    elif cid == 34:
        new_rect = td[2:info["rect_end"]]
        target_px = 26
        target_leading_twips = 120  # 6.0 px leading
    else:
        raise RuntimeError(f"Unexpected DefineEditText cid={cid}")

    assert info["fh_off"] is not None, f"EditText {cid}: missing FontHeight field"
    assert info["init_text"] is not None and 'size="34"' in info["init_text"], \
        f"EditText {cid}: expected size=\"34\" in InitialText, got {info['init_text']!r}"

    rest = bytearray(td[info["rect_end"]:])
    base = info["rect_end"]
    struct.pack_into("<H", rest, info["fh_off"] - base, target_px * 20)
    if target_leading_twips is not None:
        assert info["leading_off"] is not None, f"EditText {cid}: missing Layout leading field"
        struct.pack_into("<h", rest, info["leading_off"] - base, target_leading_twips)

    new_init = info["init_text"].replace('size="34"', f'size="{target_px}"').encode("latin1")
    i0 = info["init_off"] - base
    i1 = info["init_end"] - base
    rest[i0:i1] = new_init

    rebuilt = td[:2] + new_rect + bytes(rest)
    v = parse_edittext_offsets(rebuilt)
    assert v["fh_val"] == target_px * 20, f"Verify failed: EditText {cid} FontHeight={v['fh_val']}"
    assert f'size="{target_px}"' in v["init_text"], f"Verify failed: EditText {cid} InitText={v['init_text']!r}"
    if target_leading_twips is not None:
        assert v["leading_val"] == target_leading_twips, f"Verify failed: EditText {cid} leading={v['leading_val']}"
    lead_note = f", leading={target_leading_twips / 20:.1f} px" if target_leading_twips is not None else ""
    rect_note = "RECT=986x34 px, " if cid == 31 else "RECT=dynamic, "
    print(f"  EditText {cid}: {rect_note}font={target_px} px{lead_note} (delta={len(rebuilt) - len(td):+d} B)")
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
    target_sprites = {67, 66, 33, 32}
    patched_sprites = set()
    target_ets = {31, 34}
    patched_ets = set()
    extended_sym = False

    print("Preparing Exchange Tactical Preview Card assets & DoABC:")
    card_abc = compile_exchange_trade_card_abc()
    thumbs = load_exchange_thumbnails()

    print("Applying dynamic DoABC patches:")
    for tt, is_long, td in tags:
        if tt == 82 and not patched_abc:
            # 1) Embed all 20 shaded 3D studio thumbnails (DefineBitsJPEG2, CID 500..519)
            for i, jpg in enumerate(thumbs):
                out.extend(encode_tag(21, struct.pack("<H", THUMB_BASE_CID + i) + jpg, force_long=True))
            # 2) Inject ExchangeTradeCard DoABC BEFORE KioskView DoABC so ExchangeTradeCard is defined first
            card_abc_hdr = struct.pack("<I", 1) + b"ExchangeTradeCard\x00"
            out.extend(encode_tag(82, card_abc_hdr + card_abc, force_long=True))
            # 3) Write patched KioskView DoABC
            z = td.index(b"\x00", 4)
            new_abc, _delta = patch_abc(td[z + 1:])
            out.extend(encode_tag(tt, td[:z + 1] + new_abc, force_long=True))
            patched_abc = True
        elif tt == 76 and not extended_sym:
            out.extend(encode_tag(tt, extend_symbol_class(td), force_long=True))
            extended_sym = True
        elif tt == 37:
            cid = struct.unpack_from("<H", td, 0)[0]
            if cid in target_ets:
                out.extend(encode_tag(tt, rewrite_edittext(td)))
                patched_ets.add(cid)
            else:
                out.extend(encode_tag(tt, td, force_long=is_long))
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
    assert extended_sym, "SymbolClass tag not extended!"
    assert patched_ets == target_ets, f"Missing EditTexts: {target_ets - patched_ets}"
    assert patched_sprites == target_sprites, f"Missing sprites: {target_sprites - patched_sprites}"

    patched_body = bytes(out)
    new_file_len = len(patched_body) + 8
    struct.pack_into("<I", header, 4, new_file_len)

    # Full outer SWF tag stream EOF verification + verify embedded JPEGs & both DoABC tags
    final_tags = parse_tags(patched_body, prefix_len)
    jpeg_cids = [struct.unpack_from("<H", td, 0)[0] for tt, _, td in final_tags if tt == 21]
    assert jpeg_cids == list(range(THUMB_BASE_CID, THUMB_BASE_CID + THUMB_COUNT)), f"Unexpected JPEG CIDs: {jpeg_cids}"
    abc_tags = [td for tt, _, td in final_tags if tt == 82]
    assert len(abc_tags) == 2, f"Expected 2 DoABC tags, found {len(abc_tags)}"
    print(f"Verified {len(final_tags)} outer SWF tags cleanly to EOF (2 DoABC, {len(jpeg_cids)} JPEGs); FileLength={new_file_len:,} bytes")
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
