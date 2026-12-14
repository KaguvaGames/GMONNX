"""Small made-up 3D scenes, traced with numpy: a picture, how far everything is, and what belongs to a thing (not ground or sky).
The training data of the cut-out and depth models, and the pictures of their demo pages. Nothing in them comes from a photo."""
import numpy as np


def unit(v):
    return v / (np.linalg.norm(v, axis=-1, keepdims=True) + 1e-9)


def noise(r, w, h, octaves=4):
    """Smooth random numbers, 0 to 1"""
    out = np.zeros((h, w))
    for o in range(octaves):
        n = 2 ** (o + 1) + 1
        g = r.random((n, n))
        y, x = np.linspace(0, n - 1.001, h), np.linspace(0, n - 1.001, w)
        yi, xi = y.astype(int), x.astype(int)
        fy, fx = (y - yi)[:, None], (x - xi)[None]
        fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx)
        a = g[yi][:, xi] * (1 - fx) + g[yi][:, xi + 1] * fx
        b = g[yi + 1][:, xi] * (1 - fx) + g[yi + 1][:, xi + 1] * fx
        out += (a * (1 - fy) + b * fy) / 2 ** o
    return out / out.max()


def colour(r, strong=0.5):
    c = r.random(3) * 0.8 + 0.1
    return c.mean() + (c - c.mean()) * (0.6 + strong)


def pattern(r, p):
    """A colour for every point: one colour, stripes, checks or spots"""
    a, b = colour(r), colour(r)
    kind, s = r.integers(0, 5), r.random() * 5 + 2
    if kind == 0:
        t = np.zeros(p.shape[:-1])
    elif kind == 1:
        t = (np.sin(p @ unit(r.standard_normal(3)) * s * 2) > 0).astype(float)
    elif kind == 2:
        t = (np.floor(p * s * 0.5 + 100).sum(-1) % 2)
    elif kind == 3:
        t = (np.sin(p[..., 0] * s) * np.sin(p[..., 1] * s + 1) * np.sin(p[..., 2] * s + 2) > 0.15).astype(float)
    else:
        t = 0.5 + 0.5 * np.sin(p @ r.standard_normal(3) * 1.5)
    return a + (b - a) * t[..., None] * 0.8


def scene(seed, size=128):
    """rgb [h, w, 3] 0-1, depth [h, w] (1 / distance, the sky is 0), mask [h, w]"""
    r = np.random.default_rng(seed)
    eye = np.array([0, r.random() * 1.6 + 0.5, 0.0])
    tilt, zoom = r.random() * 0.45 - 0.05, r.random() * 0.5 + 0.95
    y, x = np.mgrid[0:size, 0:size]
    d = np.stack([(x + 0.5) / size * 2 - 1, 1 - (y + 0.5) / size * 2, np.full((size, size), zoom * 1.6)], -1)
    c, s = np.cos(tilt), np.sin(tilt)
    d = unit(np.stack([d[..., 0], d[..., 1] * c - d[..., 2] * s, d[..., 1] * s + d[..., 2] * c], -1))
    sun = unit(np.array([r.random() * 2 - 1, r.random() * 0.9 + 0.5, -r.random() * 1.2]))
    best = np.full((size, size), 1e9)
    normal, albedo, thing = np.zeros((size, size, 3)), np.zeros((size, size, 3)), np.zeros((size, size), bool)
    solids = []

    def put(t, good, n, rgb, is_thing):
        near = good & (t < best) & (t > 1e-3)
        best[near] = t[near]
        normal[near], albedo[near] = n[near], rgb[near]
        thing[near] = is_thing

    with np.errstate(all="ignore"):
        t = -eye[1] / d[..., 1]
        p = eye + d * t[..., None]
        ground = pattern(r, p * 0.5) * 0.5 + colour(r, 0.2) * 0.5
        ground = ground * (0.7 + 0.5 * noise(r, size, size, 5))[..., None]
        put(t, (t > 0) & (t < 60), np.broadcast_to([0, 1.0, 0], d.shape), ground, False)
        if r.random() < 0.4:  # a wall behind
            z = r.random() * 8 + 8
            t = (z - eye[2]) / d[..., 2]
            wall = pattern(r, (eye + d * t[..., None]) * 0.4)
            put(t, t > 0, np.broadcast_to([0, 0, -1.0], d.shape), wall * 0.7 + 0.15, False)
        for _ in range(r.integers(1, 5)):
            z = r.random() ** 1.5 * 8 + 2.2
            at = np.array([(r.random() * 2 - 1) * z * 0.42, 0, z])
            big = r.random() * 0.55 + 0.35
            kind = r.integers(0, 4)
            if kind <= 1:  # a ball, or a figure of two balls
                for lift, part in ((big, big), (big * 2.35, big * 0.6))[:1 + kind]:
                    q = at + [0, lift, 0]
                    o = eye - q
                    b, k = (d * o).sum(-1), (o * o).sum() - part * part
                    h = b * b - k
                    t = -b - np.sqrt(h)
                    p = eye + d * t[..., None]
                    put(t, (h > 0) & (t > 0), unit(p - q), pattern(r, (p - q) / part * 1.5), True)
                    solids.append((q, part))
            else:  # a box, or a pillar
                half = np.array([big * (r.random() * 0.5 + 0.5), big * (r.random() * 1.2 + 0.5), big * (r.random() * 0.5 + 0.5)])
                q = at + [0, half[1], 0]
                a = r.random() * np.pi
                m = np.array([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]])
                o, e = m @ (eye - q), d @ m.T
                if kind == 2:
                    t1, t2 = (-half - o) / e, (half - o) / e
                    near, far = np.minimum(t1, t2), np.maximum(t1, t2)
                    t, axis = near.max(-1), near.argmax(-1)
                    n = np.eye(3)[axis] * -np.sign(np.take_along_axis(e, axis[..., None], -1))
                    good = (t < far.min(-1)) & (t > 0)
                else:
                    rad = half[0]
                    A, B, C = e[..., 0] ** 2 + e[..., 2] ** 2, o[0] * e[..., 0] + o[2] * e[..., 2], o[0] ** 2 + o[2] ** 2 - rad ** 2
                    h = B * B - A * C
                    t = (-B - np.sqrt(h)) / A
                    yy = o[1] + e[..., 1] * t
                    n = unit(np.stack([o[0] + e[..., 0] * t, np.zeros_like(t), o[2] + e[..., 2] * t], -1))
                    good = (h > 0) & (np.abs(yy) < half[1]) & (t > 0)
                    top = (half[1] - o[1]) / e[..., 1]
                    tx, tz = o[0] + e[..., 0] * top, o[2] + e[..., 2] * top
                    lid = (top > 0) & (tx * tx + tz * tz < rad * rad) & ~good
                    t, good = np.where(lid, top, t), good | lid
                    n = np.where(lid[..., None], [0, 1.0, 0], n)
                p = (o + e * t[..., None]) / big
                put(t, good, n @ m, pattern(r, p * 1.5), True)
                solids.append((q, half.max() * 0.9))
        # light, and soft round shadows on everything
        light = np.clip((normal * sun).sum(-1), 0, 1)
        p = eye + d * np.minimum(best, 100)[..., None]
        for q, part in solids:
            o = p - q
            b = (o * sun).sum(-1)
            off = np.sqrt(np.maximum((o * o).sum(-1) - b * b, 0))
            inside = (b < -part * 0.5) & ~(np.linalg.norm(o, axis=-1) < part * 1.05)
            light = light * np.where(inside, np.clip((off / part - 0.75) * 2.5, 0.15, 1), 1)
        warm = np.array([1.0, 0.96, 0.88])
        rgb = albedo * (0.35 * np.array([0.9, 0.95, 1.1]) + 0.85 * light[..., None] * warm)
        sky = best > 1e8
        top, low = np.array([0.35, 0.55, 0.9]) * (r.random() * 0.6 + 0.5), np.array([0.85, 0.85, 0.8]) * (r.random() * 0.4 + 0.7)
        air = low + (top - low) * np.clip(d[..., 1] * 1.6 + 0.1, 0, 1)[..., None]
        air = air + (1 - air) * (np.clip(noise(r, size, size) - 0.55, 0, 1) * 1.6)[..., None]
        haze = 1 - np.exp(-np.minimum(best, 1e3) * 0.02)
        rgb = np.where(sky[..., None], air, rgb * (1 - haze[..., None]) + low * haze[..., None])
    rgb = np.clip(rgb * (r.random() * 0.5 + 0.8), 0, 1) ** (r.random() * 0.4 + 0.8)
    rgb = np.clip(rgb + r.standard_normal(rgb.shape) * r.random() * 0.03, 0, 1)
    return rgb.astype("f4"), np.where(sky, 0, 1 / np.maximum(best, 0.5)).astype("f4"), thing.astype("f4")


if __name__ == "__main__":
    # python tools/py/scenes.py    datafiles/onnx/pictures.png, six pictures for the demo that the models have not seen
    import os
    from PIL import Image
    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "source", "GMONNX_gml", "datafiles", "onnx", "pictures.png")
    strip = np.concatenate([scene(seed, 256)[0] for seed in (50010, 50011, 50021, 50001, 50017, 50004)], 1)
    Image.fromarray(np.round(strip * 255).astype("u1")).save(out, optimize=True)
