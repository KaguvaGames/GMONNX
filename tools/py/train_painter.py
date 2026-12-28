"""Trains the demo's painter: one small network that repaints a game's picture in four styles, and in any mix of them.

    python tools/py/train_painter.py styles <folder>              draws the two styles of our own there: glass.png, neon.png
    python tools/py/train_painter.py train <folder> [minutes]     needs PyTorch (a graphics card helps), and in the folder:
                                                                  train/*.jpg   pictures of games, 512 x 288
                                                                  vangogh.jpg   The Starry Night, 1889, public domain (Wikimedia Commons)
                                                                  hokusai.jpg   The Great Wave, 1831, public domain (Wikimedia Commons)
                                                                  vgg.pth       https://download.pytorch.org/models/vgg16_features-amdegroot-88682ab5.pth
    python tools/py/train_painter.py write <folder>               painter.pt -> datafiles/onnx/painter.onnx (or the folder)

It learns as in Johnson, Alahi and Fei-Fei, "Perceptual Losses for Real-Time Style Transfer" (2016), with the mixing of Dumoulin and others, "A Learned
Representation for Artistic Style" (2016): the judge is VGG-16 (Simonyan and Zisserman, Oxford, CC BY 4.0). The judge isn't in the finished network.
"""
import glob, os, sys, time
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
STYLES = ["vangogh.jpg", "hokusai.jpg", "glass.png", "neon.png"]


def draw_styles(folder):
    r = np.random.default_rng(4)
    w, h = 1024, 768
    # stained glass: the nearest of many points, lead between the pieces, light through the colours
    p = np.stack([r.random(420) * w, r.random(420) * h], 1)
    y, x = np.mgrid[0:h, 0:w].astype("f4")
    x2, y2 = x + 14 * np.sin(y / 60), y + 14 * np.sin(x / 75)
    d = np.full((3, h, w), 1e9, "f4")
    who = np.zeros((h, w), int)
    for i, (a, b) in enumerate(p):
        n = np.hypot(x2 - a, y2 - b)
        near = n < d[0]
        d[1] = np.where(near, d[0], np.minimum(d[1], n))
        d[0], who = np.where(near, n, d[0]), np.where(near, i, who)
    glass = np.array([[214, 32, 38], [245, 166, 24], [250, 215, 70], [22, 92, 190], [30, 160, 200], [28, 140, 76], [120, 40, 150], [236, 92, 40], [240, 236, 214], [12, 52, 130]], "f4")
    c = glass[r.integers(0, len(glass), len(p))][who]
    c = c * (0.72 + 0.5 * np.exp(-(d[0] / 26) ** 2))[..., None] * (0.92 + 0.16 * r.random((h, w)))[..., None]
    lead = np.clip((d[1] - d[0] - 4) / 3, 0, 1)[..., None]
    c = c * lead + 14 * (1 - lead)
    Image.fromarray(np.clip(c, 0, 255).astype("u1")).filter(ImageFilter.GaussianBlur(0.7)).save(os.path.join(folder, "glass.png"))
    # neon: tubes of light over a dark violet night
    base = np.zeros((h, w, 3), "f4") + np.array([10, 6, 34], "f4") + (y / h)[..., None] * np.array([34, 4, 44], "f4")
    im = Image.new("RGB", (w, h))
    g = ImageDraw.Draw(im)
    tubes = [(255, 40, 160), (0, 235, 255), (150, 70, 255), (255, 120, 40), (60, 255, 170)]
    for _ in range(95):
        col = tubes[r.integers(0, len(tubes))]
        a, b, s, kind = r.random() * w, r.random() * h, 20 + r.random() * 90, r.integers(0, 4)
        if kind == 0:
            g.arc([a - s, b - s, a + s, b + s], r.random() * 360, r.random() * 360 + 200, fill=col, width=4)
        elif kind == 1:
            t = np.linspace(0, 1, 40)
            g.line([(a + 4 * s * k, b + 0.4 * s * np.sin(k * 9 + a)) for k in t], fill=col, width=4)
        elif kind == 2:
            g.polygon([(a, b - s), (a + s * 0.9, b + s * 0.6), (a - s * 0.9, b + s * 0.6)], outline=col, width=4)
        else:
            g.rounded_rectangle([a - s, b - s * 0.6, a + s, b + s * 0.6], 12, outline=col, width=4)
    lines = np.asarray(im, "f4")
    wide = np.asarray(im.filter(ImageFilter.GaussianBlur(16)), "f4")
    near = np.asarray(im.filter(ImageFilter.GaussianBlur(4)), "f4")
    core = np.asarray(im.filter(ImageFilter.GaussianBlur(1)), "f4")
    Image.fromarray(np.clip(base + wide * 1.5 + near * 0.9 + core * 0.9 + (core.max(-1, keepdims=True) > 170) * 60, 0, 255).astype("u1")).save(os.path.join(folder, "neon.png"))


def network():
    import torch
    from torch import nn
    from torch.nn import functional as F

    class Norm(nn.Module):
        """Every style has its own scale and shift; a mix of styles mixes those"""
        def __init__(self, n):
            super().__init__()
            self.scale, self.shift = nn.Parameter(torch.ones(len(STYLES), n)), nn.Parameter(torch.zeros(len(STYLES), n))

        def forward(self, x, s):
            m, v = x.mean((2, 3), keepdim=True), x.var((2, 3), keepdim=True, unbiased=False)
            return (x - m) / (v + 1e-5).sqrt() * (s @ self.scale)[..., None, None] + (s @ self.shift)[..., None, None]

        def write(self, g, x, s):
            n = self.scale.shape[1]
            x = g.op("InstanceNormalization", [x, g.const(np.ones(n, "f4")), g.const(np.zeros(n, "f4"))], epsilon=1e-5)
            shape = g.const(np.array([1, n, 1, 1], "i8"))
            a = g.op("Reshape", [g.op("MatMul", [s, g.const(self.scale.detach().cpu().numpy())]), shape])
            b = g.op("Reshape", [g.op("MatMul", [s, g.const(self.shift.detach().cpu().numpy())]), shape])
            return g.op("Add", [g.op("Mul", [x, a]), b])

    class Painter(nn.Module):
        EDGE = 16  # the picture goes on a little past its border, so that the border looks like the rest

        def __init__(self, a=16, b=32, w=56, deep=5):
            super().__init__()
            self.c1, self.c2, self.c3 = nn.Conv2d(3, a, 5, 1, 2), nn.Conv2d(a, b, 3, 2, 1), nn.Conv2d(b, w, 3, 2, 1)
            self.r1 = nn.ModuleList(nn.Conv2d(w, w, 3, 1, 1) for _ in range(deep))
            self.r2 = nn.ModuleList(nn.Conv2d(w, w, 3, 1, 1) for _ in range(deep))
            self.u1, self.u2, self.out = nn.Conv2d(w, b, 3, 1, 1), nn.Conv2d(b, a, 3, 1, 1), nn.Conv2d(a, 3, 5, 1, 2)
            self.n = nn.ModuleList(Norm(k) for k in [a, b, w] + [w] * (2 * deep) + [b, a])

        def forward(self, x, s):
            n = iter(self.n)
            x = F.pad(x, [self.EDGE] * 4, mode="replicate")
            for c in (self.c1, self.c2, self.c3):
                x = F.relu(next(n)(c(x), s))
            for a, b in zip(self.r1, self.r2):
                y = F.relu(next(n)(a(x), s))
                x = x + next(n)(b(y), s)
            for c in (self.u1, self.u2):
                x = F.relu(next(n)(c(F.interpolate(x, scale_factor=2, mode="nearest")), s))
            x = torch.sigmoid(self.out(x))
            return x[..., self.EDGE:-self.EDGE, self.EDGE:-self.EDGE]

        def write(self, path):
            sys.path.insert(0, HERE)
            from onnx_write import Graph, conv
            self.cpu()
            g = Graph("painter")
            x, s = g.input("image", "f4", [1, 3, "height", "width"]), g.input("styles", "f4", [1, len(STYLES)])
            k, n = self.EDGE, iter(self.n)
            x = g.op("Pad", [x, g.const(np.array([0, 0, k, k, 0, 0, k, k], "i8"))], mode="edge")
            for c in (self.c1, self.c2, self.c3):
                x = g.op("Relu", [next(n).write(g, conv(g, x, c), s)])
            for a, b in zip(self.r1, self.r2):
                y = g.op("Relu", [next(n).write(g, conv(g, x, a), s)])
                x = g.op("Add", [x, next(n).write(g, conv(g, y, b), s)])
            for c in (self.u1, self.u2):
                x = g.op("Resize", [x, "", g.const(np.array([1, 1, 2, 2], "f4"))], mode="nearest", coordinate_transformation_mode="asymmetric", nearest_mode="floor")
                x = g.op("Relu", [next(n).write(g, conv(g, x, c), s)])
            x = g.op("Sigmoid", [conv(g, x, self.out)])
            x = g.op("Slice", [x, g.const(np.array([k, k], "i8")), g.const(np.array([-k, -k], "i8")), g.const(np.array([2, 3], "i8"))])
            g.output(x, "painted", "f4", [1, 3, "height", "width"])
            open(path, "wb").write(g.model(description="styles: Van Gogh, Hokusai, stained glass, neon; they should add up to 1",
                                           metadata={"licence": "MIT, GMONNX", "input": "RGB, 0 to 1; sizes that 4 divides"}))
            print(path, os.path.getsize(path), "bytes")

    return Painter()


def train(folder, minutes):
    import torch
    from torch import nn
    from torch.nn import functional as F
    dev = "cuda" if torch.cuda.is_available() else "cpu"
    torch.manual_seed(3)
    layers, cin = [], 3
    for v in (64, 64, "M", 128, 128, "M", 256, 256, 256, "M", 512, 512, 512):
        layers += [nn.MaxPool2d(2)] if v == "M" else [nn.Conv2d(cin, v, 3, padding=1), nn.ReLU()]
        cin = cin if v == "M" else v
    vgg = nn.Sequential(*layers)
    have = torch.load(os.path.join(folder, "vgg.pth"), map_location="cpu", weights_only=True)
    vgg.load_state_dict({k: have.get(k, have.get("features." + k)) for k in vgg.state_dict()})
    vgg.to(dev).requires_grad_(False)
    mean = torch.tensor([0.48235, 0.45882, 0.40784], device=dev).view(1, 3, 1, 1)

    def look(x):
        x, out = (x - mean) * 255, []
        for i, l in enumerate(vgg):
            x = l(x)
            if i in (3, 8, 15, 22):
                out.append(x)
        return out

    def gram(f):
        n, c, h, w = f.shape
        f = f.reshape(n, c, h * w)
        return f @ f.transpose(1, 2) / (h * w)

    size = {"vangogh.jpg": 620, "hokusai.jpg": 700, "glass.png": 560, "neon.png": 640}
    goals = []
    for s in STYLES:
        im = Image.open(os.path.join(folder, s)).convert("RGB")
        im = im.resize((size[s], round(size[s] * im.height / im.width)), Image.LANCZOS)
        with torch.no_grad():
            goals.append([gram(f)[0] for f in look(torch.from_numpy(np.asarray(im, "f4") / 255).permute(2, 0, 1)[None].to(dev))])
    goals = [torch.stack([g[k] for g in goals]) for k in range(4)]
    strong = torch.tensor([float(v) for v in os.environ.get("STRONG", "1,1,1,1").split(",")], device=dev)
    share = [0.6, 0.9, 1.2, 1.0]

    files = sorted(glob.glob(os.path.join(folder, "train", "*.jpg")))
    data = torch.from_numpy(np.stack([np.asarray(Image.open(f).convert("RGB").resize((512, 288))) for f in files])).permute(0, 3, 1, 2)
    net = network().to(dev)
    path = os.path.join(folder, "painter.pt")
    if os.path.exists(path) and os.environ.get("GO_ON"):
        net.load_state_dict(torch.load(path, map_location=dev, weights_only=True))
    best = torch.optim.Adam(net.parameters(), 1e-3)
    start, i, n = time.time(), 0, int(os.environ.get("BATCH", 4))
    while True:
        done = (time.time() - start) / (minutes * 60)
        if done >= 1:
            break
        for group in best.param_groups:
            group["lr"] = float(os.environ.get("RATE", 1.5e-3)) * (0.5 + 0.5 * np.cos(np.pi * done)) + 2e-5
        x = data[torch.randint(0, len(data), (n,))].to(dev).float() / 255
        a, b = int(torch.randint(0, 33, ())), int(torch.randint(0, 257, ()))
        x = x[..., a:a + 256, b:b + 256]
        if torch.rand(()) < 0.5:
            x = x.flip(3)
        which = torch.arange(n, device=dev).add(i * n) % len(STYLES)
        s = F.one_hot(which, len(STYLES)).float()
        o = net(x, s)
        seen = look(o)
        with torch.no_grad():
            was = look(x)[2]
        content = ((seen[2] - was) ** 2).mean((1, 2, 3)) / was.var((1, 2, 3))
        style = 0
        for k in range(4):
            g = goals[k][which]
            style = style + share[k] * ((gram(seen[k]) - g) ** 2).sum((1, 2)) / (g ** 2).sum((1, 2))
        smooth = (o[..., 1:] - o[..., :-1]).abs().mean() + (o[..., 1:, :] - o[..., :-1, :]).abs().mean()
        loss = content.mean() + float(os.environ.get("STYLE", 3)) * (style * strong[which]).mean() + 0.15 * smooth
        # a game moves: a little noise in the picture must not change the painting
        if i % 2:
            loss = loss + 12 * ((net((x + torch.randn_like(x) * 0.03).clamp(0, 1), s) - o) ** 2).mean()
        best.zero_grad()
        loss.backward()
        nn.utils.clip_grad_norm_(net.parameters(), 5.0)
        best.step()
        i += 1
        if i % 200 == 0:
            print(i, f"content {content.mean().item():.2f} style {style.mean().item():.2f} smooth {smooth.item():.3f}, {time.time() - start:.0f} s", flush=True)
    torch.save(net.state_dict(), path)
    print(i, "steps")
    show(folder, net, dev)
    net.write(os.path.join(folder, "painter.onnx"))


def show(folder, net, dev):
    """check.jpg: a few pictures, each as it was and in the four styles"""
    import torch
    files = sorted(glob.glob(os.path.join(folder, "train", "*.jpg")))
    pick = [f for f in files if "sea" in f][5:400:130] + [f for f in files if "inn0" in f][3:4] + [f for f in files if "v_" in f][30::75][:3]
    sheet = Image.new("RGB", (480 * 5, 270 * len(pick)))
    for r, f in enumerate(pick):
        im = Image.open(f).convert("RGB").resize((480, 272))
        sheet.paste(im, (0, r * 270))
        x = torch.from_numpy(np.asarray(im, "f4") / 255).permute(2, 0, 1)[None].to(dev)
        for c in range(4):
            with torch.no_grad():
                o = net(x, torch.eye(4, device=dev)[c:c + 1])[0].permute(1, 2, 0).cpu().numpy()
            sheet.paste(Image.fromarray((o * 255).astype("u1")), (480 * (c + 1), r * 270))
    sheet.save(os.path.join(folder, "check.jpg"), quality=90)


if __name__ == "__main__":
    what, folder = sys.argv[1], sys.argv[2]
    if what == "styles":
        draw_styles(folder)
    if what == "train":
        train(folder, float(sys.argv[3]) if len(sys.argv) > 3 else 60)
    if what == "write":
        import torch
        net = network()
        net.load_state_dict(torch.load(os.path.join(folder, "painter.pt"), map_location="cpu", weights_only=True))
        net.write(os.path.join(HERE, "..", "..", "source", "GMONNX_gml", "datafiles", "onnx", "painter.onnx"))
