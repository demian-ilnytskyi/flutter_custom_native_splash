import struct

_CACHE = {}


def _u16(d, o):
    return struct.unpack_from(">H", d, o)[0]


def _i16(d, o):
    return struct.unpack_from(">h", d, o)[0]


def _u32(d, o):
    return struct.unpack_from(">I", d, o)[0]


def _tables(d):
    out = {}
    for i in range(_u16(d, 4)):
        o = 12 + i * 16
        out[d[o : o + 4].decode("latin1")] = _u32(d, o + 8)
    return out


def _cmap(d, off):
    best = None
    n = _u16(d, off + 2)
    for i in range(n):
        pid, eid, so = _u16(d, off + 4 + i * 8), _u16(d, off + 6 + i * 8), _u32(d, off + 8 + i * 8)
        fmt = _u16(d, off + so)
        if (pid, eid) in ((3, 10), (0, 4), (0, 6)) and fmt == 12:
            best = (off + so, 12)
        elif (pid, eid) in ((3, 1), (0, 3)) and fmt == 4 and best is None:
            best = (off + so, 4)
    if best is None:
        return {}
    o, fmt = best
    m = {}
    if fmt == 12:
        for g in range(_u32(d, o + 12)):
            s, e, gid = struct.unpack_from(">III", d, o + 16 + g * 12)
            for c in range(s, min(e, s + 70000) + 1):
                m[c] = gid + c - s
        return m
    segx2 = _u16(d, o + 6)
    seg = segx2 // 2
    ends = o + 14
    starts = ends + segx2 + 2
    deltas = starts + segx2
    ranges = deltas + segx2
    for i in range(seg):
        e, s = _u16(d, ends + i * 2), _u16(d, starts + i * 2)
        dl, ro = _i16(d, deltas + i * 2), _u16(d, ranges + i * 2)
        for c in range(s, e + 1):
            if c == 0xFFFF:
                continue
            if ro == 0:
                g = (c + dl) & 0xFFFF
            else:
                go = ranges + i * 2 + ro + (c - s) * 2
                g = _u16(d, go)
                if g:
                    g = (g + dl) & 0xFFFF
            if g:
                m[c] = g
    return m


def _coverage(d, o):
    fmt = _u16(d, o)
    cov = {}
    if fmt == 1:
        for i in range(_u16(d, o + 2)):
            cov[_u16(d, o + 4 + i * 2)] = i
    else:
        for r in range(_u16(d, o + 2)):
            s, e, si = struct.unpack_from(">HHH", d, o + 4 + r * 6)
            for g in range(s, e + 1):
                cov[g] = si + g - s
    return cov


def _classdef(d, o):
    fmt = _u16(d, o)
    cd = {}
    if fmt == 1:
        start = _u16(d, o + 2)
        for i in range(_u16(d, o + 4)):
            cd[start + i] = _u16(d, o + 6 + i * 2)
    else:
        for r in range(_u16(d, o + 2)):
            s, e, c = struct.unpack_from(">HHH", d, o + 4 + r * 6)
            for g in range(s, e + 1):
                cd[g] = c
    return cd


def _vsize(fmt):
    return 2 * bin(fmt & 0xFF).count("1")


def _xadv(d, o, fmt):
    if not fmt & 4:
        return 0
    skip = 2 * bin(fmt & 3).count("1")
    return _i16(d, o + skip)


def _pairpos(d, o):
    fmt = _u16(d, o)
    cov = _coverage(d, o + _u16(d, o + 2))
    vf1, vf2 = _u16(d, o + 4), _u16(d, o + 6)
    s1, s2 = _vsize(vf1), _vsize(vf2)
    if fmt == 1:
        sets = {}
        for i in range(_u16(d, o + 8)):
            po = o + _u16(d, o + 10 + i * 2)
            pairs = {}
            rec = 2 + s1 + s2
            for k in range(_u16(d, po)):
                ro = po + 2 + k * rec
                pairs[_u16(d, ro)] = _xadv(d, ro + 2, vf1)
            sets[i] = pairs
        return ("1", cov, sets)
    cd1 = _classdef(d, o + _u16(d, o + 8))
    cd2 = _classdef(d, o + _u16(d, o + 10))
    c1n, c2n = _u16(d, o + 12), _u16(d, o + 14)
    rec = s1 + s2
    base = o + 16
    tbl = {}
    for a in range(c1n):
        for b in range(c2n):
            v = _xadv(d, base + (a * c2n + b) * rec, vf1)
            if v:
                tbl[(a, b)] = v
    return ("2", cov, cd1, cd2, tbl)


def _kern_lookups(d, gpos):
    sl = gpos + _u16(d, gpos + 4)
    fl = gpos + _u16(d, gpos + 6)
    ll = gpos + _u16(d, gpos + 8)
    idx = set()
    for i in range(_u16(d, fl)):
        tag = d[fl + 2 + i * 6 : fl + 6 + i * 6]
        if tag == b"kern":
            fo = fl + _u16(d, fl + 6 + i * 6)
            for j in range(_u16(d, fo + 2)):
                idx.add(_u16(d, fo + 4 + j * 2))
    subs = []
    for li in sorted(idx):
        lo = ll + _u16(d, ll + 2 + li * 2)
        lt = _u16(d, lo)
        for k in range(_u16(d, lo + 4)):
            so = lo + _u16(d, lo + 6 + k * 2)
            if lt == 9:
                lt2, eo = _u16(d, so + 2), _u32(d, so + 4)
                if lt2 == 2:
                    subs.append(_pairpos(d, so + eo))
            elif lt == 2:
                subs.append(_pairpos(d, so))
    return subs


def load(fp):
    f = _CACHE.get(fp)
    if f is not None:
        return f
    d = open(fp, "rb").read()
    t = _tables(d)
    upm = _u16(d, t["head"] + 18)
    nh = _u16(d, t["hhea"] + 34)
    hm = t["hmtx"]
    adv = [_u16(d, hm + i * 4) for i in range(nh)]
    cmap = _cmap(d, t["cmap"])
    subs = _kern_lookups(d, t["GPOS"]) if "GPOS" in t else []
    f = (upm, adv, cmap, subs)
    _CACHE[fp] = f
    return f


def kern(subs, a, b):
    for sub in subs:
        if a not in sub[1]:
            continue
        if sub[0] == "1":
            v = sub[2].get(sub[1][a], {}).get(b)
            if v is not None:
                return v
        else:
            ca, cb = sub[2].get(a, 0), sub[3].get(b, 0)
            return sub[4].get((ca, cb), 0)
    return 0


def text_width(fp, size_px, text):
    upm, adv, cmap, subs = load(fp)
    gids = [cmap.get(ord(c), 0) for c in text]
    total = 0
    for i, g in enumerate(gids):
        total += adv[min(g, len(adv) - 1)]
        if i + 1 < len(gids):
            total += kern(subs, g, gids[i + 1])
    return total * size_px / upm
