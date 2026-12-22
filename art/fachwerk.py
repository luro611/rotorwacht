"""Altstadt 1.6: real half-timbered houses in the foreground (Sichtfachwerk after German old towns such as Quedlinburg,
Celle, Goslar or Wernigerode; own geometry, no photos): jettied upper floors on brackets, posts, sills, braces, windows with
shutters and flower boxes, tiled gables and eaves roofs, dormers, chimneys.

All geometry is built in metres (1 world unit = 1/16 m) as boxes merged per material and sits in front of the flat facade of
the ground mesh (negative y is towards the camera). Called by terrain.py for the look "town".
"""
import math, random
import bpy, bmesh
from mathutils import Matrix, Vector
from lib import *

U = 1 / 16.0
STREET = 100 * U          # 6.25 m
SHOP = 3.1                # stone ground floor of the shader


class Parts:
    """Boxes merged to one mesh per material."""
    def __init__(self):
        self.bm = {}
        self.mats = {}

    def use(self, key, material):
        if key not in self.bm:
            self.bm[key] = bmesh.new()
            self.mats[key] = material
        return self.bm[key]

    def box(self, key, material, c, size, rot_y=0.0, rot_x=0.0):
        bm = self.use(key, material)
        m = Matrix.Translation(Vector(c)) @ Matrix.Rotation(math.radians(rot_x), 4, "X") @ Matrix.Rotation(math.radians(rot_y), 4, "Y")
        m = m @ Matrix.Diagonal(Vector((size[0], size[1], size[2], 1.0)))
        bmesh.ops.create_cube(bm, size=1.0, matrix=m)

    def prism(self, key, material, pts, y_front, y_back):
        """Triangle/polygon in XZ (counter-clockwise seen from the camera), extruded from y_front to y_back."""
        bm = self.use(key, material)
        f = [bm.verts.new((x, y_front, z)) for x, z in pts]
        b = [bm.verts.new((x, y_back, z)) for x, z in pts]
        bm.faces.new(f[::-1]); bm.faces.new(b)
        n = len(pts)
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((f[i], f[j], b[j], b[i]))

    def finish(self):
        out = []
        for key, bm in self.bm.items():
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
            o = mesh_obj("fw_" + key, bm, [self.mats[key]])
            for p in o.data.polygons:
                p.use_smooth = False
            bv = o.modifiers.new("bevel", "BEVEL")
            bv.width = 0.012; bv.segments = 1; bv.limit_method = "ANGLE"
            out.append(o)
        return out


# ---- materials -----------------------------------------------------------------------------------------------------

def _principled(name, rough):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    for n in list(nt.nodes):
        if n.type != "OUTPUT_MATERIAL":
            nt.nodes.remove(n)
    out = [n for n in nt.nodes if n.type == "OUTPUT_MATERIAL"][0]
    bs = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bs.inputs["Roughness"].default_value = rough
    nt.links.new(bs.outputs["BSDF"], out.inputs["Surface"])
    return m, nt, bs


def _noise(nt, scale, detail=4.0, stretch=(1, 1, 1)):
    tc = nt.nodes.new("ShaderNodeTexCoord")
    mp = nt.nodes.new("ShaderNodeMapping")
    mp.inputs["Scale"].default_value = stretch
    nt.links.new(tc.outputs["Object"], mp.inputs["Vector"])
    n = nt.nodes.new("ShaderNodeTexNoise")
    n.inputs["Scale"].default_value = scale
    n.inputs["Detail"].default_value = detail
    nt.links.new(mp.outputs["Vector"], n.inputs["Vector"])
    return n.outputs["Fac"]


def _tinted(nt, fac, c_dark, c_light):
    r = nt.nodes.new("ShaderNodeValToRGB")
    r.color_ramp.elements[0].color = srgb(c_dark)
    r.color_ramp.elements[1].color = srgb(c_light)
    nt.links.new(fac, r.inputs["Fac"])
    return r.outputs["Color"]


def _bump(nt, bs, fac, strength):
    b = nt.nodes.new("ShaderNodeBump")
    b.inputs["Strength"].default_value = strength
    b.inputs["Distance"].default_value = 0.02
    nt.links.new(fac, b.inputs["Height"])
    nt.links.new(b.outputs["Normal"], bs.inputs["Normal"])


def plaster(name, c):
    """Lime plaster: soft blotches, fine grit."""
    m, nt, bs = _principled(name, 0.92)
    dark = ((c >> 16 & 255) * 0.86, (c >> 8 & 255) * 0.86, (c & 255) * 0.84)
    d = int(dark[0]) << 16 | int(dark[1]) << 8 | int(dark[2])
    nt.links.new(_tinted(nt, _noise(nt, 2.2, 5.0), d, c), bs.inputs["Base Color"])
    _bump(nt, bs, _noise(nt, 70.0, 3.0), 0.25)
    return m


def wood(name, c):
    """Weathered oak: long grain (stretched noise), cracks as bump."""
    m, nt, bs = _principled(name, 0.8)
    grain = _noise(nt, 14.0, 6.0, (3.0, 3.0, 0.5))
    dark = ((c >> 16 & 255) * 0.62, (c >> 8 & 255) * 0.62, (c & 255) * 0.62)
    d = int(dark[0]) << 16 | int(dark[1]) << 8 | int(dark[2])
    nt.links.new(_tinted(nt, grain, d, c), bs.inputs["Base Color"])
    _bump(nt, bs, _noise(nt, 40.0, 4.0, (4.0, 4.0, 0.7)), 0.6)
    return m


def tiles(name, c1, c2):
    """Clay roof tiles in courses with mortar lines and colour variation per tile."""
    m, nt, bs = _principled(name, 0.75)
    tc = nt.nodes.new("ShaderNodeTexCoord")
    br = nt.nodes.new("ShaderNodeTexBrick")
    br.inputs["Scale"].default_value = 1.0
    br.inputs["Brick Width"].default_value = 0.2
    br.inputs["Row Height"].default_value = 0.16
    br.inputs["Mortar Size"].default_value = 0.012
    br.inputs["Color1"].default_value = srgb(c1)
    br.inputs["Color2"].default_value = srgb(c2)
    br.inputs["Mortar"].default_value = srgb(0x2a1c16)
    br.offset = 0.5
    nt.links.new(tc.outputs["Object"], br.inputs["Vector"])
    nt.links.new(br.outputs["Color"], bs.inputs["Base Color"])
    _bump(nt, bs, br.outputs["Fac"], 0.8)
    return m


# ---- house ---------------------------------------------------------------------------------------------------------

HOUSE_PLASTER = [0xe8dcc2, 0xdcc9a4, 0xd9b99a, 0xe3dccb, 0xcfb58f, 0xe9cfa8, 0xd7a98a, 0xc7c9b2]
SHUTTER = [0x3f6a4c, 0x8a3b2e, 0x3d5c78, 0x5d4033, 0x6b7f55]


class Mats:
    def __init__(self):
        self.plaster = [plaster("fwp%d" % i, c) for i, c in enumerate(HOUSE_PLASTER)]
        self.oak = wood("fwoak", 0x4a3323)
        self.oak2 = wood("fwoak2", 0x5a3f2b)
        self.tile = tiles("fwtile", 0xb4573a, 0x8a3f2d)
        self.tile2 = tiles("fwtile2", 0xa04a34, 0x7a3a2c)
        self.slate = tiles("fwslate", 0x4b525a, 0x383e45)
        self.glass = mat("fwglass", 0x141d24, 0.45, spec=0.25)
        self.frame = mat("fwframe", 0xe9e2d2, 0.7)
        self.stone = mat("fwstone", 0x8c7f70, 0.95)
        self.brick = mat("fwbrick", 0x9a5a46, 0.9)
        self.cap = mat("fwcap", 0x4d4038, 0.9)
        self.leaf = mat("fwleaf", 0x4f7a3f, 0.85)
        self.flower = mat("fwflower", 0xc23a3a, 0.7)
        self.shut = [mat("fwsh%d" % i, c, 0.65) for i, c in enumerate(SHUTTER)]
        self.shut_dark = [mat("fwshd%d" % i, int(((c >> 16) * 0.7)) << 16 | int(((c >> 8 & 255) * 0.7)) << 8 | int((c & 255) * 0.7), 0.65)
                          for i, c in enumerate(SHUTTER)]


def timber_bay(P, M, x_l, x_r, zb, fh, yf, rng, shut_i, window=True):
    """One bay of a timbered floor between posts x_l..x_r: sill panel with St Andrew's cross, window, shutters."""
    w = x_r - x_l
    cx = (x_l + x_r) / 2
    yb = yf - 0.06
    # braces under the window: a cross over the sill panel
    sill_h = 0.95
    if w > 1.0:
        ang = math.degrees(math.atan2(sill_h - 0.2, w - 0.1))
        ln = math.hypot(sill_h - 0.2, w - 0.1)
        P.box("oak", M.oak, (cx, yb, zb + 0.1 + (sill_h - 0.2) / 2 + 0.1), (ln, 0.1, 0.13), rot_y=-ang)
        P.box("oak", M.oak, (cx, yb, zb + 0.1 + (sill_h - 0.2) / 2 + 0.1), (ln, 0.1, 0.13), rot_y=ang)
    if not window:
        return
    ww = min(0.95, w * 0.55)
    wz = zb + sill_h + 0.1
    wh = max(0.7, fh - sill_h - 0.55)
    # frame, glass, mullions
    P.box("frame", M.frame, (cx, yf + 0.05, wz + wh / 2), (ww + 0.1, 0.1, wh + 0.1))
    P.box("glass", M.glass, (cx, yf - 0.02, wz + wh / 2), (ww - 0.06, 0.06, wh - 0.06))
    P.box("frame", M.frame, (cx, yf - 0.07, wz + wh / 2), (0.04, 0.05, wh))
    P.box("frame", M.frame, (cx, yf - 0.07, wz + wh * 0.62), (ww, 0.05, 0.04))
    P.box("frame", M.frame, (cx, yf - 0.05, wz - 0.03), (ww + 0.2, 0.16, 0.06))      # sill
    # lintel beam over the window
    P.box("oak", M.oak, (cx, yb - 0.01, wz + wh + 0.12), (w + 0.02, 0.11, 0.17))
    # shutters (open, hinged beside the window) with slats
    if rng.random() < 0.8:
        sw = ww / 2 - 0.04
        for sgn in (-1, 1):
            sx = cx + sgn * (ww / 2 + 0.12 + sw / 2)
            if abs(sx - cx) + sw / 2 > w / 2 - 0.0:
                continue
            P.box("sh%d" % shut_i, M.shut[shut_i], (sx, yf - 0.04, wz + wh / 2), (sw, 0.04, wh + 0.04))
            for k in range(1, 6):
                P.box("shd%d" % shut_i, M.shut_dark[shut_i], (sx, yf - 0.07, wz + wh * k / 6), (sw - 0.04, 0.02, 0.015))
    # flower box
    if rng.random() < 0.45:
        P.box("oak2", M.oak2, (cx, yf - 0.16, wz - 0.08), (ww + 0.1, 0.17, 0.17))
        for k in range(5):
            P.box("flower", M.flower if k % 2 == 0 else M.leaf, (cx - ww / 2 + 0.08 + k * ww / 4.2, yf - 0.18, wz + 0.06), (0.15, 0.15, 0.16))


def build_house(P, M, x0, x1, top, rng, flat=False, pad=False, style=None):
    """One house from x0 to x1 (m), eave height `top` (m, = plateau top)."""
    w = x1 - x0
    zs = STREET + SHOP
    avail = top - zs
    n = max(1, round(avail / 3.2))
    fh = avail / n
    pi = rng.randrange(len(M.plaster))
    shut_i = rng.randrange(len(M.shut))
    jet = rng.choice((0.22, 0.3, 0.38))
    bay = w / max(2, round(w / rng.uniform(1.35, 1.7)))
    nb = max(2, round(w / bay))
    bay = w / nb
    cxm = (x0 + x1) / 2
    for k in range(n):
        zb = zs + k * fh
        yf = -jet * (k + 1)
        # wall slab with plaster in the panels
        P.box("pl%d" % pi, M.plaster[pi], (cxm, yf + 0.35, zb + fh / 2), (w - 0.02, 0.7, fh - 0.02))
        # jetty beam (Schwelle) and its brackets (Knaggen) under each floor
        P.box("oak", M.oak, (cxm, yf - 0.02, zb + 0.11), (w, 0.14, 0.24))
        P.box("oak", M.oak, (cxm, yf - 0.0, zb + fh - 0.1), (w, 0.12, 0.2))
        if True:
            under = -jet * k
            P.box("oak", M.oak, (cxm, (yf + under) / 2 - 0.05, zb - 0.07), (w, abs(yf - under) + 0.1, 0.18))
            for i in range(nb + 1):
                px = x0 + i * bay
                P.box("oak", M.oak, (px, (yf + under) / 2 - 0.06, zb - 0.28), (0.1, 0.1, 0.45), rot_x=0)
                P.box("oak", M.oak, (px, yf + 0.04 + (under - yf) * 0.2, zb - 0.22), (0.12, 0.1, 0.5), rot_y=0, rot_x=-30 if under > yf else 30)
        # posts
        for i in range(nb + 1):
            px = x0 + 0.08 + i * (w - 0.16) / nb
            P.box("oak", M.oak, (px, yf - 0.03, zb + fh / 2), (0.15, 0.13, fh - 0.04))
        # corner braces (Fußstreben)
        for i in range(nb + 1):
            px = x0 + 0.08 + i * (w - 0.16) / nb
            for sgn in (-1, 1):
                if (i == 0 and sgn < 0) or (i == nb and sgn > 0):
                    continue
                P.box("oak", M.oak, (px + sgn * 0.3, yf - 0.05, zb + fh - 0.5), (0.78, 0.1, 0.11), rot_y=sgn * 45)
        for i in range(nb):
            xl = x0 + 0.08 + i * (w - 0.16) / nb + 0.08
            xr = x0 + 0.08 + (i + 1) * (w - 0.16) / nb - 0.08
            timber_bay(P, M, xl, xr, zb, fh, yf, rng, shut_i)
    # --- roof ---
    ztop = top
    yfront = -jet * n
    if pad:
        # cornice for the landing roof: no roof, stone cornice and a low parapet
        P.box("stone", M.stone, (cxm, yfront - 0.12, ztop + 0.06), (w + 0.1, 0.5, 0.16))
        return
    kind = style or rng.choice(("gable", "gable", "eaves"))
    rise = min(2.3, w * 0.42)
    over = 0.45
    if kind == "gable":
        # gable triangle with its own timber, bargeboards, tiled roof behind
        P.prism("pl%d" % pi, M.plaster[pi], [(x0, ztop), (x1, ztop), (cxm, ztop + rise)], yfront + 0.0, yfront + 0.7)
        slope = math.degrees(math.atan2(rise, w / 2))
        ln = math.hypot(w / 2, rise)
        for sgn in (-1, 1):
            mx = cxm + sgn * w / 4
            mz = ztop + rise / 2
            P.box("oak", M.oak, (mx, yfront - 0.06, mz + 0.05), (ln + 0.5, 0.13, 0.19), rot_y=sgn * slope)
            # roof slab behind and over the barge
            P.box("tile", M.tile, (mx, yfront + 1.4, mz + 0.12), (ln + 0.6, 2.9, 0.12), rot_y=sgn * slope)
        P.box("oak", M.oak, (cxm, yfront - 0.03, ztop + 0.12), (w, 0.13, 0.2))
        P.box("oak", M.oak, (cxm, yfront - 0.03, ztop + rise * 0.45), (w * 0.55, 0.11, 0.14))
        P.box("oak", M.oak, (cxm, yfront - 0.03, ztop + rise * 0.4), (0.14, 0.11, rise * 0.75))
        for sgn in (-1, 1):
            P.box("oak", M.oak, (cxm + sgn * w * 0.18, yfront - 0.03, ztop + rise * 0.3), (0.12, 0.11, rise * 0.55), rot_y=sgn * 20)
        # attic window
        if rise > 1.2:
            P.box("frame", M.frame, (cxm, yfront - 0.03, ztop + rise * 0.28), (0.7, 0.1, 0.6))
            P.box("glass", M.glass, (cxm, yfront - 0.01, ztop + rise * 0.28), (0.58, 0.1, 0.48))
        # Giebelspitze with finial
        P.box("oak", M.oak, (cxm, yfront - 0.05, ztop + rise + 0.08), (0.1, 0.1, 0.34))
    else:
        # eaves towards the street: roof plane rising back, dormer and chimney
        pitch = 48
        run = 2.7
        rz = run * math.sin(math.radians(pitch))
        P.box("oak", M.oak, (cxm, yfront - over + 0.1, ztop + 0.04), (w + 0.3, 0.14, 0.2))
        P.box("tile2", M.tile2, (cxm, yfront - over + run / 2 * math.cos(math.radians(pitch)) + 0.05, ztop + rz / 2 + 0.06),
              (w + 0.4, run + 0.2, 0.14), rot_x=pitch)
        if w > 4.2 and rng.random() < 0.8:
            dx = cxm + rng.uniform(-0.5, 0.5)
            dy = yfront + 0.6
            P.box("pl%d" % pi, M.plaster[pi], (dx, dy, ztop + 0.85), (1.2, 0.9, 1.0))
            P.prism("tile", M.tile, [(dx - 0.72, ztop + 1.35), (dx + 0.72, ztop + 1.35), (dx, ztop + 2.0)], dy - 0.55, dy + 0.5)
            P.box("glass", M.glass, (dx, dy - 0.46, ztop + 0.85), (0.5, 0.05, 0.62))
            P.box("frame", M.frame, (dx, dy - 0.45, ztop + 0.85), (0.6, 0.04, 0.72))
        if rng.random() < 0.7:
            hx = x0 + w * rng.choice((0.2, 0.8))
            P.box("brick", M.brick, (hx, yfront + 1.5, ztop + 1.5), (0.8, 0.7, 2.6))
            P.box("cap", M.cap, (hx, yfront + 1.5, ztop + 2.85), (1.0, 0.9, 0.14))


def build_town(mission):
    """All houses of the Altstadt mission as merged meshes; returns the objects."""
    rng = random.Random(4242)
    P = Parts()
    M = Mats()
    t = mission["terrain"]
    pts = mission["rescuePoints"]
    i = 0
    while i < len(t) - 1:
        if t[i][1] == t[i + 1][1] and t[i][1] > 150:
            a, b, h = t[i][0], t[i + 1][0], t[i][1]
            top = h * U
            pad = any(p["x"] - p["width"] / 2 - 30 < b and p["x"] + p["width"] / 2 + 30 > a and p["top"] > 150 for p in pts)
            span = (b - a) * U
            if pad or span < 8.6:
                build_house(P, M, a * U + 0.04, b * U - 0.04, top, rng, pad=pad, style="gable")
            else:
                nh = max(2, round(span / 6.0))
                cuts = [a * U]
                for k in range(1, nh):
                    cuts.append(a * U + span * k / nh + rng.uniform(-0.5, 0.5))
                cuts.append(b * U)
                for k in range(nh):
                    build_house(P, M, cuts[k] + 0.04, cuts[k + 1] - 0.04, top, rng)
            i += 2
        else:
            i += 1
    return P.finish()
