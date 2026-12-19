"""Passages: mountain and rock above a tunnel, the tunnel's inside and portals, bridge decks and piers,
shutter parts and signal lamps.

Scale: 1 world unit = 1/16 m, rendered at 2 px per unit (like the pads). Straight-on view with a low sun so the relief reads.
Outputs in Renders/passages/:
  mass-<mission>-<passage>.png      the solid: tunnel x0-24..x1+24, roof..ceiling+12; bridge deck x0-16..x1+16, 40 units
  pier-<mission>-<passage>.png      the support at both ends of a bridge (44 units wide, roof+40 high)
  flank-<mission>-<passage>.png     the mountain behind a tunnel (x0-300..x1+300, floor-140..ceiling+40), behind the terrain
  interior-<mission>-<passage>.png  the lit back wall of a tunnel (x0..x1, floor..roof)
  jamb-<mission>-<passage>.png      portal frame at a tunnel end (26 units wide, floor..roof)
  narrow-<mission>-floor/roof.png (60 x 130 units, cut to size at the free edge)
  shutter-door/bar/post/housing.png, signal-green/amber/red.png, beacon.png

Usage: blender -b -P art/passages.py [-- --preview] [--masses] [--parts] [--bridges] [--only=<mission>]
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from mathutils import noise
from terrain import gh_fn

U = 1 / 16.0
S = 2
DIR = os.path.join(OUT, "passages")


def M(name, col, rough=0.7, **kw):
    return mat(name, col, rough=rough, **kw)


def textured(name, c1, c2, scale=6.0, stretch=(1, 1, 1), bump=0.6, rough=0.9, detail=8.0, strata=0.0):
    """Principled material with noise-driven colour and bump (rock, concrete)."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    p = nt.nodes["Principled BSDF"]
    p.inputs["Roughness"].default_value = rough
    tc = nt.nodes.new("ShaderNodeTexCoord")
    mp = nt.nodes.new("ShaderNodeMapping")
    mp.inputs["Scale"].default_value = stretch
    nz = nt.nodes.new("ShaderNodeTexNoise")
    nz.inputs["Scale"].default_value = scale
    nz.inputs["Detail"].default_value = detail
    nz.inputs["Roughness"].default_value = 0.62
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].color = srgb(c1)
    ramp.color_ramp.elements[1].color = srgb(c2)
    bp = nt.nodes.new("ShaderNodeBump")
    bp.inputs["Strength"].default_value = bump
    bp.inputs["Distance"].default_value = 0.25
    nt.links.new(tc.outputs["Object"], mp.inputs["Vector"])
    nt.links.new(mp.outputs["Vector"], nz.inputs["Vector"])
    fac = nz.outputs["Fac"]
    if strata:
        wv = nt.nodes.new("ShaderNodeTexWave")
        wv.wave_type = "BANDS"
        wv.bands_direction = "Z"
        wv.inputs["Scale"].default_value = 1.4
        wv.inputs["Distortion"].default_value = 6.0
        wv.inputs["Detail"].default_value = 3.0
        nt.links.new(mp.outputs["Vector"], wv.inputs["Vector"])
        mx = nt.nodes.new("ShaderNodeMix")
        mx.data_type = "FLOAT"
        mx.inputs[0].default_value = strata
        nt.links.new(nz.outputs["Fac"], mx.inputs[2])
        nt.links.new(wv.outputs["Fac"], mx.inputs[3])
        fac = mx.outputs[0]
    nt.links.new(fac, ramp.inputs["Fac"])
    nt.links.new(fac, bp.inputs["Height"])
    nt.links.new(ramp.outputs["Color"], p.inputs["Base Color"])
    nt.links.new(bp.outputs["Normal"], p.inputs["Normal"])
    return m


def slab(name, c, size, mt, bevel=0.02):
    return prim("cube", name, c, size, mats=[mt], bevel=bevel)


def shoot(path, w_u, h_u, build, samples=32, scale=S, key_rot=(74, 0, -50), key_energy=4.0, fill=1.2, sky=1.1):
    """Straight-on render of `build()`; the content spans x -w/2..w/2 and z 0..h (metres), camera looks along +y."""
    reset()
    build()
    W, H = int(w_u * scale), int(h_u * scale)
    setup_render(W, H, samples=samples)
    world(strength=sky)
    cam = ortho_camera(width=w_u * U)
    sun("key", key_energy, key_rot, color=(1.0, 0.95, 0.86))
    sun("fill", fill, (80, 0, 150), color=(0.8, 0.88, 1.0))
    target = Vector((0, 0, h_u * U / 2))
    cam.location = target + Vector((0, -60, 0))
    aim(cam, target)
    render(path)
    print("passage", os.path.basename(path), W, H)


# ---------------------------------------------------------------- tunnels

# rock (dark, light), cover on ledges, cover amount, concrete, haze colour of the mountain behind
ROCKS = {
    "vulkan": dict(rock=(0x2e2421, 0x7d6455), cover=0x9a918a, amount=0.35, conc=0x6d5a4e, haze=0x6a4c40, style="cave"),
    "gebirge": dict(rock=(0x464b52, 0x9c9a94), cover=0xf2f6fa, amount=0.8, conc=0xb4b1a9, haze=0xa9bccd, style="gallery"),
    "tunnel": dict(rock=(0x3a3a3c, 0x8a8478), cover=0x7c8a56, amount=0.45, conc=0xa39e92, haze=0x9aa8ae, style="vault"),
    "pass": dict(rock=(0x434a55, 0x8b929c), cover=0xeef3f8, amount=1.0, conc=0x9ca1a8, haze=0xb4c1cf, style="vault"),
}

def smoothstep(a, b, x):
    t = min(1.0, max(0.0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


def relief(x, z, seed):
    """depth of the rock face towards the camera in metres: buttresses, blocks and broken ledges"""
    wx = noise.noise((x * 0.13 + seed, z * 0.13, 0.5)) * 2.8
    wz = noise.fractal((x * 0.2, z * 0.2, seed + 3.3), 0.6, 2.0, 3) * 2.4
    big = noise.fractal(((x + wx) * 0.14 + seed, (z + wz) * 0.09, 2.1), 0.7, 2.0, 4)
    rib = 1 - abs(noise.noise(((x + wx) * 0.34 + seed, (z + wz) * 0.11, 5.3)))
    block = noise.voronoi(((x + wx) * 0.34, (z + wz) * 0.46, seed))
    edge = block[0][1] - block[0][0]
    face = noise.cell((block[1][0][0] * 7.1, block[1][0][1] * 5.3, block[1][0][2] + seed))
    zz = (z + wz * 1.5 + x * 0.07) / 3.9
    f = zz - math.floor(zz)
    mask = smoothstep(-0.05, 0.35, noise.noise((x * 0.17 + seed * 2, math.floor(zz) * 4.3, 0.2)))
    ledge = smoothstep(0.0, 0.7, f) * (1 - smoothstep(0.84, 1.0, f)) * mask
    small = noise.fractal((x * 0.85, z * 1.1, seed), 0.55, 2.2, 5)
    return big * 1.5 + rib * rib * 1.2 + min(edge, 0.6) * 0.9 + face * 0.35 + ledge * 1.1 + small * 0.42


def rock_material(name, pal, bump=1.0, haze=0.0):
    """rock colour from noise, lighter cover (snow, ash) from the point attribute `cover`, optional haze"""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    p = nt.nodes["Principled BSDF"]
    p.inputs["Roughness"].default_value = 0.93
    tc = nt.nodes.new("ShaderNodeTexCoord")

    def nz(scale, detail, stretch=(1, 1, 1)):
        mp = nt.nodes.new("ShaderNodeMapping")
        mp.inputs["Scale"].default_value = stretch
        n = nt.nodes.new("ShaderNodeTexNoise")
        n.inputs["Scale"].default_value = scale
        n.inputs["Detail"].default_value = detail
        n.inputs["Roughness"].default_value = 0.65
        nt.links.new(tc.outputs["Object"], mp.inputs["Vector"])
        nt.links.new(mp.outputs["Vector"], n.inputs["Vector"])
        return n.outputs["Fac"]

    def mixc(fac, a, b):
        mx = nt.nodes.new("ShaderNodeMix"); mx.data_type = "RGBA"
        if isinstance(fac, float): mx.inputs[0].default_value = fac
        else: nt.links.new(fac, mx.inputs[0])
        for sock, v in ((mx.inputs[6], a), (mx.inputs[7], b)):
            if isinstance(v, tuple): sock.default_value = v
            else: nt.links.new(v, sock)
        return mx.outputs[2]

    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].position = 0.36
    ramp.color_ramp.elements[0].color = srgb(pal["rock"][0])
    ramp.color_ramp.elements[1].position = 0.68
    ramp.color_ramp.elements[1].color = srgb(pal["rock"][1])
    strata = nz(0.5, 6.0, (0.35, 0.35, 2.6))
    nt.links.new(strata, ramp.inputs["Fac"])
    col = ramp.outputs["Color"]
    at = nt.nodes.new("ShaderNodeAttribute"); at.attribute_name = "cover"
    col = mixc(at.outputs["Fac"], col, srgb(pal["cover"]))
    if haze:
        col = mixc(float(haze), col, srgb(pal["haze"]))
    nt.links.new(col, p.inputs["Base Color"])
    bp = nt.nodes.new("ShaderNodeBump")
    bp.inputs["Strength"].default_value = bump
    bp.inputs["Distance"].default_value = 0.3
    nt.links.new(nz(2.4, 9.0, (1, 1, 1.8)), bp.inputs["Height"])
    nt.links.new(bp.outputs["Normal"], p.inputs["Normal"])
    return m


def grid_mesh(name, columns, material, cover_of):
    """columns: list of columns of (x, y, z); builds quads and the attribute `cover` from the slope of the surface"""
    bm = bmesh.new()
    verts = [[bm.verts.new(p) for p in col] for col in columns]
    for a, b in zip(verts, verts[1:]):
        for k in range(len(a) - 1):
            bm.faces.new((a[k], b[k], b[k + 1], a[k + 1]))
    bm.normal_update()
    bm.verts.index_update()
    cov = [0.0] * len(bm.verts)
    for col in verts:
        for v in col:
            cov[v.index] = cover_of(v.co, v.normal)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    at = me.attributes.new(name="cover", type="FLOAT", domain="POINT")
    at.data.foreach_set("value", cov)
    me.materials.append(material)
    o = bpy.data.objects.new(name, me)
    link(o)
    return o


def cover_fn(pal, seed):
    def f(co, n):
        up = n.z + noise.noise((co.x * 0.7, co.z * 0.9, seed)) * 0.22
        patch = noise.fractal((co.x * 0.12, co.z * 0.12, seed + 4), 0.6, 2.0, 3)
        return min(1.0, max(0.0, smoothstep(0.34, 0.62, up) * pal["amount"] + max(0.0, patch) * 0.12 * pal["amount"]))
    return f


def tunnel_mass(w_u, h_u, pal, seed):
    """cliff above the roof with a ragged outline and the concrete portal band at the bottom"""
    w, h = w_u * U, h_u * U
    half = w / 2 - 24 * U                   # the passage itself ends here
    nx, nz = int(w / 0.16), int(h / 0.14)

    def edge(z, side):
        n = noise.fractal((z * 0.22, side * 7.0 + seed, 0.4), 0.7, 2.0, 5)
        step = noise.noise((math.floor(z / 2.7) * 5.1, side * 3.0, seed))
        base = half + 7 * U + (n * 11 + step * 9) * U
        low = smoothstep(2.5, 6.0, z)       # flush with the portal at the bottom
        return (half + 6 * U) * (1 - low) + min(half + 24 * U, max(half - 8 * U, base)) * low

    cols = []
    for i in range(nx + 1):
        u = i / nx * 2 - 1
        col = []
        for k in range(nz + 1):
            z = h * k / nz
            x = u * edge(z, 1 if u > 0 else -1)
            rim = smoothstep(0.86, 1.0, abs(u))
            y = 1.6 - relief(x, z, seed) * (1 - 0.7 * rim) + rim * rim * 2.2
            col.append((x, y, z))
        cols.append(col)
    grid_mesh("cliff", cols, rock_material("rock", pal), cover_fn(pal, seed))

    style = pal["style"]
    if style == "vault":
        conc = ashlar("conc", 0x6f5a4a, 0xa8917a, 0.9, 0.34, 0x57483c)
    elif style == "cave":
        conc = textured("conc", 0x2a2320, pal["conc"], scale=2.2, bump=0.9, rough=0.95, detail=12.0)
    else:
        conc = textured("conc", 0x5c564f, pal["conc"], scale=1.4, bump=0.35, rough=0.9, detail=10.0)
    dark = M("conc-dark", 0x35312d, 0.9)
    stain = M("stain", 0x4a453f, 0.95)
    band = 2 * half + 0.5
    slab("fascia", (0, -1.6, 0.62), (band, 1.1, 1.24), conc, 0.08)
    slab("drip", (0, -2.2, 1.22), (band + 0.2, 0.3, 0.2), conc, 0.04)
    slab("soffit", (0, -2.1, 0.07), (band, 0.2, 0.14), dark, 0.01)
    rng = hexrand(int(w_u) + int(seed * 10))
    x = -band / 2 + 3.2
    while x < band / 2 - 3.2:
        slab("joint", (x, -2.17, 0.62), (0.07, 0.05, 1.18), dark, 0.0)
        slab("run", (x + rng.uniform(0.3, 2.6), -2.17, 0.62 + rng.uniform(-0.2, 0.2)), (rng.uniform(0.08, 0.3), 0.02, rng.uniform(0.4, 0.8)), stain, 0.0)
        x += 3.4
    if style == "cave":                         # rusty steel ribs bolted along the rock above the mouth
        rust = M("rib-rust", 0x7a4a32, 0.7, metal=0.5)
        x = -band / 2 + 1.2
        while x < band / 2 - 1.0:
            tube("brace", [(x, -2.3, 0.1), (x + 0.5, -2.35, 1.5), (x + 1.4, -2.3, 2.2)], 0.13, rust, 4)
            x += 2.6
    if style == "gallery":                      # rows of snow poles and a steep concrete roof edge
        slab("eave", (0, -2.4, 1.62), (band + 0.6, 1.0, 0.24), conc, 0.05)
        x = -band / 2 + 0.8
        while x < band / 2 - 0.6:
            slab("pole", (x, -2.5, 2.2), (0.12, 0.12, 1.1), M("pole", 0xc8442e, 0.6), 0.01)
            x += 3.2
    # portal headwalls: stepped buttresses with a coping and a few warning stripes
    yel, blk = M("yel", 0xd9b44a, 0.6), M("blk", 0x262422, 0.7)
    for sx in (-1, 1):
        cx = sx * (half - 1.1)
        slab("head", (cx, -2.0, 2.0), (2.7, 1.3, 4.0), conc, 0.1)
        slab("head2", (cx + sx * 0.2, -2.0, 4.6), (2.1, 1.1, 1.3), conc, 0.1)
        slab("cap", (cx, -2.2, 4.1), (3.0, 1.5, 0.28), conc, 0.05)
        slab("cap2", (cx + sx * 0.2, -2.15, 5.35), (2.4, 1.35, 0.22), conc, 0.05)
        for i in range(4):
            slab("warn", (sx * (half - 0.35 - i * 0.55), -2.68, 0.55), (0.27, 0.05, 0.85), yel if i % 2 == 0 else blk, 0.01)


def flank(w_u, h_u, pal, seed, passage_w, floor_above_bottom):
    """the mountain behind a tunnel: slopes that rise from far left and right to the full height behind the passage"""
    w, h = w_u * U, h_u * U
    half = passage_w * U / 2
    base = floor_above_bottom * U
    nx, nz = int(w / 0.22), int(h / 0.22)

    def top_of(x):
        d = max(0.0, abs(x) - half)
        t = 1 - min(1.0, d / (w / 2 - half - 0.3))
        n = noise.fractal((x * 0.16 + seed, 0.7, 0.2), 0.65, 2.0, 6)
        shoulder = noise.noise((x * 0.07 + seed * 3, 2.2, 0.0))
        shape = t ** 1.7 + shoulder * 0.14 * smoothstep(0.0, 0.3, t) * (1 - smoothstep(0.75, 1.0, t))
        return base + (h * 1.03 - base) * max(0.0, shape) + n * 2.2 * smoothstep(0.02, 0.2, t)

    cols = []
    for i in range(nx + 1):
        x = -w / 2 + w * i / nx
        top = max(0.4, min(h, top_of(x)))
        col = []
        for k in range(nz + 1):
            z = min(top, h * k / nz)          # regular rows, the silhouette is cut at the top
            crest = smoothstep(top - 2.5, top, z)
            y = 1.5 - relief(x * 0.8, z * 0.8, seed + 9) * 1.1 + crest * 1.8
            col.append((x, y, z))
        cols.append(col)
    grid_mesh("flank", cols, rock_material("flankrock", pal, bump=0.7, haze=0.34), cover_fn(pal, seed + 2))


def area_light(loc, energy, colour, size, tilt=35):
    ld = bpy.data.lights.new("pool", "AREA")
    ld.energy = energy
    ld.color = colour
    ld.size = size
    o = bpy.data.objects.new("pool", ld)
    o.location = loc
    o.rotation_euler = (math.radians(tilt), 0, 0)
    link(o)


def lining(w, h, material, bulge, rough=0.0, seed=0.0):
    """back wall curving towards the camera at floor and roof; `rough` adds rock relief"""
    nx, nz = int(w / 0.18), int(h / 0.14)
    cols = []
    for i in range(nx + 1):
        x = -w / 2 + w * i / nx
        col = []
        for k in range(nz + 1):
            z = h * k / nz
            t = z / h * 2 - 1
            y = 2.2 - bulge * t ** 4
            if rough:
                y -= relief(x * 1.4, z * 1.4, seed + 21) * rough
            col.append((x, y, z))
        cols.append(col)
    grid_mesh("lining", cols, material, lambda co, n: 0.0)


def road(w):
    slab("road", (0, 0.4, 0.2), (w, 2.0, 0.4), M("road", 0x2b2927, 0.85), 0.03)
    slab("kerb", (0, -0.62, 0.44), (w, 0.2, 0.14), M("kerb", 0x8d877c, 0.8), 0.02)
    slab("lane", (0, -0.63, 0.2), (w, 0.04, 0.07), M("lane", 0xb9a04a, 0.6), 0.0)


def interior_cave(w, h, pal, seed):
    """lava tube: raw rock with glowing cracks, rusty steel arches, red lamps"""
    wall = rock_material("lining", dict(pal, rock=(0x2a1f1c, 0x6e5446), cover=0x4a3c35), bump=1.0)
    lining(w, h, wall, 2.0, 0.34, seed)
    rng = hexrand(int(seed * 100))
    glow = M("crack", 0xff5a1e, 0.4, emit=0xff5a1e, strength=5.0)
    for _ in range(int(w / 2.6)):
        x, z = rng.uniform(-w / 2, w / 2), rng.uniform(0.6, h * 0.8)
        pts = [(x, 0.9, z)]
        for k in range(3):
            x += rng.uniform(0.15, 0.5)
            z += rng.uniform(-0.45, 0.45)
            pts.append((x, 0.9, z))
        for a, b in zip(pts, pts[1:]):
            tube("crack", [a, b], 0.035, glow, 3)
        area_light((x, 0.2, z), 14, (1.0, 0.35, 0.1), 0.6, 0)
    rib = M("rib", 0x7a4a32, 0.7, metal=0.5)
    n = max(2, int(w / 4.2))
    for i in range(n + 1):
        x = -w / 2 + w * i / n
        pts = []
        for k in range(9):
            z = h * k / 8
            t = z / h * 2 - 1
            pts.append((x + rng.uniform(-0.1, 0.1), 0.75 - 0.5 * t ** 4, z))
        tube("rib", pts, 0.17, rib, 4)
        if i < n and i % 2 == 0:
            mx = x + w / n / 2
            prim("sphere", "lamp", (mx, 0.5, h - 0.55), (0.45, 0.3, 0.3), mats=[M("redlamp", 0xff7a3a, 0.3, emit=0xff6a28, strength=8)])
            area_light((mx, -0.2, h - 1.0), 90, (1.0, 0.48, 0.2), 1.2)
    slab("floor", (0, 0.4, 0.2), (w, 2.0, 0.4), textured("cfloor", 0x1f1a18, 0x4a3d35, scale=1.6, bump=1.0), 0.03)


def interior_gallery(w, h, pal, seed):
    """avalanche gallery: concrete columns with open bays onto the snowy slope in daylight"""
    sky = M("daysky", 0x9fc4e4, 1.0, emit=0x9fc4e4, strength=0.9)
    snow = M("daysnow", 0xe9f1f8, 1.0, emit=0xe9f1f8, strength=0.75)
    far = M("dayfar", 0x7d9ab5, 1.0, emit=0x7d9ab5, strength=0.8)
    slab("outside", (0, 3.2, h / 2), (w, 0.1, h), sky, 0.0)
    rng = hexrand(int(seed * 100))
    x = -w / 2 - 2
    while x < w / 2:
        top = rng.uniform(h * 0.35, h * 0.7)
        poly_slab("peak", [(x, 0), (x + 3.4, top), (x + 6.8, 0)], 3.0, 0.05, far)
        x += rng.uniform(2.5, 4.5)
    poly_slab("slope", [(-w / 2, 0), (-w / 2, h * 0.33)] + [(-w / 2 + w * i / 16, h * (0.2 + 0.14 * math.sin(i * 1.3))) for i in range(1, 16)] +
              [(w / 2, h * 0.28), (w / 2, 0)], 2.85, 0.05, snow)
    conc = textured("gconc", 0x77736b, pal["conc"], scale=1.2, bump=0.35, rough=0.9, detail=11.0)
    dark = M("gdark", 0x4a4742, 0.9)
    n = max(2, int(round(w / 4.6)))
    for i in range(n + 1):
        x = -w / 2 + w * i / n
        slab("column", (x, 0.5, h / 2), (1.05, 0.7, h), conc, 0.08)
        poly_slab("haunch", [(x - 1.2, h - 0.7), (x + 1.2, h - 0.7), (x + 0.55, h - 1.7), (x - 0.55, h - 1.7)], 0.3, 0.5, conc)
        slab("foot", (x, 0.25, 0.75), (1.4, 0.8, 0.5), dark, 0.05)
    slab("beam", (0, 0.2, h - 0.35), (w, 1.0, 0.75), conc, 0.05)
    slab("parapet", (0, 0.55, 0.95), (w, 0.4, 1.1), conc, 0.05)
    tube("handrail", [(-w / 2, 0.1, 1.75), (w / 2, 0.1, 1.75)], 0.06, dark, 3)
    road(w)


def interior_vault(w, h, pal, seed):
    """old summit tunnel: brick vault between stone pilasters, yellow sodium lamps"""
    brick = ashlar("vbrick", 0x5e3426, 0x92533a, 0.46, 0.16, 0x7a6556)
    lining(w, h, brick, 2.0)
    stone = ashlar("vstone", 0x6f665a, 0xa59a88, 0.8, 0.36, 0x5a5248)
    dark = M("vdark", 0x171412, 0.9)
    n = max(2, int(round(w / 5.4)))
    for i in range(n + 1):
        x = -w / 2 + w * i / n
        pts = []
        for k in range(9):
            z = h * k / 8
            t = z / h * 2 - 1
            pts.append((x, 2.2 - 2.0 * t ** 4 - 0.3, z))
        tube("pilaster", pts, 0.42, stone, 6)
        if i < n:
            mx = x + w / n / 2
            if i % 3 == 1:                      # refuge niche
                poly_slab("niche", [(mx - 0.8, 0.4), (mx + 0.8, 0.4), (mx + 0.8, h * 0.42), (mx, h * 0.52), (mx - 0.8, h * 0.42)], 1.7, 0.2, dark)
            prim("sphere", "lamp", (mx, 0.55, h - 0.7), (0.62, 0.3, 0.34), mats=[M("sodium", 0xffc53a, 0.3, emit=0xffb21e, strength=9)])
            area_light((mx, -0.1, h - 1.1), 120, (1.0, 0.7, 0.2), 1.2)
    for z in (h * 0.7,):
        tube("cable", [(-w / 2, 1.2, z), (w / 2, 1.2, z)], 0.05, dark, 3)
    road(w)


def interior(w_u, h_u, pal, seed):
    """back wall of a tunnel in the style of the Einsatz"""
    {"cave": interior_cave, "gallery": interior_gallery, "vault": interior_vault}[pal["style"]](w_u * U, h_u * U, pal, seed)


# ---------------------------------------------------------------- narrow places

# One picture per side; the game cuts the part next to the free edge to the height of the narrow place, so the free
# edge (top of a floor block, bottom of a hanging one) carries the warning stripes.
NARROW_W, NARROW_H = 60, 130


def narrow(pal, hanging, seed):
    w, h = NARROW_W * U, NARROW_H * U
    style = pal["style"]
    if style == "cave":
        body = rock_material("nrock", dict(pal, rock=(0x3a2c26, 0x8a6a56), cover=0x4a3c35), bump=1.0)
    elif style == "gallery":
        body = textured("nconc", 0x8a867e, 0xc4c0b6, scale=1.3, bump=0.35, rough=0.9, detail=10.0) if hanging \
            else textured("nsnow", 0xc9d8e6, 0xf6fafd, scale=0.9, bump=0.6, rough=0.8, detail=9.0)
    else:
        body = ashlar("nstone", 0x6f665a, 0xb0a490, 0.8, 0.34, 0x4f483f)
    rng = hexrand(int(seed * 10) + hanging)
    if style == "cave":
        # a jagged tooth of rock: boulders, the free edge rounded off
        grid = []
        nx, nz = 26, 56
        for i in range(nx + 1):
            x = -w / 2 + w * i / nx
            col = []
            for k in range(nz + 1):
                z = h * k / nz
                y = 0.5 - relief(x * 2.0, z * 2.0, seed + 3) * 0.28
                col.append((x * (1 - 0.04 * noise.noise((z * 2.1, seed, 0.3))), y, z))
            grid.append(col)
        grid_mesh("tooth", grid, body, lambda co, n: 0.0)
    else:
        slab("block", (0, 0.1, h / 2), (w, 0.8, h), body, 0.18)
        if style == "vault":
            for sx in (-1, 1):
                slab("strap", (sx * (w / 2 - 0.45), -0.34, h / 2), (0.24, 0.08, h), M("iron", 0x2e2a27, 0.5, metal=0.7), 0.02)
        elif not hanging:
            for _ in range(14):
                prim("sphere", "lump", (rng.uniform(-w / 2 + 0.3, w / 2 - 0.3), -0.2, rng.uniform(0.3, h - 0.6)), (rng.uniform(0.6, 1.3), 0.5, rng.uniform(0.35, 0.8)), mats=[body], seg=14, rings=8)
    z0, z1 = (0.0, 0.5) if hanging else (h - 0.5, h)
    slab("edgeback", (0, -0.55, (z0 + z1) / 2), (w, 0.1, z1 - z0), M("hb", 0x1d1b19, 0.6), 0.03)
    hazard_stripes(w - 0.1, z0 + 0.06, z1 - 0.06, -0.62, 0.62)


def jamb(h_u, pal):
    h = h_u * U
    conc = textured("jconc", 0x55504a, pal["conc"], scale=1.8, bump=0.4, rough=0.9, detail=10.0)
    slab("post", (0, 0, h / 2), (1.25, 0.7, h), conc, 0.12)
    z = 0.7
    while z < h:
        slab("joint", (0, -0.36, z), (1.25, 0.04, 0.07), M("jd", 0x38342f, 0.9), 0.0)
        z += 1.5
    yel, blk = M("yel", 0xd9b44a, 0.6), M("blk", 0x262422, 0.7)
    for i in range(9):
        slab("warn", (0, -0.37, 0.2 + i * 0.36), (0.46, 0.04, 0.34), yel if i % 2 == 0 else blk, 0.0)
    slab("foot", (0, -0.05, 0.18), (1.6, 0.85, 0.36), conc, 0.05)


# ---------------------------------------------------------------- bridges

# A bridge is a low open deck: the picture is exactly the solid of the game (`Passage.deckThickness`, 40 units =
# 2.5 m above the underside), so the sky stays visible behind, above and through the parapet.

DECK_UNITS = 40

MASONRY = {
    "stone": dict(block=((0x8f7f68, 0xc9b999), 0xd9cdb2), mortar=0x6e6252, brick=False),
    "brick": dict(block=((0x6e3526, 0xa8583a), 0xc7b29a), mortar=0x8a735f, brick=True),
}
BRIDGE_KIND = {("altstadt", "viadukt"): "stone", ("staudamm", "eisenbahnbruecke"): "brick",
               ("staudamm", "holzbruecke"): "timber", ("hochwasser", "bruecke"): "steel"}


def ashlar(name, c1, c2, bw, bh, mortar):
    """masonry: courses of blocks with mortar joints and weathering"""
    m = textured(name, c1, c2, scale=1.1, bump=0.5, rough=0.92, detail=10.0)
    nt = m.node_tree
    p = nt.nodes["Principled BSDF"]
    base = p.inputs["Base Color"].links[0].from_socket
    tc = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(tc.outputs["Object"], sep.inputs[0])
    comb = nt.nodes.new("ShaderNodeCombineXYZ")
    nt.links.new(sep.outputs["X"], comb.inputs["X"])
    nt.links.new(sep.outputs["Z"], comb.inputs["Y"])
    br = nt.nodes.new("ShaderNodeTexBrick")
    br.inputs["Scale"].default_value = 1.0
    br.inputs["Brick Width"].default_value = bw
    br.inputs["Row Height"].default_value = bh
    br.inputs["Mortar Size"].default_value = 0.03
    br.inputs["Color1"].default_value = (1.0, 1.0, 1.0, 1)
    br.inputs["Color2"].default_value = (0.68, 0.66, 0.64, 1)
    br.inputs["Mortar"].default_value = srgb(mortar)
    nt.links.new(comb.outputs[0], br.inputs["Vector"])
    mx = nt.nodes.new("ShaderNodeMix"); mx.data_type = "RGBA"; mx.blend_type = "MULTIPLY"
    mx.inputs[0].default_value = 0.9
    nt.links.new(base, mx.inputs[6])
    nt.links.new(br.outputs["Color"], mx.inputs[7])
    nt.links.new(mx.outputs[2], p.inputs["Base Color"])
    return m


def poly_slab(name, pts, y, depth, material):
    """flat shape in x/z, extruded towards the back"""
    bm = bmesh.new()
    face = bm.faces.new([bm.verts.new((x, y, z)) for x, z in pts])
    ext = bmesh.ops.extrude_face_region(bm, geom=[face])
    bmesh.ops.translate(bm, verts=[v for v in ext["geom"] if isinstance(v, bmesh.types.BMVert)], vec=(0, depth, 0))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return mesh_obj(name, bm, [material])


def masonry_deck(w, kind):
    st = MASONRY[kind]
    c1, c2 = st["block"][0]
    bw, bh = (0.42, 0.14) if st["brick"] else (1.1, 0.4)
    face = ashlar("face", c1, c2, bw, bh, st["mortar"])
    trim = textured("trim", c1, st["block"][1], scale=2.0, bump=0.4, rough=0.85)
    slab("deck", (0, -0.1, 0.72), (w, 1.0, 1.0), face, 0.04)
    slab("lip", (0, -0.35, 0.13), (w, 1.1, 0.26), trim, 0.05)
    slab("cornice", (0, -0.45, 1.33), (w, 1.3, 0.24), trim, 0.06)
    # corbels under the cornice
    n = max(2, int(w / 1.2))
    for i in range(n + 1):
        x = -w / 2 + 0.2 + (w - 0.4) * i / n
        slab("corbel", (x, -0.7, 1.12), (0.22, 0.3, 0.2), trim, 0.03)
    # open parapet: balusters (round for stone, brick piers for the viaduct) with sky between them
    step = 1.5 if st["brick"] else 0.52
    n = max(2, int(w / step))
    for i in range(n + 1):
        x = -w / 2 + 0.16 + (w - 0.32) * i / n
        if st["brick"]:
            slab("pillar", (x, -0.35, 1.82), (0.42, 0.45, 0.76), face, 0.03)
        else:
            prim("cyl", "baluster", (x, -0.45, 1.8), (0.17, 0.17, 0.74), mats=[trim], seg=10)
            prim("sphere", "belly", (x, -0.45, 1.68), (0.27, 0.27, 0.34), mats=[trim], seg=10, rings=8)
    slab("rail", (0, -0.4, 2.33), (w, 0.7, 0.3), trim, 0.07)
    posts = max(1, int(round(w / 5.0)))
    for i in range(posts + 1):
        x = max(-w / 2 + 0.25, min(w / 2 - 0.25, -w / 2 + w * i / posts))
        slab("newel", (x, -0.55, 1.95), (0.46, 0.55, 1.02), face, 0.05)


def beam(name, a, b, size, y, depth, material):
    """straight member from a to b (x, z) with width `size`"""
    dx, dz = b[0] - a[0], b[1] - a[1]
    L = math.hypot(dx, dz) or 1.0
    nx, nz = -dz / L * size / 2, dx / L * size / 2
    pts = [(a[0] + nx, a[1] + nz), (b[0] + nx, b[1] + nz), (b[0] - nx, b[1] - nz), (a[0] - nx, a[1] - nz)]
    return poly_slab(name, pts, y, depth, material)


def rivets(x, z, material):
    prim("sphere", "rivet", (x, -0.75, z), (0.13, 0.08, 0.13), mats=[material], seg=8, rings=6)


def steel_deck(w):
    paint = textured("paint", 0x466058, 0x6f8c80, scale=0.9, bump=0.15, rough=0.5)
    plate = textured("plate", 0x3c544c, 0x607c71, scale=1.4, bump=0.2, rough=0.55)
    knob = M("knob", 0x8da297, 0.35, metal=0.6)
    rust = M("rust", 0x7a4a30, 0.8)
    # plate girder under the roadway
    slab("web", (0, -0.1, 0.74), (w, 0.8, 1.2), plate, 0.02)
    for z in (0.12, 1.38):
        slab("flange", (0, -0.35, z), (w, 1.1, 0.22), paint, 0.03)
    n = int(w / 1.2)
    for i in range(n + 1):
        x = -w / 2 + 0.1 + (w - 0.2) * i / n
        slab("stiffener", (x, -0.55, 0.75), (0.14, 0.14, 1.06), paint, 0.01)
        for z in (0.12, 1.38):
            rivets(x, z, knob)
    rng = hexrand(8)
    for i in range(9):
        slab("run", (rng.uniform(-w / 2 + 0.4, w / 2 - 0.4), -0.52, rng.uniform(0.5, 0.9)), (rng.uniform(0.05, 0.12), 0.02, rng.uniform(0.3, 0.7)), rust, 0.0)
    # open railing above the roadway
    posts = max(2, int(w / 1.9))
    for i in range(posts + 1):
        x = -w / 2 + 0.1 + (w - 0.2) * i / posts
        slab("post", (x, -0.45, 1.98), (0.13, 0.13, 1.0), paint, 0.02)
    for z in (1.96, 2.43):
        tube("rail", [(-w / 2, -0.5, z), (w / 2, -0.5, z)], 0.065, paint, 4)


def timber_deck(w):
    woods = [textured("wood%d" % i, c1, c2, scale=2.0, stretch=(2.4, 2.4, 0.5), bump=0.5, rough=0.9, detail=9.0)
             for i, (c1, c2) in enumerate(((0x4e3522, 0x86603c), (0x5a3f29, 0x9a734a)))]
    iron = M("iron", 0x3a3633, 0.5, metal=0.7)
    rng = hexrand(21)
    slab("stringer", (0, -0.25, 0.38), (w, 0.7, 0.76), woods[0], 0.08)
    x = -w / 2 + 0.2
    while x < w / 2 - 0.2:
        slab("plank", (x, -0.55, 1.02 + rng.uniform(-0.03, 0.03)), (0.34, 0.7, 0.42), woods[rng.randrange(2)], 0.04)
        x += 0.4
    n = max(2, int(w / 2.2))
    xs = [-w / 2 + 0.14 + (w - 0.28) * i / n for i in range(n + 1)]
    for a, b in zip(xs, xs[1:]):
        beam("brace", (a, 1.28), (b, 2.22), 0.13, -0.42, 0.12, woods[0])
        beam("brace2", (a, 2.22), (b, 1.28), 0.13, -0.34, 0.12, woods[0])
    for x in xs:
        slab("post", (x, -0.5, 1.82), (0.24, 0.24, 1.2), woods[rng.randrange(2)], 0.04)
        prim("sphere", "bolt", (x, -0.75, 0.45), (0.2, 0.1, 0.2), mats=[iron], seg=8, rings=6)
    slab("rail", (0, -0.55, 2.36), (w, 0.35, 0.24), woods[1], 0.06)


def bridge(w_u, h_u, kind):
    # the deck reaches the middle of the piers (6 units beyond each end of the passage)
    w = (w_u - 32 + 12) * U
    if kind in MASONRY:
        masonry_deck(w, kind)
    elif kind == "timber":
        timber_deck(w)
    else:
        steel_deck(w)


def bridge_pier(w_u, h_u, kind):
    """the support below the deck, top edge = underside of the roof"""
    w, h = w_u * U, h_u * U
    if kind in MASONRY:
        st = MASONRY[kind]
        bw, bh = (0.42, 0.14) if st["brick"] else (1.1, 0.5)
        face = ashlar("pface", st["block"][0][0], st["block"][0][1], bw, bh, st["mortar"])
        trim = textured("ptrim", st["block"][0][0], st["block"][1], scale=2.0, bump=0.4, rough=0.85)
        poly_slab("shaft", [(-1.0, 0), (1.0, 0), (0.78, h), (-0.78, h)], -0.2, 0.7, face)
        slab("capital", (0, -0.3, h - 0.9), (2.0, 0.9, 0.36), trim, 0.05)
        poly_slab("haunch", [(-1.2, h), (1.2, h), (0.8, h - 0.75), (-0.8, h - 0.75)], -0.25, 0.7, trim)
        z = h - 5.5
        while z > 0:
            slab("band", (0, -0.3, z), (2.0, 0.85, 0.26), trim, 0.04)
            z -= 4.6
    elif kind == "timber":
        wood = textured("pwood", 0x4e3522, 0x8f6a43, scale=2.0, stretch=(2.4, 2.4, 0.5), bump=0.5, rough=0.9, detail=9.0)
        iron = M("iron", 0x3a3633, 0.5, metal=0.7)
        for sx in (-1, 1):
            tube("leg", [(sx * 1.05, 0, 0), (sx * 0.65, 0, h)], 0.24, wood, 5)
        z = h
        while z > 0.3:
            slab("tie", (0, -0.2, z - 0.15), (2.1, 0.2, 0.28), wood, 0.05)
            beam("x1", (-0.8, z), (0.9, z - 3.0), 0.2, -0.32, 0.14, wood)
            beam("x2", (0.8, z), (-0.9, z - 3.0), 0.2, -0.18, 0.14, wood)
            slab("strap", (0, -0.44, z - 1.5), (0.3, 0.05, 0.3), iron, 0.01)
            z -= 3.0
    else:
        conc = textured("pconc", 0x6d6a63, 0xaaa69c, scale=1.3, bump=0.4, rough=0.9, detail=10.0)
        dark = M("pdark", 0x45423d, 0.9)
        poly_slab("shaft", [(-1.05, 0), (1.05, 0), (0.8, h - 0.5), (-0.8, h - 0.5)], -0.2, 0.8, conc)
        slab("bearing", (0, -0.35, h - 0.2), (2.3, 1.0, 0.4), conc, 0.07)
        z = h - 2.6
        while z > 0:
            slab("joint", (0, -0.22, z), (2.0, 0.05, 0.06), dark, 0.0)
            z -= 2.4


def build_masses(preview):
    from_missions = []
    for fn in sorted(os.listdir(MISSIONS)):
        if fn.endswith(".json"):
            m = json.load(open(os.path.join(MISSIONS, fn)))
            for p in m.get("passages", []):
                from_missions.append((m, p))
    only = [a.split("=")[1] for a in argv() if a.startswith("--only=")]
    smp = 16 if preview else 40
    for m, p in from_missions:
        if "--bridges" in argv() and p["kind"] == "tunnel":
            continue
        if only and m["id"] not in only:
            continue
        key = "%s-%s" % (m["id"], p["id"])
        w = p["x1"] - p["x0"]
        h_u = m["world"]["ceiling"] - p["roof"] + 12 if p["kind"] == "tunnel" else DECK_UNITS
        if p["kind"] != "tunnel":
            kind = BRIDGE_KIND.get((m["id"], p["id"]), "stone")
            shoot(os.path.join(DIR, "mass-%s.png" % key), w + 32, h_u, lambda: bridge(w + 32, h_u, kind),
                  samples=smp, scale=3, key_rot=(55, 0, -42), key_energy=3.8, fill=0.9, sky=0.9)
            shoot(os.path.join(DIR, "pier-%s.png" % key), 44, p["roof"] + 40, lambda: bridge_pier(44, p["roof"] + 40, kind),
                  samples=smp, key_rot=(60, 0, -42), key_energy=3.4, sky=0.9)
            continue
        pal = ROCKS.get(m["id"], ROCKS["gebirge"])
        seed = 1.3 + len(m["id"]) * 0.77
        gh = gh_fn(m["terrain"])
        floor = max(max(gh(x) for x in range(int(p["x0"]), int(p["x1"]) + 1, 4)), (m.get("flood") or {}).get("maxLevel", -999))
        gap = p["roof"] - floor
        shoot(os.path.join(DIR, "mass-%s.png" % key), w + 48, h_u, lambda: tunnel_mass(w + 48, h_u, pal, seed),
              samples=smp, key_rot=(48, 0, -42), key_energy=4.6, fill=0.7, sky=0.8)
        fh = m["world"]["ceiling"] + 40 - (floor - 140)
        shoot(os.path.join(DIR, "flank-%s.png" % key), w + 600, fh, lambda: flank(w + 600, fh, pal, seed, w, 140),
              samples=smp, scale=1, key_rot=(50, 0, -42), key_energy=3.6, fill=1.0, sky=1.0)
        shoot(os.path.join(DIR, "interior-%s.png" % key), w, gap, lambda: interior(w, gap, pal, seed),
              samples=smp * 2, key_rot=(75, 0, -30), key_energy=0.25, fill=0.15, sky=0.22)
        shoot(os.path.join(DIR, "jamb-%s.png" % key), 26, gap, lambda: jamb(gap, pal), samples=smp, key_energy=3.0, sky=0.8)
        for side, hanging in (("floor", 0), ("roof", 1)):
            shoot(os.path.join(DIR, "narrow-%s-%s.png" % (m["id"], side)), NARROW_W, NARROW_H, lambda: narrow(pal, hanging, seed),
                  samples=smp, scale=3, key_rot=(52, 0, -42), key_energy=3.4, fill=1.2, sky=1.0)


# ---------------------------------------------------------------- shutter parts

def hazard_stripes(w, z0, z1, y, period=0.55):
    """diagonal yellow and black stripes filling x -w/2..w/2, z z0..z1, as one mesh each"""
    yel, blk = M("hy", 0xf2c230, 0.5), M("hb", 0x1d1b19, 0.6)
    h = z1 - z0
    n = int((w + h) / (period / 2)) + 2
    for i in range(n):
        a = -w / 2 - h + i * period / 2
        pts = [(a, z0), (a + period / 2, z0), (a + period / 2 + h, z1), (a + h, z1)]
        # clip against the two vertical sides
        for lim, sg in ((-w / 2, 1), (w / 2, -1)):
            out = []
            for k, p in enumerate(pts):
                q = pts[(k + 1) % len(pts)]
                pin, qin = (p[0] - lim) * sg >= 0, (q[0] - lim) * sg >= 0
                if pin: out.append(p)
                if pin != qin:
                    t = (lim - p[0]) / (q[0] - p[0])
                    out.append((lim, p[1] + (q[1] - p[1]) * t))
            pts = out
        if len(pts) >= 3:
            bm = bmesh.new()
            bm.faces.new([bm.verts.new((x, y, z)) for x, z in pts])
            mesh_obj("stripe", bm, [yel if i % 2 == 0 else blk])


def shutter_door():
    steel = M("steel", 0xb9c2c9, 0.32, metal=0.75)
    steel2 = M("steel2", 0x8c969f, 0.4, metal=0.75)
    w, h = 24 * U, 200 * U
    n = int(h / 0.3)
    for i in range(n):
        z = (i + 0.5) * h / n
        prim("cyl", "slat", (0, 0, z), (h / n, 0.3, w), rot=(0, 90, 0), mats=[steel if i % 2 == 0 else steel2], seg=12)
    # a broad warning band every 2.5 m
    z = 0.15
    while z < h - 0.7:
        slab("bandback", (0, -0.2, z + 0.35), (w, 0.06, 0.74), M("hb", 0x1d1b19, 0.6), 0.0)
        hazard_stripes(w, z, z + 0.7, -0.25)
        z += 2.5
    red = M("edge", 0xd9402e, 0.4, emit=0xd9402e, strength=0.6)
    for sx in (-1, 1):
        slab("rail", (sx * (w / 2 - 0.07), -0.3, h / 2), (0.14, 0.1, h), red, 0.01)


def shutter_bar():
    w, h = 38 * U, 16 * U
    slab("base", (0, 0.1, h / 2), (w, 0.4, h), M("hb", 0x1d1b19, 0.6), 0.08)
    hazard_stripes(w - 0.16, 0.2, h - 0.1, -0.12, 0.62)
    slab("rubber", (0, -0.14, 0.1), (w, 0.2, 0.2), M("rubber", 0x151413, 0.8), 0.05)
    for sx in (-1, 1):
        prim("sphere", "red", (sx * (w / 2 - 0.2), -0.28, h / 2), (0.34, 0.24, 0.34), mats=[M("barlamp", 0xff3b2e, 0.25, emit=0xff3b2e, strength=3)])


def shutter_post():
    w, h = 10 * U, 200 * U
    slab("post", (0, 0.1, h / 2), (w, 0.4, h), M("postm", 0x3a4046, 0.45, metal=0.6), 0.05)
    z = 0.0
    while z < h:
        hazard_stripes(w - 0.12, z, min(h, z + 0.9), -0.13, 0.5)
        z += 1.8


def shutter_housing():
    w, h = 66 * U, 26 * U
    steel = M("hous", 0x59636c, 0.4, metal=0.6)
    slab("box", (0, 0.1, h / 2 + 0.05), (w, 0.9, h - 0.1), steel, 0.14)
    slab("lipb", (0, -0.36, 0.16), (w + 0.05, 0.16, 0.2), M("lipm", 0x262b30, 0.6), 0.03)
    slab("plate", (0, -0.38, h * 0.56), (w - 0.3, 0.05, h * 0.46), M("hb", 0x1d1b19, 0.6), 0.02)
    hazard_stripes(w - 0.44, h * 0.38, h * 0.74, -0.42, 0.7)
    for sx in (-1, 1):
        for sz in (0.22, 0.86):
            prim("sphere", "rivet", (sx * (w / 2 - 0.18), -0.37, h * sz), (0.12, 0.08, 0.12), mats=[M("rivet", 0xb9c2c9, 0.3, metal=0.8)])


def signal(lit):
    """traffic light: red on top, amber, green"""
    w, h = 18 * U, 46 * U
    slab("case", (0, 0.1, h / 2), (w, 0.5, h), M("case", 0x15171a, 0.45, metal=0.3), 0.16)
    slab("rim", (0, 0.2, h / 2), (w + 0.1, 0.3, h + 0.06), M("rimy", 0xf2c230, 0.5), 0.18)
    for name, col, z in (("red", 0xff2a1c, 0.8), ("amber", 0xffa81e, 0.5), ("green", 0x21e06a, 0.2)):
        on = name == lit
        mt = M("sig-%s-%d" % (name, on), col if on else 0x2b2a28, 0.3, emit=col if on else None, strength=2.2 if on else 0.0)
        prim("sphere", name, (0, -0.2, h * z), (0.82, 0.3, 0.82), mats=[mt], seg=32)
        slab("hood", (0, -0.38, h * z + 0.46), (0.94, 0.3, 0.1), M("hood", 0x101113, 0.6), 0.03)


def beacon():
    slab("foot", (0, 0, 0.12), (0.6, 0.4, 0.24), M("case", 0x15171a, 0.45), 0.04)
    prim("sphere", "dome", (0, 0, 0.4), (0.56, 0.4, 0.66), mats=[M("dome", 0xffa81e, 0.2, emit=0xffa81e, strength=1.4)])


def build_parts(preview):
    smp = 16 if preview else 48
    for name, w, h, fn in (("shutter-door", 24, 200, shutter_door), ("shutter-bar", 38, 16, shutter_bar),
                           ("shutter-post", 10, 200, shutter_post), ("shutter-housing", 66, 26, shutter_housing),
                           ("beacon", 12, 12, beacon)):
        shoot(os.path.join(DIR, name + ".png"), w, h, fn, samples=smp, key_energy=3.0)
    for col in ("green", "amber", "red"):
        shoot(os.path.join(DIR, "signal-%s.png" % col), 20, 48, lambda c=col: signal(c), samples=smp, key_energy=2.0, sky=0.7)


def main():
    preview = "--preview" in argv()
    os.makedirs(DIR, exist_ok=True)
    if "--masses" not in argv() and "--bridges" not in argv():
        build_parts(preview)
    if "--parts" not in argv():
        build_masses(preview)


if __name__ == "__main__":
    main()
