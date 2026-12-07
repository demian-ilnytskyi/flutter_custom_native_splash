#!/usr/bin/env python3
"""Renders Android activity_splash.xml + resources into 0%, 50%, 100% PNGs and GIF."""

import math
import os
import re
import sys
import xml.etree.ElementTree as ET
from PIL import Image, ImageDraw, ImageFont, ImageFilter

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


def load_font(size_px, bold=False, weight=None, path=None):
    if path:
        try:
            return ImageFont.truetype(path, max(8, int(size_px)))
        except OSError:
            pass
    w = weight if weight is not None else (700 if bold else 400)
    try:
        f = ImageFont.truetype(ROBOTO, max(8, int(size_px)))
        f.set_variation_by_axes([w, 100, 0])
        return f
    except (OSError, AttributeError):
        return ImageFont.load_default()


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
    def __init__(self, project_root, flavor=None, theme="light"):
        self.theme = theme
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
        if not ref or not ref.startswith("@drawable/"):
            return None
        name = ref.split("/", 1)[1]
        for d in self.res_dirs:
            dirs = ["drawable", "drawable-nodpi", "drawable-xxxhdpi", "drawable-xxhdpi", "drawable-xhdpi", "drawable-hdpi", "drawable-mdpi"]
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
        return pos_rules, safe_ids


def parse_shape_xml(path):
    tree = ET.parse(path)
    root = tree.getroot()
    if root.tag == "shape":
        corners = root.find("corners")
        solid = root.find("solid")
        r = parse_dp(corners.attrib.get(ANDROID_NS + "radius")) if corners is not None else 0.0
        c = parse_hex_color(solid.attrib.get(ANDROID_NS + "color")) if solid is not None else None
        return {"kind": "shape", "radius": r, "color": c}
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


def measure_node(el, avail_w, avail_h, res):
    tag = el.tag
    if tag == "Space":
        w = parse_dp(attr(el, "layout_width", "0"))
        h = parse_dp(attr(el, "layout_height", "0"))
        return w, h
    if tag == "ImageView":
        w_raw = attr(el, "layout_width", "wrap_content")
        h_raw = attr(el, "layout_height", "wrap_content")
        w = avail_w if w_raw == "match_parent" else parse_dp(w_raw, 24)
        h = avail_h if h_raw == "match_parent" else parse_dp(h_raw, 24)
        return w, h
    if tag == "ProgressBar":
        h = parse_dp(attr(el, "layout_height", "6dp"), 6)
        return avail_w, h
    if tag == "TextView":
        text = attr(el, "text", "")
        size = parse_dp(attr(el, "textSize", "14sp"), 14)
        bold = "bold" in (attr(el, "textStyle", "") or "")
        font = load_font(size, weight=text_weight(el), path=text_font_path(el, res))
        lines = wrap_text(text, font, max(20, avail_w))
        line_h = parse_dp(attr(el, "lineHeight", ""), 0) or size * (sum(font.getmetrics()) / font.size)
        max_line_w = max((font.getlength(ln) for ln in lines), default=0)
        w = avail_w if attr(el, "layout_width") == "match_parent" else min(avail_w, max_line_w)
        return w, max(line_h, len(lines) * line_h)
    if tag in ("FrameLayout", "LinearLayout"):
        pl = parse_dp(attr(el, "paddingLeft", "0"))
        pr = parse_dp(attr(el, "paddingRight", "0"))
        pt = parse_dp(attr(el, "paddingTop", "0"))
        pb = parse_dp(attr(el, "paddingBottom", "0"))
        inner_w = max(0, avail_w - pl - pr)
        w_raw = attr(el, "layout_width", "wrap_content")
        h_raw = attr(el, "layout_height", "wrap_content")
        cw = avail_w if w_raw == "match_parent" else 0
        ch = 0
        if tag == "FrameLayout":
            for c in el:
                mw, mh = measure_node(c, inner_w, avail_h, res)
                cw = max(cw, mw + pl + pr)
                ch = max(ch, mh + pt + pb)
        else:
            orient = attr(el, "orientation", "horizontal")
            if orient == "vertical":
                for c in el:
                    if attr(c, "layout_weight"):
                        continue
                    mw, mh = measure_node(c, inner_w, avail_h, res)
                    cw = max(cw, mw + pl + pr)
                    ch += mh
                ch += pt + pb
            else:
                fixed_w = 0
                for c in el:
                    if attr(c, "layout_weight"):
                        continue
                    mw, _ = measure_node(c, inner_w, avail_h, res)
                    fixed_w += mw
                rem_w = max(0, inner_w - fixed_w)
                for c in el:
                    c_avail = rem_w if attr(c, "layout_weight") else inner_w
                    mw, mh = measure_node(c, c_avail, avail_h, res)
                    ch = max(ch, mh + pt + pb)
                cw = avail_w if w_raw == "match_parent" else fixed_w + pl + pr
        if h_raw == "match_parent":
            ch = avail_h
        if w_raw == "match_parent":
            cw = avail_w
        return cw, ch
    return 0, 0


def wrap_text(text, font, max_w):
    if not text:
        return [""]
    words = text.split(" ")
    lines = []
    cur = ""
    for w in words:
        cand = w if not cur else f"{cur} {w}"
        if font.getlength(cand) <= max_w * 1.06 + 4 or not cur:
            cur = cand
        else:
            lines.append(cur)
            cur = w
    if cur:
        lines.append(cur)
    return lines


def draw_node(el, x, y, w, h, canvas, draw, scale, res, pos_rules, safe_ids, percent, sys_top=44.0, sys_bottom=34.0):
    tag = el.tag
    vid = view_id(el)

    if vid and vid.startswith("splash_blur"):
        box = (max(0, int(x * scale)), max(0, int(y * scale)), min(canvas.width, int((x + w) * scale)), min(canvas.height, int((y + h) * scale)))
        bw, bh = box[2] - box[0], box[3] - box[1]
        if bw > 0 and bh > 0:
            rad = 38.0
            for child in el:
                cbg = attr(child, "background")
                if cbg:
                    cdp = res.find_drawable(cbg)
                    if cdp and cdp.endswith(".xml"):
                        csh = parse_shape_xml(cdp)
                        if csh and csh.get("radius"):
                            rad = csh["radius"]
                            break
            import math
            try:
                sig = float(attr(el, "tag", "16") or 16)
            except ValueError:
                sig = 16.0
            mg = int(sig * scale * 1.5)
            eb = (max(0, box[0] - mg), max(0, box[1] - mg), min(canvas.width, box[2] + mg), min(canvas.height, box[3] + mg))
            ew, eh = eb[2] - eb[0], eb[3] - eb[1]
            ext = canvas.crop(eb)
            for _ in range(2):
                ext = ext.resize((max(1, ext.width // 2), max(1, ext.height // 2)), Image.BOX)
            ext = ext.filter(ImageFilter.GaussianBlur(radius=sig * scale / 4.0))
            ext = ext.resize((ew, eh), Image.BILINEAR)
            crop = ext.crop((box[0] - eb[0], box[1] - eb[1], box[0] - eb[0] + bw, box[1] - eb[1] + bh))
            mask = Image.new("L", (bw, bh), 0)
            mr = min(rad, min(w, h) / 2) * scale
            ImageDraw.Draw(mask).rounded_rectangle([0, 0, bw, bh], radius=mr, fill=255)
            canvas.paste(crop, (box[0], box[1]), mask)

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
                if sh and sh.get("color"):
                    r = min(sh["radius"], min(w, h) / 2) * scale
                    ov = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
                    ImageDraw.Draw(ov).rounded_rectangle(
                        [x * scale, y * scale, (x + w) * scale, (y + h) * scale],
                        radius=r,
                        fill=sh["color"],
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
                ox = int(x * scale + (tw - rw) / 2)
                oy = int(y * scale + (th - rh) / 2)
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
                        sw = max(1, int(round(1.5 * sx_r)))
                        for sp in _parse_d(pd):
                            pts = [(px * sx_r, py * sy_r) for px, py in sp]
                            if len(pts) >= 2:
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
            [x * scale, y * scale, (x + w) * scale, (y + h) * scale],
            radius=rad,
            fill=bg_c,
        )
        fw = w * max(0.0, min(1.0, percent / 100.0))
        if fw > 0.5:
            draw.rounded_rectangle(
                [x * scale, y * scale, (x + fw) * scale, (y + h) * scale],
                radius=rad,
                fill=fill_c,
            )
        return

    if tag == "TextView":
        text = attr(el, "text", "")
        if vid == "splash_percent_text":
            text = f"{percent}%"
        size = parse_dp(attr(el, "textSize", "14sp"), 14)
        bold = "bold" in (attr(el, "textStyle", "") or "")
        col = parse_hex_color(attr(el, "textColor", "#111827")) or (17, 24, 39, 255)
        font = load_font(size * scale, weight=text_weight(el), path=text_font_path(el, res))
        lines = wrap_text(text, font, max(20, w * scale))
        grav = attr(el, "gravity", "start")
        cy = y * scale
        line_h = (parse_dp(attr(el, "lineHeight", ""), 0) or size * (sum(font.getmetrics()) / font.size)) * scale
        for ln in lines:
            lw = font.getlength(ln)
            lx = x * scale + ((w * scale - lw) / 2 if "center" in grav else 0)
            draw.text((lx, cy), ln, font=font, fill=col)
            cy += line_h
        return

    pl = parse_dp(attr(el, "paddingLeft", "0"))
    pr = parse_dp(attr(el, "paddingRight", "0"))
    pt = parse_dp(attr(el, "paddingTop", "0"))
    pb = parse_dp(attr(el, "paddingBottom", "0"))
    if vid in safe_ids:
        pt += sys_top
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
            mw, mh = measure_node(c, avail_cw, ih, res)
            cw = avail_cw if cw_raw == "match_parent" else min(avail_cw, mw)
            ch = ih if ch_raw == "match_parent" else mh
            cx = ix + ml
            cy = iy + mt
            if cid in pos_rules:
                parts = pos_rules[cid]
                if parts[1] == "rel":
                    cy = iy + ih * float(parts[2]) + float(parts[3])
                elif parts[1] == "top":
                    cy = iy + sys_top + float(parts[2])
                if parts[4] == "1":
                    cy = iy + ih - sys_bottom - float(parts[5]) - ch
            elif "bottom" in lg:
                cy = iy + ih - mb - ch
            elif lg == "center":
                cx = ix + (iw - cw) / 2
                cy = iy + (ih - ch) / 2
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
                mw, mh = measure_node(c, iw, ih, res)
                sizes.append((c, wt, mw, mh))
                if wt == 0:
                    fixed_h += mh
                total_w += wt
            rem_h = max(0, ih - fixed_h)
            total_ch = sum((rem_h * wt / total_w) if wt > 0 else mh for _, wt, _, mh in sizes)
            cy = iy
            if total_w == 0 and ("center_vertical" in grav or grav == "center"):
                cy = iy + max(0, (ih - total_ch) / 2)
            for c, wt, mw, mh in sizes:
                ch = (rem_h * wt / total_w) if wt > 0 else mh
                cw = iw if attr(c, "layout_width") == "match_parent" else min(iw, mw)
                cx = ix + ((iw - cw) / 2 if "center" in grav else 0)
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
                cy = iy + ((ih - ch) / 2 if "center_vertical" in grav else 0)
                draw_node(c, cx, cy, cw, ch, canvas, draw, scale, res, pos_rules, safe_ids, percent, sys_top, sys_bottom)
                cx += cw


def draw_demo_status_bar(draw, width_px, height_px, scale, theme):
    fg = (255, 255, 255, 230) if theme == "dark" else (31, 31, 31, 230)
    font = load_font(14 * scale, weight=500)
    draw.text((28 * scale, 16 * scale), "9:41", font=font, fill=fg)
    bx = width_px - 36 * scale
    by = 18 * scale
    draw.rectangle([bx, by, bx + 12 * scale, by + 18 * scale], fill=fg)
    pw = 108 * scale
    ph = 4 * scale
    px = (width_px - pw) / 2
    py = height_px - 10 * scale
    draw.rounded_rectangle([px, py, px + pw, py + ph], radius=ph / 2, fill=fg)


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
):
    res = AndroidResLoader(project_root, flavor=flavor, theme=theme)
    layout_path = res.find("layout/activity_splash.xml")
    if not layout_path:
        raise FileNotFoundError(f"activity_splash.xml not found for flavor={flavor}")
    pos_rules, safe_ids = res.load_metrics()
    root = ET.parse(layout_path).getroot()
    w = width_px / scale
    h = height_px / scale
    sys_top = 48.0 if h > 900 else 44.0
    sys_bottom = 24.0 if h > 900 else 34.0
    pcts = percents if percents is not None else list(range(0, 101, 5))
    os.makedirs(out_dir, exist_ok=True)
    for pct in pcts:
        img = Image.new("RGBA", (int(width_px), int(height_px)), (255, 255, 255, 255))
        draw = ImageDraw.Draw(img, "RGBA")
        draw_node(root, 0, 0, w, h, img, draw, scale, res, pos_rules, safe_ids, pct, sys_top, sys_bottom)
        if status_bar == "demo":
            draw_demo_status_bar(draw, width_px, height_px, scale, theme)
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
    )
