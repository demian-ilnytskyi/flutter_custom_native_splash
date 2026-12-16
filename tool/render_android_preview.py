#!/usr/bin/env python3
"""Renders Android activity_splash.xml + resources into 0%, 50%, 100% PNGs and GIF."""

import math
import os
import re
import struct
import sys
import xml.etree.ElementTree as ET
from PIL import Image, ImageDraw, ImageFont, ImageFilter

import ttf_advance

ANDROID_NS = "{http://schemas.android.com/apk/res/android}"


def parse_hex_color(s):
    if not s or not s.startswith("#"):
        return None
    h = s[1:]
    if len(h) == 6:
        return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255)
    if len(h) == 8:
        a = int(h[0:2], 16)
        r = int(h[2:4], 16)
        g = int(h[4:6], 16)
        b = int(h[6:8], 16)
        return (r, g, b, a)
    return None


def parse_dp(s, default=0.0):
    if not s:
        return default
    m = re.match(r"^(-?[0-9.]+)\s*(dp|sp|px)?$", s.strip())
    return float(m.group(1)) if m else default


ROBOTO = os.path.join(os.path.dirname(os.path.abspath(__file__)), "fonts", "Roboto.ttf")
_HEAD_CACHE = {}


def font_head_metrics(path):
    fp = path or ROBOTO
    cached = _HEAD_CACHE.get(fp)
    if cached is not None:
        return cached
    try:
        data = open(fp, "rb").read()
        num_tables = struct.unpack(">H", data[4:6])[0]
        for i in range(num_tables):
            off = 12 + i * 16
            if data[off : off + 4] == b"head":
                t_off = struct.unpack(">I", data[off + 8 : off + 12])[0]
                upm = struct.unpack(">H", data[t_off + 18 : t_off + 20])[0] or 2048
                ymin, _, ymax = struct.unpack(">hhh", data[t_off + 38 : t_off + 44])
                res = (upm, ymin / upm, ymax / upm)
                _HEAD_CACHE[fp] = res
                return res
    except OSError:
        pass
    res = (2048, -0.27, 1.06)
    _HEAD_CACHE[fp] = res
    return res


_STATIC_ROBOTO = {400: "Roboto-Regular.ttf", 500: "Roboto-Medium.ttf", 700: "Roboto-Bold.ttf"}


def resolve_font_file(weight=None, bold=False, path=None):
    if path and os.path.exists(path):
        return path
    w = weight if weight is not None else (700 if bold else 400)
    name = _STATIC_ROBOTO.get(w)
    if name:
        sp = os.path.join(os.path.dirname(ROBOTO), name)
        if os.path.exists(sp):
            return sp
    return ROBOTO


def load_font(size_px, bold=False, weight=None, path=None):
    fp = resolve_font_file(weight, bold, path)
    try:
        f = ImageFont.truetype(fp, max(8, int(size_px)))
        if fp == ROBOTO:
            f.set_variation_by_axes([weight if weight is not None else (700 if bold else 400), 100, 0])
        return f
    except (OSError, AttributeError):
        return ImageFont.load_default()


_HHEA_CACHE = {}


def font_hhea(fp):
    c = _HHEA_CACHE.get(fp)
    if c is not None:
        return c
    res = (2048, 0.93, -0.24)
    try:
        data = open(fp, "rb").read()
        for i in range(struct.unpack(">H", data[4:6])[0]):
            off = 12 + i * 16
            if data[off : off + 4] == b"hhea":
                t = struct.unpack(">I", data[off + 8 : off + 12])[0]
                asc, desc = struct.unpack(">hh", data[t + 4 : t + 8])
                upm = font_head_metrics(fp)[0]
                res = (upm, asc / upm, desc / upm)
    except OSError:
        pass
    _HHEA_CACHE[fp] = res
    return res


def android_font_metrics(fp, size_px):
    _, ymin_r, ymax_r = font_head_metrics(fp)
    _, asc_r, desc_r = font_hhea(fp)
    top = math.floor(-ymax_r * size_px)
    ascent = round(-asc_r * size_px)
    descent = round(-desc_r * size_px)
    bottom = math.ceil(-ymin_r * size_px)
    return top, ascent, descent, bottom


_PIL_CACHE = {}


def _pil_font(fp, size_px, weight):
    key = (fp, int(size_px), weight if fp == ROBOTO else None)
    f = _PIL_CACHE.get(key)
    if f is None:
        f = ImageFont.truetype(fp, max(1, int(size_px)))
        if fp == ROBOTO:
            f.set_variation_by_axes([weight if weight is not None else 400, 100, 0])
        _PIL_CACHE[key] = f
    return f


def glyph_positions(fp, size_px, text, weight=None, ls_px=0.0):
    upm, adv, cmap, subs = ttf_advance.load(fp)
    xs = []
    x = 0
    prev = None
    for ch in text:
        g = cmap.get(ord(ch), 0)
        if prev is not None:
            x += ttf_advance.kern(subs, prev, g) * size_px / upm
        xs.append(x)
        x += adv[min(g, len(adv) - 1)] * size_px / upm + ls_px
        prev = g
    return xs, x


def text_advance(fp, size_px, text, weight=None, ls_px=0.0):
    return glyph_positions(fp, size_px, text, weight, ls_px)[1]


def letter_spacing_px(el, scale):
    tag = el.attrib.get(ANDROID_NS + "tag", "")
    if tag.startswith("sc|"):
        for e in tag[3:].split(";"):
            parts = e.split(":")
            if len(parts) == 3 and parts[0] == "ls":
                return float(parts[2]) * scale
    return 0.0


def android_line_metrics(el, fp, size_px, scale):
    top, ascent, descent, bottom = android_font_metrics(fp, size_px)
    if attr(el, "includeFontPadding", "true") == "false":
        top, bottom = ascent, descent
    natural = bottom - top
    lh = parse_dp(attr(el, "lineHeight", ""), 0)
    want = int(lh * scale + 0.5) if lh else natural
    if want < natural:
        e = want - natural
        half = -((-e) // 2)
        return -top + half, want, 0
    return -top, want, want - natural


def text_font_path(el, res):
    ref = attr(el, "fontFamily", "") or ""
    if ref.startswith("@font/"):
        name = ref.split("/", 1)[1]
        for d in res.res_dirs:
            for ext in (".otf", ".ttf"):
                fp = os.path.join(d, "font", name + ext)
                if os.path.exists(fp):
                    return fp
    return None


def text_weight(el):
    if "bold" in (attr(el, "textStyle", "") or ""):
        return 700
    if "medium" in (attr(el, "fontFamily", "") or ""):
        return 500
    return 400


class AndroidResLoader:
    def __init__(self, project_root, flavor=None, theme="light", scale=3.0):
        self.theme = theme
        self.scale = scale
        self.res_dirs = []
        if flavor:
            f_dir = os.path.join(project_root, f"android/app/src/{flavor}/res")
            if os.path.isdir(f_dir):
                self.res_dirs.append(f_dir)
        m_dir = os.path.join(project_root, "android/app/src/main/res")
        if os.path.isdir(m_dir):
            self.res_dirs.append(m_dir)

    def find(self, rel_path):
        if self.theme == "dark" and "/" in rel_path:
            folder, rest = rel_path.split("/", 1)
            night_rel = f"{folder}-night/{rest}"
            for d in self.res_dirs:
                p = os.path.join(d, night_rel)
                if os.path.exists(p):
                    return p
        for d in self.res_dirs:
            p = os.path.join(d, rel_path)
            if os.path.exists(p):
                return p
        return None

    def find_drawable(self, ref):
        if not ref or (not ref.startswith("@drawable/") and not ref.startswith("@mipmap/")):
            return None
        prefix, name = ref.split("/", 1)
        kind = prefix[1:]  # "drawable" or "mipmap"
        if self.scale >= 3.5:
            buckets = ["xxxhdpi", "xxhdpi", "xhdpi", "hdpi", "mdpi"]
        elif self.scale >= 2.5:
            buckets = ["xxhdpi", "xxxhdpi", "xhdpi", "hdpi", "mdpi"]
        elif self.scale >= 1.75:
            buckets = ["xhdpi", "xxhdpi", "xxxhdpi", "hdpi", "mdpi"]
        elif self.scale >= 1.25:
            buckets = ["hdpi", "xhdpi", "xxhdpi", "xxxhdpi", "mdpi"]
        else:
            buckets = ["mdpi", "hdpi", "xhdpi", "xxhdpi", "xxxhdpi"]
        dirs = [kind, f"{kind}-nodpi"] + [f"{kind}-{b}" for b in buckets]
        for d in self.res_dirs:
            for sub in dirs:
                dd = os.path.join(d, sub)
                if not os.path.isdir(dd):
                    continue
                for ext in (".png", ".jpg", ".jpeg", ".webp", ".xml"):
                    p = os.path.join(dd, name + ext)
                    if os.path.exists(p):
                        return p
        return None

    def load_metrics(self):
        path = self.find("values/splash_metrics.xml")
        pos_rules = {}
        safe_ids = set()
        if not path:
            return pos_rules, safe_ids
        tree = ET.parse(path)
        for arr in tree.getroot().findall("string-array"):
            name = arr.attrib.get("name")
            items = [it.text.strip() for it in arr.findall("item") if it.text]
            if name == "splash_pos_rules":
                for rule in items:
                    parts = rule.split("|")
                    if len(parts) >= 6:
                        pos_rules[parts[0]] = parts
            elif name == "splash_safe_ids":
                safe_ids.update(items)
            elif name == "splash_screenutil" and len(items) >= 2:
                self.screenutil = (float(items[0]), float(items[1]))
        return pos_rules, safe_ids


def screenutil_factor(kind, sw, sh):
    if kind == "w":
        return sw
    if kind == "h":
        return sh
    if kind in (None, "-"):
        return 1.0
    return min(sw, sh)


def apply_screenutil(root, pos_rules, screenutil, w_dp, h_dp):
    if not screenutil:
        return
    sw = w_dp / screenutil[0]
    sh = h_dp / screenutil[1]
    for el in root.iter():
        tag = el.attrib.get(ANDROID_NS + "tag", "")
        if not tag.startswith("sc|"):
            continue
        entries = [e.split(":") for e in tag[3:].split(";") if e]
        fs_dp = None
        for key, kind, base in entries:
            base = float(base)
            val = base * screenutil_factor(kind, sw, sh)
            if key == "fs":
                el.attrib[ANDROID_NS + "textSize"] = f"{val}sp"
                fs_dp = sp_to_dp(val)
            elif key == "lm" and fs_dp is not None:
                el.attrib[ANDROID_NS + "lineHeight"] = f"{fs_dp * base}sp"
            elif key == "w":
                el.attrib[ANDROID_NS + "layout_width"] = f"{val}dp"
            elif key == "h":
                el.attrib[ANDROID_NS + "layout_height"] = f"{val}dp"
            elif key in ("ml", "mt", "mr", "mb"):
                name = {"ml": "Left", "mt": "Top", "mr": "Right", "mb": "Bottom"}[key]
                el.attrib[ANDROID_NS + "layout_margin" + name] = f"{val}dp"
            elif key in ("pl", "pt", "pr", "pb"):
                name = {"pl": "Left", "pt": "Top", "pr": "Right", "pb": "Bottom"}[key]
                el.attrib[ANDROID_NS + "padding" + name] = f"{val}dp"
    for parts in pos_rules.values():
        if len(parts) < 8:
            continue
        if parts[1] == "rel":
            parts[3] = str(float(parts[3]) * screenutil_factor(parts[6], sw, sh))
        elif parts[1] == "top":
            parts[2] = str(float(parts[2]) * screenutil_factor(parts[6], sw, sh))
        parts[5] = str(float(parts[5]) * screenutil_factor(parts[7], sw, sh))


def parse_shape_xml(path):
    tree = ET.parse(path)
    root = tree.getroot()
    if root.tag == "shape":
        corners = root.find("corners")
        solid = root.find("solid")
        stroke = root.find("stroke")
        r = parse_dp(corners.attrib.get(ANDROID_NS + "radius")) if corners is not None else 0.0
        c = parse_hex_color(solid.attrib.get(ANDROID_NS + "color")) if solid is not None else None
        sw = parse_dp(stroke.attrib.get(ANDROID_NS + "width")) if stroke is not None else 0.0
        sc = parse_hex_color(stroke.attrib.get(ANDROID_NS + "color")) if stroke is not None else None
        return {"kind": "shape", "radius": r, "color": c, "stroke_width": sw, "stroke_color": sc}
    if root.tag == "layer-list":
        bg = fill = None
        r = 100.0
        for item in root.findall("item"):
            iid = item.attrib.get(ANDROID_NS + "id", "")
            sh = item.find("shape")
            if sh is None:
                clip = item.find("clip")
                if clip is not None:
                    sh = clip.find("shape")
            if sh is None:
                continue
            solid = sh.find("solid")
            corners = sh.find("corners")
            col = parse_hex_color(solid.attrib.get(ANDROID_NS + "color")) if solid is not None else None
            if corners is not None:
                r = parse_dp(corners.attrib.get(ANDROID_NS + "radius"), r)
            if "background" in iid:
                bg = col
            elif "progress" in iid:
                fill = col
        return {"kind": "progress", "bg": bg, "fill": fill, "radius": r}
    if root.tag == "vector":
        return {"kind": "vector"}
    return None


def attr(el, name, default=None):
    return el.attrib.get(ANDROID_NS + name, el.attrib.get(name, default))


def view_id(el):
    raw = attr(el, "id", "")
    if "/" in raw:
        return raw.split("/", 1)[1]
    return raw


def snap_px(v, sc):
    return math.floor(v * sc + 0.5) / sc


def floor_px(v, sc):
    return math.floor(v * sc + 1e-6) / sc


def measure_node(el, avail_w, avail_h, res, parent_wrap_h=False):
    sc = getattr(res, "scale", 3.0) or 3.0
    w, h = _measure_node(el, avail_w, avail_h, res, parent_wrap_h)
    return snap_px(w, sc), snap_px(h, sc)


def _measure_node(el, avail_w, avail_h, res, parent_wrap_h=False):
    tag = el.tag
    if tag == "Space":
        w = parse_dp(attr(el, "layout_width", "0"))
        h = parse_dp(attr(el, "layout_height", "0"))
        return w, h
    if tag == "ImageView":
        w_raw = attr(el, "layout_width", "wrap_content")
        h_raw = attr(el, "layout_height", "wrap_content")
        w = avail_w if w_raw == "match_parent" else parse_dp(w_raw, 24)
        h = 0 if (h_raw == "match_parent" and parent_wrap_h) else (avail_h if h_raw == "match_parent" else parse_dp(h_raw, 24))
        return w, h
    if tag == "ProgressBar":
        h = parse_dp(attr(el, "layout_height", "6dp"), 6)
        return avail_w, h
    if tag == "TextView":
        text = attr(el, "text", "")
        size = sp_to_dp(parse_dp(attr(el, "textSize", "14sp"), 14))
        sc = getattr(res, "scale", 3.0) or 3.0
        wt = text_weight(el)
        fp = resolve_font_file(wt, path=text_font_path(el, res))
        lines = wrap_text(text, fp, size * sc, max(1, avail_w * sc), wt, letter_spacing_px(el, sc))
        _, line_h, trim = android_line_metrics(el, fp, size * sc, sc)
        max_line_w = max((text_advance(fp, size * sc, ln, wt, letter_spacing_px(el, sc)) for ln in lines), default=0)
        w = avail_w if attr(el, "layout_width") == "match_parent" else min(avail_w, math.ceil(max_line_w) / sc)
        return w, (len(lines) * line_h - trim) / sc
    if tag in ("FrameLayout", "LinearLayout"):
        pl = parse_dp(attr(el, "paddingLeft", "0"))
        pr = parse_dp(attr(el, "paddingRight", "0"))
        pt = parse_dp(attr(el, "paddingTop", "0"))
        pb = parse_dp(attr(el, "paddingBottom", "0"))
        if view_id(el) in getattr(res, "safe_ids", ()):
            pt += getattr(res, "sys_top", 44.0)
            if attr(el, "layout_height", "wrap_content") == "match_parent":
                pb += getattr(res, "sys_bottom", 34.0)
        inner_w = max(0, avail_w - pl - pr)
        w_raw = attr(el, "layout_width", "wrap_content")
        h_raw = attr(el, "layout_height", "wrap_content")
        cw = avail_w if w_raw == "match_parent" else 0
        ch = 0
        child_wrap_h = (h_raw == "wrap_content") or parent_wrap_h
        if tag == "FrameLayout":
            for c in el:
                mw, mh = measure_node(c, inner_w, avail_h, res, child_wrap_h)
                cw = max(cw, mw + pl + pr)
                ch = max(ch, mh + pt + pb)
        else:
            orient = attr(el, "orientation", "horizontal")
            if orient == "vertical":
                for c in el:
                    if attr(c, "layout_weight") and not child_wrap_h:
                        continue
                    mw, mh = measure_node(c, inner_w, avail_h, res, child_wrap_h)
                    cw = max(cw, mw + pl + pr)
                    ch += mh
                ch += pt + pb
            else:
                fixed_w = 0
                for c in el:
                    if attr(c, "layout_weight"):
                        continue
                    mw, _ = measure_node(c, inner_w, avail_h, res, child_wrap_h)
                    fixed_w += mw
                rem_w = max(0, inner_w - fixed_w)
                for c in el:
                    c_avail = rem_w if attr(c, "layout_weight") else inner_w
                    mw, mh = measure_node(c, c_avail, avail_h, res, child_wrap_h)
                    ch = max(ch, mh + pt + pb)
                cw = avail_w if w_raw == "match_parent" else fixed_w + pl + pr
        if h_raw == "match_parent" and not parent_wrap_h:
            ch = avail_h
        if w_raw == "match_parent":
            cw = avail_w
        return cw, ch
    return 0, 0


def wrap_text(text, fp, size_px, max_w, weight=None, ls_px=0.0):
    if not text:
        return [""]
    words = text.split(" ")
    lines = []
    cur = ""
    for w in words:
        cand = w if not cur else f"{cur} {w}"
        if text_advance(fp, size_px, cand, weight, ls_px) <= max_w or not cur:
            cur = cand
        else:
            lines.append(cur)
            cur = w
    if cur:
        lines.append(cur)
    return lines


def _box_pass(src, w, h, r, horizontal):
    out = [None] * (w * h)
    d = 2 * r + 1
    lines = h if horizontal else w
    length = w if horizontal else h
    for l in range(lines):
        def idx(k):
            c = min(max(k, 0), length - 1)
            return l * w + c if horizontal else c * w + l
        sr = sg = sb = 0
        for k in range(-r, r + 1):
            px = src[idx(k)]
            sr += px[0]; sg += px[1]; sb += px[2]
        for k in range(length):
            out[idx(k)] = (sr // d, sg // d, sb // d)
            a = src[idx(k + r + 1)]
            b = src[idx(k - r)]
            sr += a[0] - b[0]; sg += a[1] - b[1]; sb += a[2] - b[2]
    return out


def _android_gaussian(im, sigma):
    w, h = im.size
    a = list(im.convert("RGB").getdata())
    n = 3
    w_ideal = math.sqrt(12.0 * sigma * sigma / n + 1.0)
    wl = int(math.floor(w_ideal))
    if wl % 2 == 0:
        wl -= 1
    wu = wl + 2
    m_ideal = (12.0 * sigma * sigma - n * wl * wl - 4.0 * n * wl - 3.0 * n) / (-4.0 * wl - 4.0)
    m = int(round(m_ideal))
    for i in range(n):
        r = ((wl if i < m else wu) - 1) // 2
        b = _box_pass(a, w, h, r, True)
        a = _box_pass(b, w, h, r, False)
    out = Image.new("RGB", (w, h))
    out.putdata(a)
    return out


def android_runtime_blur(canvas, x, y, w, h, scale, sigma_dp, radius_dp):
    cw, ch = canvas.size
    left = max(0, min(int(round(x * scale)), cw - 1))
    top = max(0, min(int(round(y * scale)), ch - 1))
    crop_w = min(int(round(w * scale)), cw - left)
    crop_h = min(int(round(h * scale)), ch - top)
    if crop_w <= 0 or crop_h <= 0:
        return
    margin = int(sigma_dp * scale * 1.5)
    e_left = max(0, left - margin)
    e_top = max(0, top - margin)
    e_right = min(cw, left + crop_w + margin)
    e_bottom = min(ch, top + crop_h + margin)
    ew, eh = e_right - e_left, e_bottom - e_top
    cropped = canvas.crop((e_left, e_top, e_right, e_bottom)).convert("RGB")
    small = cropped
    for _ in range(3):
        small = small.resize(
            (max(1, small.width // 2), max(1, small.height // 2)),
            Image.Resampling.BILINEAR,
        )
    blurred_small = _android_gaussian(small, sigma_dp * scale / 8.0)
    full = blurred_small.resize((ew, eh), Image.Resampling.BILINEAR)
    blurred = full.crop((left - e_left, top - e_top, left - e_left + crop_w, top - e_top + crop_h))
    ss = 4
    mask = Image.new("L", (crop_w * ss, crop_h * ss), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, crop_w * ss - 1, crop_h * ss - 1], radius=radius_dp * scale * ss, fill=255
    )
    mask = mask.resize((crop_w, crop_h), Image.Resampling.LANCZOS)
    blurred = blurred.point(lambda v: min(255, v + 4))
    canvas.paste(blurred.convert("RGBA"), (left, top), mask)


def draw_node(el, x, y, w, h, canvas, draw, scale, res, pos_rules, safe_ids, percent, sys_top=44.0, sys_bottom=34.0):
    tag = el.tag
    vid = view_id(el)

    if vid.startswith("splash_blur_"):
        try:
            sigma_dp = float(attr(el, "tag", "16"))
        except ValueError:
            sigma_dp = 16.0
        radius_dp = 38.0
        for child in el:
            m = re.search(r"cr:[a-z]:([0-9.]+)", attr(child, "tag", "") or "")
            if m:
                radius_dp = float(m.group(1))
                break
        android_runtime_blur(canvas, x, y, w, h, scale, sigma_dp, radius_dp)

    bg_attr = attr(el, "background")
    if bg_attr:
        col = parse_hex_color(bg_attr)
        if col:
            draw.rectangle(
                [x * scale, y * scale, (x + w) * scale, (y + h) * scale],
                fill=col,
            )
        else:
            dp = res.find_drawable(bg_attr)
            if dp and dp.endswith(".xml"):
                sh = parse_shape_xml(dp)
                if sh and (sh.get("color") or sh.get("stroke_color")):
                    r = min(sh["radius"], min(w, h) / 2) * scale
                    ov = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
                    sw = max(1, int(round((sh.get("stroke_width") or 0) * scale))) if sh.get("stroke_color") else 0
                    ImageDraw.Draw(ov).rounded_rectangle(
                        [x * scale, y * scale, (x + w) * scale, (y + h) * scale],
                        radius=r,
                        fill=sh.get("color"),
                        outline=sh.get("stroke_color"),
                        width=sw,
                    )
                    canvas.alpha_composite(ov)

    if tag == "ImageView":
        src = attr(el, "src")
        if src and src.endswith("_blur"):
            src = src[: -len("_blur")]
        dp = res.find_drawable(src)
        if dp and not dp.endswith(".xml"):
            im = Image.open(dp).convert("RGBA")
            scale_type = attr(el, "scaleType", "fitCenter")
            tw, th = max(1, int(w * scale)), max(1, int(h * scale))
            if scale_type == "centerCrop":
                ratio = max(tw / im.width, th / im.height)
                rw, rh = int(im.width * ratio), int(im.height * ratio)
                im = im.resize((rw, rh), Image.Resampling.BILINEAR)
                cx = (rw - tw) // 2
                cy = (rh - th) // 2
                im = im.crop((cx, cy, cx + tw, cy + th))
                canvas.alpha_composite(im, (int(x * scale), int(y * scale)))
            else:
                ratio = min(tw / im.width, th / im.height)
                rw, rh = max(1, int(im.width * ratio)), max(1, int(im.height * ratio))
                im = im.resize((rw, rh), Image.Resampling.BILINEAR)
                ox = round(x * scale + (tw - rw) / 2)
                oy = round(y * scale + (th - rh) / 2)
                canvas.alpha_composite(im, (ox, oy))
        elif dp and dp.endswith(".xml"):
            tw, th = max(1, int(w * scale)), max(1, int(h * scale))
            im = globals().setdefault("_vec_cache", {}).get((dp, tw, th))
            if im is None:
                def _parse_d(d):
                    toks = re.findall(r"[MLHVCZmlhvcz]|-?[0-9]*\.?[0-9]+", d)
                    subs, cur, cx, cy, sx, sy, i, cmd = [], [], 0.0, 0.0, 0.0, 0.0, 0, ""
                    def num():
                        nonlocal i
                        v = float(toks[i]); i += 1; return v
                    while i < len(toks):
                        if toks[i].isalpha():
                            cmd = toks[i]; i += 1
                            if cmd in ("Z", "z"):
                                if cur: cur.append((sx, sy)); subs.append(cur); cur = []
                                cx, cy = sx, sy
                            continue
                        if cmd in ("M", "m"):
                            if cur: subs.append(cur)
                            nx, ny = num(), num()
                            if cmd == "m": nx += cx; ny += cy
                            cx, cy, sx, sy = nx, ny, nx, ny
                            cur = [(cx, cy)]
                            cmd = "L" if cmd == "M" else "l"
                        elif cmd in ("L", "l"):
                            nx, ny = num(), num()
                            if cmd == "l": nx += cx; ny += cy
                            cx, cy = nx, ny; cur.append((cx, cy))
                        elif cmd in ("H", "h"):
                            cx = num() + (cx if cmd == "h" else 0); cur.append((cx, cy))
                        elif cmd in ("V", "v"):
                            cy = num() + (cy if cmd == "v" else 0); cur.append((cx, cy))
                        elif cmd in ("C", "c"):
                            x1, y1, x2, y2, x3, y3 = num(), num(), num(), num(), num(), num()
                            if cmd == "c": x1 += cx; y1 += cy; x2 += cx; y2 += cy; x3 += cx; y3 += cy
                            p0 = (cx, cy)
                            for s_i in range(1, 17):
                                t = s_i / 16.0; mt = 1.0 - t
                                cur.append((
                                    mt**3*p0[0] + 3*mt**2*t*x1 + 3*mt*t**2*x2 + t**3*x3,
                                    mt**3*p0[1] + 3*mt**2*t*y1 + 3*mt*t**2*y2 + t**3*y3,
                                ))
                            cx, cy = x3, y3
                        else:
                            i += 1
                    if cur: subs.append(cur)
                    return subs
                try:
                    vroot = ET.parse(dp).getroot()
                    vw = float(attr(vroot, "viewportWidth", "24"))
                    vh = float(attr(vroot, "viewportHeight", "24"))
                    sx_r, sy_r = tw / vw, th / vh
                    im = Image.new("RGBA", (tw, th), (0, 0, 0, 0))
                    sd = ImageDraw.Draw(im)
                    for pel in vroot.findall("path"):
                        pd = attr(pel, "pathData")
                        if not pd:
                            continue
                        fill_c = parse_hex_color(attr(pel, "fillColor", ""))
                        sw = max(1, int(round(1.5 * sx_r)))
                        for sp in _parse_d(pd):
                            pts = [(px * sx_r, py * sy_r) for px, py in sp]
                            if fill_c and fill_c[3] > 0 and len(pts) >= 3:
                                sd.polygon(pts, fill=fill_c)
                            elif len(pts) >= 2:
                                sd.line(pts, fill=(0, 0, 0, 255), width=sw, joint="curve")
                    globals()["_vec_cache"][(dp, tw, th)] = im
                except Exception:
                    im = None
            if im is not None:
                canvas.alpha_composite(im, (int(x * scale), int(y * scale)))
            else:
                cx = (x + w / 2) * scale
                cy = (y + h / 2) * scale
                r = min(w, h) * 0.3 * scale
                draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(20, 20, 20, 255))
        return

    if tag == "ProgressBar":
        dp = res.find_drawable(attr(el, "progressDrawable"))
        sh = parse_shape_xml(dp) if dp and dp.endswith(".xml") else None
        bg_c = (sh and sh.get("bg")) or (210, 220, 235, 255)
        fill_c = (sh and sh.get("fill")) or (80, 120, 180, 255)
        rad = min((sh and sh.get("radius")) or 100, h / 2) * scale
        draw.rounded_rectangle(
            [x * scale, y * scale, (x + w) * scale - 1, (y + h) * scale - 1],
            radius=rad,
            fill=bg_c,
        )
        fw = w * max(0.0, min(1.0, percent / 100.0))
        if fw > 0.5:
            draw.rounded_rectangle(
                [x * scale, y * scale, (x + fw) * scale - 1, (y + h) * scale - 1],
                radius=rad,
                fill=fill_c,
            )
        if "slider" in (attr(el, "tag") or ""):
            tr = 10 * scale
            tx = (x + fw) * scale
            ty = (y + h / 2) * scale
            draw.ellipse([tx - tr, ty - tr, tx + tr, ty + tr], fill=fill_c)
        return

    if tag == "TextView":
        text = attr(el, "text", "")
        if vid == "splash_percent_text":
            text = f"{percent}%"
        size = sp_to_dp(parse_dp(attr(el, "textSize", "14sp"), 14))
        bold = "bold" in (attr(el, "textStyle", "") or "")
        col = parse_hex_color(attr(el, "textColor", "#111827")) or (17, 24, 39, 255)
        wt = text_weight(el)
        fp = resolve_font_file(wt, path=text_font_path(el, res))
        font = load_font(size * scale, weight=wt, path=fp)
        lines = wrap_text(text, fp, size * scale, max(1, w * scale), wt, letter_spacing_px(el, scale))
        grav = attr(el, "gravity", "start")
        base_off, line_h, _ = android_line_metrics(el, fp, size * scale, scale)
        base = y * scale + base_off
        for ln in lines:
            lw = text_advance(fp, size * scale, ln, wt, letter_spacing_px(el, scale))
            center_x = "center" in grav or vid == "splash_percent_text"
            lx = x * scale + ((w * scale - lw) / 2 if center_x else 0)
            xs, _ = glyph_positions(fp, size * scale, ln, wt, letter_spacing_px(el, scale))
            for ch, gx in zip(ln, xs):
                draw.text((lx + gx, round(base)), ch, font=font, fill=col, anchor="ls")
            base += line_h
        return

    pl = parse_dp(attr(el, "paddingLeft", "0"))
    pr = parse_dp(attr(el, "paddingRight", "0"))
    pt = parse_dp(attr(el, "paddingTop", "0"))
    pb = parse_dp(attr(el, "paddingBottom", "0"))
    if vid in safe_ids:
        pt += sys_top
        if attr(el, "layout_height", "wrap_content") == "match_parent":
            pb += sys_bottom
    ix, iy, iw, ih = x + pl, y + pt, max(0, w - pl - pr), max(0, h - pt - pb)

    if tag == "FrameLayout":
        for c in el:
            cid = view_id(c)
            lg = attr(c, "layout_gravity", "")
            ml = parse_dp(attr(c, "layout_marginLeft", "0"))
            mr = parse_dp(attr(c, "layout_marginRight", "0"))
            mt = parse_dp(attr(c, "layout_marginTop", "0"))
            mb = parse_dp(attr(c, "layout_marginBottom", "0"))
            cw_raw = attr(c, "layout_width", "wrap_content")
            ch_raw = attr(c, "layout_height", "wrap_content")
            avail_cw = max(0, iw - ml - mr)
            mw, mh = measure_node(c, avail_cw, ih, res, attr(el, "layout_height", "wrap_content") == "wrap_content")
            cw = avail_cw if cw_raw == "match_parent" else min(avail_cw, mw)
            ch = ih if ch_raw == "match_parent" else mh
            cx = ix + ml
            cy = iy + mt
            if cid in pos_rules:
                parts = pos_rules[cid]
                if parts[1] == "rel":
                    cy = iy + floor_px(ih * float(parts[2]) + float(parts[3]), scale)
                elif parts[1] == "top":
                    cy = iy + floor_px(sys_top + float(parts[2]), scale)
                if parts[4] == "1":
                    cy = iy + floor_px(ih - sys_bottom - float(parts[5]) - ch, scale)
            elif "bottom" in lg:
                cy = iy + ih - mb - ch
            elif lg == "center":
                cx = ix + floor_px((iw - cw) / 2, scale)
                cy = iy + floor_px((ih - ch) / 2, scale)
            draw_node(c, cx, cy, cw, ch, canvas, draw, scale, res, pos_rules, safe_ids, percent, sys_top, sys_bottom)
        return

    if tag == "LinearLayout":
        orient = attr(el, "orientation", "horizontal")
        grav = attr(el, "gravity", "")
        if orient == "vertical":
            fixed_h = 0
            total_w = 0
            sizes = []
            for c in el:
                wt = float(attr(c, "layout_weight", "0") or 0)
                mw, mh = measure_node(c, iw, ih, res, attr(el, "layout_height", "wrap_content") == "wrap_content")
                sizes.append((c, wt, mw, mh))
                if wt == 0:
                    fixed_h += mh
                total_w += wt
            rem_h = max(0, ih - fixed_h)
            total_ch = sum((rem_h * wt / total_w) if wt > 0 else mh for _, wt, _, mh in sizes)
            cy = iy
            if total_w == 0 and ("center_vertical" in grav or grav == "center"):
                cy = iy + floor_px(max(0, (ih - total_ch) / 2), scale)
            for c, wt, mw, mh in sizes:
                ch = floor_px(rem_h * wt / total_w, scale) if wt > 0 else mh
                cw = iw if attr(c, "layout_width") == "match_parent" else min(iw, mw)
                cx = ix + (floor_px((iw - cw) / 2, scale) if (grav == "center" or "center_horizontal" in grav) else 0)
                draw_node(c, cx, cy, cw, ch, canvas, draw, scale, res, pos_rules, safe_ids, percent, sys_top, sys_bottom)
                cy += ch
        else:
            fixed_w = 0
            total_wt = 0
            sizes = []
            for c in el:
                wt = float(attr(c, "layout_weight", "0") or 0)
                if wt > 0:
                    total_wt += wt
                    sizes.append((c, wt, 0, 0))
                else:
                    mw, mh = measure_node(c, iw, ih, res)
                    fixed_w += mw
                    sizes.append((c, 0, mw, mh))
            rem_w = max(0, iw - fixed_w)
            cx = ix
            for c, wt, mw, mh in sizes:
                if wt > 0:
                    cw = rem_w * wt / total_wt
                    _, mh = measure_node(c, cw, ih, res)
                    ch = mh
                else:
                    cw, ch = mw, mh
                cy = iy + (floor_px((ih - ch) / 2, scale) if "center_vertical" in grav else 0)
                draw_node(c, cx, cy, cw, ch, canvas, draw, scale, res, pos_rules, safe_ids, percent, sys_top, sys_bottom)
                cx += cw


def draw_demo_status_bar(draw, width_px, height_px, scale, theme, canvas=None, status_px=None):
    u = scale / 3.0
    dy = 0.0 if status_px is None else status_px / 2.0 - 75.5 * u
    clock = "9:41" if status_px is None else "09:41"
    base = (0, 0, 0)
    fg = base + (153,)
    font = load_font(14 * scale, weight=400)
    draw.text((84 * u, 51 * u + dy), clock, font=font, fill=fg)
    if canvas is not None:
        mask = Image.new("L", canvas.size, 0)
        m = ImageDraw.Draw(mask)
        R = lambda r: width_px - r * u
        cx, cy = R(148), 92 * u + dy
        rad = 37 * u
        m.pieslice([cx - rad, cy - rad, cx + rad, cy + rad], 230, 310, fill=255)
        m.rectangle([R(137), 66 * u + dy, R(122), 95 * u + dy], fill=0)
        m.rectangle([R(133), 71 * u + dy, R(128.5), 86.5 * u + dy], fill=255)
        m.rectangle([R(133), 89 * u + dy, R(128.5), 92.5 * u + dy], fill=255)
        m.rounded_rectangle([R(107), 59.5 * u + dy, R(85), 93.5 * u + dy], radius=3 * u, fill=255)
        m.rectangle([R(101), 55 * u + dy, R(91), 60 * u + dy], fill=255)
        mask = mask.point(lambda v: v * 153 // 255)
        canvas.paste(Image.new("RGBA", canvas.size, base + (255,)), (0, 0), mask)
    pw = 108 * scale
    ph = 4 * scale
    px = (width_px - pw) / 2
    py = height_px - 14 * scale
    is_dark_bot = False
    if canvas is not None:
        sr, sg, sb, _ = canvas.getpixel((int(width_px / 2), min(canvas.height - 1, int(py))))
        is_dark_bot = (0.299 * sr + 0.587 * sg + 0.114 * sb) < 128
    pill_fg = (240, 240, 245, 255) if is_dark_bot else (102, 102, 102, 255)
    draw.rounded_rectangle([px, py, px + pw, py + ph], radius=ph / 2, fill=pill_fg)


FONT_SCALE = 1.0

_FONT_SCALE_TABLES = {
    1.15: (
        (8, 10, 12, 14, 18, 20, 24, 30, 100),
        (9.2, 11.5, 13.8, 16.4, 19.8, 21.8, 25.2, 30, 100),
    ),
}


def sp_to_dp(sp, font_scale=None):
    fs = FONT_SCALE if font_scale is None else font_scale
    if fs == 1.0:
        return sp
    table = _FONT_SCALE_TABLES.get(round(fs, 2))
    if table is None:
        return sp * fs
    src, dst = table
    if sp <= src[0]:
        return sp * dst[0] / src[0]
    for i in range(1, len(src)):
        if sp <= src[i]:
            t = (sp - src[i - 1]) / (src[i] - src[i - 1])
            return dst[i - 1] + t * (dst[i] - dst[i - 1])
    return sp * fs


def render_android(
    project_root,
    flavor,
    out_dir,
    width_px=786,
    height_px=1704,
    scale=2.0,
    theme="light",
    status_bar="none",
    percents=None,
    status_px=None,
    nav_px=None,
    font_scale=1.0,
):
    global FONT_SCALE
    FONT_SCALE = font_scale
    res = AndroidResLoader(project_root, flavor=flavor, theme=theme, scale=scale)
    layout_path = res.find("layout/activity_splash.xml")
    if not layout_path:
        raise FileNotFoundError(f"activity_splash.xml not found for flavor={flavor}")
    res.screenutil = None
    pos_rules, safe_ids = res.load_metrics()
    root = ET.parse(layout_path).getroot()
    w = width_px / scale
    h = height_px / scale
    apply_screenutil(root, pos_rules, res.screenutil, w, h)
    if status_px is not None:
        sys_top = status_px / scale
    else:
        sys_top = 151.0 / 3.0 if h > 900 else 44.0
    if nav_px is not None:
        sys_bottom = nav_px / scale
    else:
        sys_bottom = 24.0 if h > 900 else 34.0
    res.safe_ids = safe_ids
    res.sys_top = sys_top
    res.sys_bottom = sys_bottom
    pcts = percents if percents is not None else list(range(0, 101, 5))
    os.makedirs(out_dir, exist_ok=True)
    for pct in pcts:
        img = Image.new("RGBA", (int(width_px), int(height_px)), (255, 255, 255, 255))
        draw = ImageDraw.Draw(img, "RGBA")
        draw_node(root, 0, 0, w, h, img, draw, scale, res, pos_rules, safe_ids, pct, sys_top, sys_bottom)
        if status_bar == "demo":
            draw_demo_status_bar(draw, width_px, height_px, scale, theme, canvas=img, status_px=status_px)
        out_png = os.path.join(out_dir, f"android_native_{pct}.png")
        img.save(out_png)
    print(f"Rendered Android previews in {out_dir}")


if __name__ == "__main__":
    pos = []
    width_px = 786
    height_px = 1704
    scale = 2.0
    theme = "light"
    status_bar = "none"
    percents = None
    status_px = None
    nav_px = None
    font_scale = 1.0
    for a in sys.argv[1:]:
        if a.startswith("--width-px="):
            width_px = int(a.split("=", 1)[1])
        elif a.startswith("--height-px="):
            height_px = int(a.split("=", 1)[1])
        elif a.startswith("--scale="):
            scale = float(a.split("=", 1)[1])
        elif a.startswith("--theme="):
            theme = a.split("=", 1)[1]
        elif a.startswith("--status-bar="):
            status_bar = a.split("=", 1)[1]
        elif a.startswith("--status-px="):
            status_px = int(a.split("=", 1)[1])
        elif a.startswith("--font-scale="):
            font_scale = float(a.split("=", 1)[1])
        elif a.startswith("--nav-px="):
            nav_px = int(a.split("=", 1)[1])
        elif a.startswith("--percents="):
            percents = [int(x) for x in a.split("=", 1)[1].split(",") if x]
        else:
            pos.append(a)
    if len(pos) < 3:
        print("Usage: render_android_preview.py <project_root> <flavor> <out_dir> [--width-px=...] [--height-px=...] [--scale=...] [--theme=light|dark] [--status-bar=demo|none] [--percents=0,25,50,100]")
        sys.exit(1)
    render_android(
        pos[0],
        pos[1] or None,
        pos[2],
        width_px=width_px,
        height_px=height_px,
        scale=scale,
        theme=theme,
        status_bar=status_bar,
        percents=percents,
        status_px=status_px,
        nav_px=nav_px,
        font_scale=font_scale,
    )
