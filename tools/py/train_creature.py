"""Trains the demo's game model: creatures that swim to food and around rocks. Nobody shows them how: they live in a small simulated
world that PyTorch can differentiate, so every bump and every metre towards the food tells the network what to change.

    python tools/py/train_creature.py [minutes]      datafiles/onnx/creature.onnx

The world is the one of the demo page (OnnxPageCreatures): change both together.
Inputs per creature (12): 7 feelers, from 1 = nothing near to 0 = touching, then where the food is (ahead, to the right, how near),
its own speed and turn. Outputs (2): turn and thrust, -1 to 1.
"""
import math, os, sys, time
import torch

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from onnx_write import Graph, linear

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "source", "GMONNX_gml", "datafiles", "onnx", "creature.onnx")

W, H, DT = 1240.0, 560.0, 1 / 30
FEELERS = torch.deg2rad(torch.tensor([-75.0, -45, -20, 0, 20, 45, 75]))
REACH, RADIUS, ROCKS = 140.0, 9.0, 9
WORLDS, CREATURES, STEPS = 24, 10, 60
torch.manual_seed(5)
torch.set_num_threads(int(os.environ.get("THREADS", 4)))
brain = torch.nn.Sequential(torch.nn.Linear(12, 32), torch.nn.Tanh(), torch.nn.Linear(32, 32), torch.nn.Tanh(), torch.nn.Linear(32, 2), torch.nn.Tanh())


def spots(rocks, radii, n):
    """Places that are not in a rock"""
    q = torch.rand(len(rocks), n, 30, 2) * torch.tensor([W - 60, H - 60]) + 30
    free = ((q[:, :, :, None] - rocks[:, None, None]).norm(dim=-1) > radii[:, None, None] + 26).all(-1)
    return torch.gather(q, 2, free.float().argmax(-1)[..., None, None].expand(-1, -1, 1, 2))[:, :, 0]


class World:
    def __init__(self):
        self.rocks = torch.rand(WORLDS, ROCKS, 2) * torch.tensor([W - 200, H - 160]) + torch.tensor([100.0, 80])
        self.radii = torch.rand(WORLDS, ROCKS) * 32 + 26
        self.p, self.food = spots(self.rocks, self.radii, CREATURES), spots(self.rocks, self.radii, CREATURES)
        self.angle = torch.rand(WORLDS, CREATURES) * 2 * math.pi
        self.speed, self.turn = torch.rand(WORLDS, CREATURES) * 120, torch.zeros(WORLDS, CREATURES)
        self.meals = self.bumps = 0

    def feel(self):
        a = self.angle[..., None] + FEELERS
        d = torch.stack([a.cos(), a.sin()], -1)
        to = self.rocks[:, None] - self.p[:, :, None]
        along = torch.einsum("bcfk,bcrk->bcfr", d, to)
        off2 = (to ** 2).sum(-1)[:, :, None] - along ** 2
        inside = (self.radii[:, None, None] + RADIUS) ** 2 - off2
        hit = torch.where((inside > 0) & (along > 0), (along - inside.clamp(min=1e-3).sqrt()).clamp(min=0), REACH).amin(-1)
        for k, size in ((0, W), (1, H)):
            v, q = d[..., k], self.p[..., k, None]
            safe = torch.where(v.abs() < 1e-4, 1e-4, v)
            hit = torch.minimum(hit, torch.where(v > 0, (size - RADIUS - q) / safe, (RADIUS - q) / safe).clamp(0, REACH))
        return (hit / REACH).clamp(max=1)

    def step(self):
        to = self.food - self.p
        far = (to ** 2).sum(-1).add(1e-4).sqrt()
        c, s = self.angle.cos(), self.angle.sin()
        ahead, right = (to[..., 0] * c + to[..., 1] * s) / far, (-to[..., 0] * s + to[..., 1] * c) / far
        feelers = self.feel()
        act = brain(torch.cat([feelers, torch.stack([ahead, right, (-far / 200).exp(), self.speed / 160, self.turn / 4], -1)], -1))
        self.turn = self.turn + (act[..., 0] * 4 - self.turn) * 0.35
        self.speed = self.speed + ((act[..., 1] * 0.5 + 0.5) * 160 - self.speed) * 0.12
        self.angle = self.angle + self.turn * DT
        p = self.p + torch.stack([self.angle.cos(), self.angle.sin()], -1) * (self.speed * DT)[..., None]
        d = p[:, :, None] - self.rocks[:, None]
        n = (d ** 2).sum(-1).add(1e-4).sqrt()
        deep = self.radii[:, None] + RADIUS - n
        p = p + (d / n[..., None] * deep.clamp(min=0)[..., None]).sum(2)
        q = torch.stack([p[..., 0].clamp(RADIUS, W - RADIUS), p[..., 1].clamp(RADIUS, H - RADIUS)], -1)
        bump = ((deep > 0).any(-1) | (q != p).any(-1)).detach()
        self.p = q
        self.speed = torch.where(bump, self.speed * 0.6, self.speed)
        near = (self.food - self.p).pow(2).sum(-1).add(1e-4).sqrt()
        wall = torch.minimum(torch.minimum(q[..., 0], W - q[..., 0]), torch.minimum(q[..., 1], H - q[..., 1]))
        loss = near / 100 + torch.nn.functional.relu(deep + 16).pow(2).sum(-1) / 220 + torch.nn.functional.relu(26 - wall).pow(2) / 500 + self.turn.pow(2) * 0.004
        ate = (near < RADIUS + 11).detach()
        if ate.any():
            self.food = torch.where(ate[..., None], spots(self.rocks, self.radii, CREATURES), self.food)
        self.meals += int(ate.sum())
        self.bumps += int(bump.sum())
        return loss.mean()

    def cut(self):
        for k in ("p", "angle", "speed", "turn"):
            setattr(self, k, getattr(self, k).detach())


def main():
    minutes = float(sys.argv[1]) if len(sys.argv) > 1 else 8
    optimizer = torch.optim.Adam(brain.parameters(), 3e-3)
    start, i, world = time.time(), 0, None
    while True:
        done = (time.time() - start) / (minutes * 60)
        if done >= 1:
            break
        for group in optimizer.param_groups:
            group["lr"] = 3e-3 * (1 - done) + 2e-4
        if i % 5 == 0:  # a new world, after 10 seconds in the old one
            world = World()
        world.cut()
        loss = sum(world.step() for _ in range(STEPS)) / STEPS
        optimizer.zero_grad()
        loss.backward()
        torch.nn.utils.clip_grad_norm_(brain.parameters(), 0.5)
        optimizer.step()
        i += 1
        if i % 25 == 0:
            each = WORLDS * CREATURES
            print(i, f"loss {loss.item():.3f}, per creature in 10 s: {world.meals / each:.2f} meals, {world.bumps / each:.1f} steps in a rock, {time.time() - start:.0f} s", flush=True)
    with torch.no_grad():
        world = World()
        for _ in range(900):
            world.step()
    print(f"30 seconds in a new world: {world.meals / WORLDS / CREATURES:.2f} meals and {world.bumps / WORLDS / CREATURES:.2f} steps in a rock per creature")
    g = Graph("creature")
    x = g.input("senses", "f4", ["creatures", 12])
    for layer in brain:
        x = linear(g, x, layer) if isinstance(layer, torch.nn.Linear) else g.op("Tanh", [x])
    g.output(x, "actions", "f4", ["creatures", 2])
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    open(OUT, "wb").write(g.model(description="Swims to food and around rocks", metadata={"licence": "MIT, GMONNX", "inputs": "7 feelers, food ahead, food right, food near, speed, turn"}))
    print(OUT, os.path.getsize(OUT), "bytes")


main()
