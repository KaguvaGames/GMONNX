"""Trains the demo's picture models on made-up 3D scenes (scenes.py): small networks that show how the extension works, at home in
such scenes and not in photos. For photos, see docs/MODELS.md.

    python tools/py/train_pictures.py data [scenes]     _dl/scenes.npz: the training pictures
    python tools/py/train_pictures.py scene [minutes]   datafiles/onnx/cutout.onnx and depth.onnx: [1,3,128,128] -> [1,1,128,128]
    python tools/py/train_pictures.py style [minutes]   datafiles/onnx/style.onnx: any size that 4 divides, and a style from 0 to 1
"""
import os, sys, time
import numpy as np
import torch
from torch import nn
from torch.nn import functional as F

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from onnx_write import Graph, conv, norm
from scenes import scene

ROOT = os.path.dirname(os.path.dirname(HERE))
ONNX = os.path.join(ROOT, "source", "GMONNX_gml", "datafiles", "onnx")
DATA = os.path.join(ROOT, "_dl", "scenes.npz")
torch.manual_seed(3)
torch.set_num_threads(int(os.environ.get("THREADS", 4)))


def data(n):
    from concurrent.futures import ProcessPoolExecutor
    rgb, depth, mask = np.zeros((n, 3, 128, 128), "u1"), np.zeros((n, 128, 128), "f2"), np.zeros((n, 128, 128), "u1")
    start = time.time()
    with ProcessPoolExecutor(3) as pool:
        for i, (a, b, c) in enumerate(pool.map(scene, range(1000, 1000 + n), chunksize=8)):
            rgb[i], depth[i], mask[i] = np.round(a.transpose(2, 0, 1) * 255), b, c > 0.5
            if i % 250 == 249:
                print(i + 1, f"{time.time() - start:.0f} s", flush=True)
    np.savez(DATA, rgb=rgb, depth=depth, mask=mask)


def load():
    d = np.load(DATA)
    return torch.from_numpy(d["rgb"]), torch.from_numpy(d["depth"].astype("f4")), torch.from_numpy(d["mask"])


class Block(nn.Module):
    def __init__(self, a, b, stride=1):
        super().__init__()
        self.conv, self.norm = nn.Conv2d(a, b, 3, stride, 1, bias=False), nn.BatchNorm2d(b)

    def forward(self, x):
        return F.relu(self.norm(self.conv(x)))

    def write(self, g, x):
        return g.op("Relu", [norm(g, conv(g, x, self.conv), self.norm)])


def up(x):
    return F.interpolate(x, scale_factor=2, mode="nearest")


def write_up(g, x):
    return g.op("Resize", [x, "", g.const(np.array([1, 1, 2, 2], "f4"))], mode="nearest", coordinate_transformation_mode="asymmetric", nearest_mode="floor")


class Unet(nn.Module):
    """One body, two answers: what belongs to a thing, and how near everything is. Most of the work is done at half the size"""
    W = (16, 24, 40, 56)

    def __init__(self):
        super().__init__()
        w = self.W
        self.fine, self.first = Block(3, 8), Block(3, w[0], 2)
        self.down = nn.ModuleList(nn.Sequential(Block(w[i], w[i + 1], 2), Block(w[i + 1], w[i + 1])) for i in range(3))
        self.rise = nn.ModuleList(Block(w[i + 1] + w[i], w[i]) for i in range(3))
        self.join, self.last = Block(w[0] + 8, 12), nn.Conv2d(12, 2, 3, 1, 1)

    def forward(self, x):
        fine, x, skips = self.fine(x), self.first(x), []
        for d in self.down:
            skips.append(x)
            x = d(x)
        for i in (2, 1, 0):
            x = self.rise[i](torch.cat([up(x), skips[i]], 1))
        return self.last(self.join(torch.cat([up(x), fine], 1)))

    def write(self, name, channel, output, description):
        g, skips = Graph(name), []
        x = g.input("image", "f4", [1, 3, 128, 128])
        fine, x = self.fine.write(g, x), self.first.write(g, x)
        for d in self.down:
            skips.append(x)
            for b in d:
                x = b.write(g, x)
        for i in (2, 1, 0):
            x = self.rise[i].write(g, g.op("Concat", [write_up(g, x), skips[i]], axis=1))
        x = self.join.write(g, g.op("Concat", [write_up(g, x), fine], axis=1))
        last = nn.Conv2d(12, 1, 3, 1, 1)
        last.weight, last.bias = nn.Parameter(self.last.weight[channel:channel + 1]), nn.Parameter(self.last.bias[channel:channel + 1])
        x = conv(g, x, last)
        g.output(g.op("Sigmoid" if channel == 0 else "Relu", [x]), output, "f4", [1, 1, 128, 128])
        path = os.path.join(ONNX, name + ".onnx")
        open(path, "wb").write(g.model(description=description, metadata={"licence": "MIT, GMONNX", "trained_on": "made-up scenes, tools/py/scenes.py", "input": "RGB, 0 to 1"}))
        print(path, os.path.getsize(path), "bytes")


def train_scene(minutes):
    rgb, depth, mask = load()
    test = 64
    net = Unet()
    print(sum(p.numel() for p in net.parameters()), "weights", flush=True)
    best = torch.optim.AdamW(net.parameters(), 3e-3, weight_decay=1e-4)
    start, i = time.time(), 0

    def check():
        net.eval()
        with torch.no_grad():
            o = net(rgb[:test].float() / 255)
        m, w = o[:, 0] > 0, mask[:test] > 0
        each = (m & w).sum((1, 2)) / (m | w).sum((1, 2)).clamp(min=1)
        d = depth[:test] * 4
        off = (F.relu(o[:, 1]) - d).abs().mean() / d.mean()
        net.train()
        return f"new scenes: overlap of the cut-out {each.mean():.3f}, depth {off * 100:.1f} % off"

    while True:
        done = (time.time() - start) / (minutes * 60)
        if done >= 1:
            break
        for group in best.param_groups:
            group["lr"] = 3e-3 * (0.5 + 0.5 * np.cos(np.pi * done)) + 3e-5
        at = torch.randint(test, len(rgb), (12,))
        x, d, m = rgb[at].float() / 255, depth[at] * 4, mask[at].float()
        if torch.rand(()) < 0.5:
            x, d, m = x.flip(-1), d.flip(-1), m.flip(-1)
        x = (x * (0.7 + 0.6 * torch.rand(len(at), 3, 1, 1)) + (torch.rand(len(at), 1, 1, 1) - 0.5) * 0.2).clamp(0, 1)
        o = net(x)
        p = torch.sigmoid(o[:, 0])
        dice = 1 - (2 * (p * m).sum((1, 2)) + 1) / (p.sum((1, 2)) + m.sum((1, 2)) + 1)
        near = o[:, 1] - d
        edges = (near[:, 1:] - near[:, :-1]).abs().mean() + (near[..., 1:] - near[..., :-1]).abs().mean()
        loss = F.binary_cross_entropy_with_logits(o[:, 0], m) + dice.mean() + near.abs().mean() * 1.5 + edges * 2
        best.zero_grad()
        loss.backward()
        best.step()
        i += 1
        if i % 100 == 0:
            print(i, f"loss {loss.item():.3f}, {time.time() - start:.0f} s", check() if i % 400 == 0 else "", flush=True)
    print(i, "steps;", check())
    net.eval()
    net.write("cutout", 0, "solid", "How surely each pixel belongs to a thing, and not to ground or sky")
    net.write("depth", 1, "nearness", "How near each pixel is: 4 / distance")


# ---- style --------------------------------------------------------------------------------------------------------------------
def box(x, r):
    return F.avg_pool2d(F.pad(x, [r] * 4, mode="replicate"), 2 * r + 1, 1)


def paint(x, r=4):
    """Kuwahara's filter: each pixel takes the mean of the calmest of the four squares around it. It looks like brush strokes"""
    h = r // 2
    mean, calm = box(x, h), (box(x * x, h) - box(x, h) ** 2).sum(1, keepdim=True)
    both = F.pad(torch.cat([mean, calm], 1), [h] * 4, mode="replicate")
    H, W = x.shape[-2:]
    parts = torch.stack([both[..., a:a + H, b:b + W] for a in (0, 2 * h) for b in (0, 2 * h)])
    pick = parts[:, :, 3:].argmin(0, keepdim=True).expand(1, -1, 3, -1, -1)
    return torch.gather(parts[:, :, :3], 0, pick)[0]


def edges(x):
    g = box((x * torch.tensor([0.3, 0.59, 0.11]).view(1, 3, 1, 1)).sum(1, keepdim=True), 1)
    p = F.pad(g, [1] * 4, mode="replicate")
    return ((p[..., 1:-1, 2:] - p[..., 1:-1, :-2]) ** 2 + (p[..., 2:, 1:-1] - p[..., :-2, 1:-1]) ** 2).sqrt()


def goal(x, style):
    soft = paint(x)
    grey = soft.mean(1, keepdim=True)
    oil = (grey + (soft - grey) * 1.7 - 0.5) * 1.15 + 0.53          # strong colours, warm light
    oil = (oil * torch.tensor([1.06, 1.0, 0.9]).view(1, 3, 1, 1) - edges(soft) * 0.9).clamp(0, 1)
    night = torch.tensor([0.03, 0.05, 0.16]).view(1, 3, 1, 1) + soft ** 1.5 * torch.tensor([0.28, 0.3, 0.55]).view(1, 3, 1, 1)
    glow = (edges(soft) * 5).clamp(0, 1)                           # lines of light in the colour of the thing
    neon = (night + glow * (0.35 + 0.65 * (soft / (soft.amax(1, keepdim=True) + 0.05)) ** 2) * torch.tensor([1.1, 0.95, 1.15]).view(1, 3, 1, 1)).clamp(0, 1)
    return oil * (1 - style) + neon * style


class Style(nn.Module):
    def __init__(self, w=20):
        super().__init__()
        self.a, self.b = nn.Conv2d(3, 12, 5, 1, 2), nn.Conv2d(12, w, 3, 2, 1)
        self.mid = nn.ModuleList(nn.Conv2d(w, w, 3, 1, 1) for _ in range(5))
        self.c, self.d = nn.Conv2d(w + 12, 16, 3, 1, 1), nn.Conv2d(16, 3, 3, 1, 1)
        self.more, self.plus = nn.Parameter(torch.zeros(1, w, 1, 1)), nn.Parameter(torch.zeros(1, w, 1, 1))
        self.more2, self.plus2 = nn.Parameter(torch.zeros(1, 16, 1, 1)), nn.Parameter(torch.zeros(1, 16, 1, 1))
        with torch.no_grad():  # it starts with eyes for edges, and as a network that changes nothing: both save a lot of training
            k = torch.tensor([1., 2., 3., 2., 1.]).view(5, 1) * torch.tensor([-1., -2., 0., 2., 1.]).view(1, 5) / 9
            grey = torch.tensor([0.3, 0.59, 0.11]).view(3, 1, 1)
            for i, f in enumerate((k, -k, k.T, -k.T)):
                self.a.weight[i], self.a.bias[i] = grey * f, 0
            self.d.weight.mul_(0.1), self.d.bias.zero_()

    EDGE = 8  # the picture goes on a little past its border, so that the border looks like the rest

    def forward(self, x, s):
        x = whole = F.pad(x, [self.EDGE] * 4, mode="replicate")
        e = F.relu(self.a(x))
        x = F.relu(self.b(e))
        x = x * (1 + self.more * s) + self.plus * s
        for m in self.mid:
            x = x + F.relu(m(x))
        x = F.relu(self.c(torch.cat([up(x), e], 1)))
        x = self.d(x * (1 + self.more2 * s) + self.plus2 * s) + whole  # it learns only what changes
        return x[..., self.EDGE:-self.EDGE, self.EDGE:-self.EDGE]

    def write(self):
        g = Graph("style")
        x, s = g.input("image", "f4", [1, 3, "height", "width"]), g.input("style", "f4", [1])
        s = g.op("Reshape", [s, g.const(np.array([1, 1, 1, 1], "i8"))])

        def film(x, more, plus):
            k = g.op("Add", [g.op("Mul", [s, g.const(more.detach().numpy())]), g.const(np.float32(1))])
            return g.op("Add", [g.op("Mul", [x, k]), g.op("Mul", [s, g.const(plus.detach().numpy())])])

        k = self.EDGE
        whole = g.op("Pad", [x, g.const(np.array([0, 0, k, k, 0, 0, k, k], "i8"))], mode="edge")
        e = g.op("Relu", [conv(g, whole, self.a)])
        x = film(g.op("Relu", [conv(g, e, self.b)]), self.more, self.plus)
        for m in self.mid:
            x = g.op("Add", [x, g.op("Relu", [conv(g, x, m)])])
        x = g.op("Relu", [conv(g, g.op("Concat", [write_up(g, x), e], axis=1), self.c)])
        x = g.op("Add", [conv(g, film(x, self.more2, self.plus2), self.d), whole])
        x = g.op("Slice", [x, g.const(np.array([k, k], "i8")), g.const(np.array([-k, -k], "i8")), g.const(np.array([2, 3], "i8"))])
        g.output(g.op("Clip", [x, g.const(np.float32(0)), g.const(np.float32(1))]), "painted", "f4", [1, 3, "height", "width"])
        path = os.path.join(ONNX, "style.onnx")
        open(path, "wb").write(g.model(description="style 0: oil paint, 1: neon night", metadata={"licence": "MIT, GMONNX", "input": "RGB, 0 to 1; sizes that 2 divides"}))
        print(path, os.path.getsize(path), "bytes")


def train_style(minutes):
    rgb = load()[0]
    net = Style()
    best = torch.optim.Adam(net.parameters(), 2e-3)
    start, i = time.time(), 0
    while True:
        done = (time.time() - start) / (minutes * 60)
        if done >= 1:
            break
        for group in best.param_groups:
            group["lr"] = 2e-3 * (0.5 + 0.5 * np.cos(np.pi * done)) + 2e-5
        x = rgb[torch.randint(64, len(rgb), (6,))].float() / 255
        if torch.rand(()) < 0.5:  # twice as large, as a game's picture is
            x = F.interpolate(x, size=(192, 192), mode="bilinear")[..., 32:160, 32:160]
        a, b = torch.randint(0, 33, (2,)).tolist()
        x = x[..., a:a + 96, b:b + 96]
        s = torch.randint(0, 2, (len(x), 1, 1, 1)).float()
        with torch.no_grad():
            want = goal(x, s)
        o = net(x, s)
        loss = (o - want).abs().mean() + 2 * (box(o, 2) - box(want, 2)).abs().mean() + (o[..., 1:] - o[..., :-1] - want[..., 1:] + want[..., :-1]).abs().mean()
        best.zero_grad()
        loss.backward()
        best.step()
        i += 1
        if i % 100 == 0:
            print(i, f"loss {loss.item():.4f}, {time.time() - start:.0f} s", flush=True)
    net.eval()
    with torch.no_grad():
        x = rgb[:32].float() / 255
        print(i, "steps;", *(f"style {s}: {(net(x, s).clamp(0, 1) - goal(x, s)).abs().mean() * 255:.1f} of 255 off" for s in (0.0, 1.0)))
    net.write()


if __name__ == "__main__":
    what, amount = sys.argv[1], float(sys.argv[2]) if len(sys.argv) > 2 else None
    os.makedirs(os.path.dirname(DATA), exist_ok=True)
    if what == "data":
        data(int(amount or 3000))
    if what == "scene":
        train_scene(amount or 30)
    if what == "style":
        train_style(amount or 15)
