"""Trains the demo's two models that listen. Their input is what onnx_tensor_mel makes with its default options and hop_size 256, at 16 kHz.

    python tools/py/train_sounds.py sounds [minutes]               datafiles/onnx/sounds.onnx, which game sound is it: [1,40,63] -> [1,9]
    python tools/py/train_sounds.py speak <folder of Piper voices>  _dl/wake.npz: voices that say "open sesame" and other things
    python tools/py/train_sounds.py wake [minutes]                 datafiles/onnx/wake.onnx, "open sesame" or not: [1,40,94] -> [1,1]

The sounds are made with numpy. The voices are Piper's en_GB-vctk-medium (109 speakers, VCTK Corpus, University of Edinburgh, CC BY 4.0),
en_US-joe-medium (CC0) and en_US-kristin-medium (public domain): GMPiper's datafiles/piper has them.
"""
import json, os, sys, time, wave
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
ROOT = os.path.dirname(os.path.dirname(HERE))
ONNX = os.path.join(ROOT, "source", "GMONNX_gml", "datafiles", "onnx")
WAKE = os.path.join(ROOT, "_dl", "wake.npz")
RATE = 16000
NAMES = ["clap", "whistle", "bell", "siren", "laser", "explosion", "coin", "knock", "nothing"]


# ---- sounds made with numpy ------------------------------------------------------------------------------------------------------
def band(r, n, low, high):
    """Noise between two frequencies"""
    f = np.fft.rfft(r.standard_normal(n))
    hz = np.fft.rfftfreq(n, 1 / RATE)
    f *= 1 / (1 + (low / np.maximum(hz, 1)) ** 6) / (1 + (hz / high) ** 6)
    x = np.fft.irfft(f, n)
    return x / (np.abs(x).max() + 1e-9)


def tone(hz, shape=0.0, phase=0.0):
    p = phase + 2 * np.pi * np.cumsum(hz) / RATE
    s = np.sin(p)
    return s * (1 - shape) + np.tanh(s * 8) * shape


def fade(n, rise, fall):
    t = np.arange(n) / RATE
    return np.minimum(1, t / rise) * np.minimum(1, (n / RATE - t) / fall)


def clap(r):
    out, at = np.zeros(int(RATE * 0.35)), 0
    low, high = r.uniform(600, 1300), r.uniform(2200, 5000)
    for k in range(r.integers(2, 5)):
        n = int(RATE * r.uniform(0.06, 0.2))
        t = np.arange(n) / RATE
        hit = band(r, n, low, high) * np.exp(-t / r.uniform(0.004, 0.012 if k < 3 else 0.03)) * r.uniform(0.6, 1)
        n = min(n, len(out) - at)
        out[at:at + n] += hit[:n]
        at += int(RATE * r.uniform(0.004, 0.013))
    return out


def whistle(r):
    n = int(RATE * r.uniform(0.25, 0.85))
    t = np.linspace(0, 1, n)
    hz = r.uniform(900, 2600) * 2 ** (r.uniform(-0.5, 0.5) * t + r.uniform(-0.25, 0.25) * np.sin(np.pi * t * r.uniform(0.5, 2.5))) * (1 + 0.01 * np.sin(t * r.uniform(5, 40)))
    return (tone(hz) + 0.08 * tone(hz * 2) + 0.05 * band(r, n, 900, 5000)) * fade(n, 0.03, 0.06)


def bell(r):
    n, base = int(RATE * 0.95), r.uniform(350, 1500)
    t = np.arange(n) / RATE
    out = sum(a * np.sin(2 * np.pi * base * k * t * r.uniform(0.99, 1.01) + r.uniform(0, 6)) * np.exp(-t / (r.uniform(0.25, 0.9) / k ** 0.6))
              for k, a in ((0.5, 0.4), (1, 1), (1.19, 0.5), (1.5, 0.35), (2, 0.6), (2.74, 0.35), (3.76, 0.25), (5.4, 0.15)) if base * k < 7500)
    return out * np.minimum(1, t / 0.002)


def siren(r):
    n = int(RATE * r.uniform(0.8, 1.0))
    t, low, high, speed = np.arange(n) / RATE, r.uniform(450, 750), r.uniform(1000, 1700), r.uniform(0.6, 4)
    s = np.sin(2 * np.pi * speed * t + r.uniform(0, 6))
    if r.random() < 0.4:  # two tones
        s = np.sign(s)
    return tone(low + (high - low) * (s * 0.5 + 0.5), r.uniform(0.2, 0.8)) * fade(n, 0.03, 0.03)


def laser(r):
    n = int(RATE * r.uniform(0.1, 0.35))
    t = np.arange(n) / RATE
    hz = r.uniform(120, 400) + r.uniform(2000, 5000) * np.exp(-t / r.uniform(0.025, 0.09))
    return tone(hz, r.uniform(0.1, 0.9)) * np.exp(-t / r.uniform(0.08, 0.2)) * fade(n, 0.002, 0.02)


def explosion(r):
    n = int(RATE * r.uniform(0.7, 1.0))
    t = np.arange(n) / RATE
    boom = band(r, n, 30, r.uniform(150, 500)) + 0.35 * band(r, n, 200, r.uniform(1200, 4000)) * np.exp(-t / 0.15)
    return np.tanh(boom * 2.5) * np.exp(-t / r.uniform(0.2, 0.5)) * np.minimum(1, t / 0.004)


def coin(r):
    a, b, shape = int(RATE * r.uniform(0.05, 0.1)), int(RATE * r.uniform(0.3, 0.7)), r.uniform(0.3, 1)
    low = r.uniform(750, 1500)
    high = low * r.choice([1.26, 1.335, 1.5])
    t = np.arange(b) / RATE
    return np.concatenate([tone(np.full(a, low), shape), tone(np.full(b, high), shape) * np.exp(-t / r.uniform(0.1, 0.3))]) * fade(a + b, 0.002, 0.02)


def knock(r):
    out, at, hz = np.zeros(RATE), 0, r.uniform(120, 380)
    gap = r.uniform(0.12, 0.26)
    for _ in range(r.integers(1, 5)):
        n = int(RATE * 0.1)
        t = np.arange(n) / RATE
        hit = (np.sin(2 * np.pi * hz * t) + 0.6 * np.sin(2 * np.pi * hz * 2.3 * t)) * np.exp(-t / r.uniform(0.012, 0.03)) + 0.5 * band(r, n, 100, 1500) * np.exp(-t / 0.006)
        if at + n > len(out):
            break
        out[at:at + n] += hit * r.uniform(0.7, 1)
        at += int(RATE * gap * r.uniform(0.9, 1.1))
    return out[:min(len(out), at + int(RATE * 0.1))]


def nothing(r):
    n, kind = RATE, r.integers(0, 4)
    if kind == 0:
        return np.zeros(n)
    if kind == 1:
        return band(r, n, r.uniform(20, 400), r.uniform(600, 7000))
    if kind == 2:  # a machine
        return tone(np.full(n, r.uniform(50, 200)), r.uniform(0, 1)) * 0.5 + 0.2 * band(r, n, 50, 2000)
    out = np.zeros(n)      # steps in grass, wind
    for _ in range(r.integers(1, 4)):
        m, at = int(RATE * 0.2), r.integers(0, n - int(RATE * 0.2))
        out[at:at + m] += band(r, m, 300, 6000) * np.hanning(m)
    return out


def sound(kind, r):
    x = globals()[kind](r)
    return x / (np.abs(x).max() + 1e-9)


def place(x, n, r, most_lost=0.0):
    """Somewhere in a window of n samples, with an echo, background noise and any loudness"""
    if r.random() < 0.6:
        m = int(RATE * r.uniform(0.05, 0.35))
        echo = r.standard_normal(m) * np.exp(-np.arange(m) / (m / 4)) * r.uniform(0.02, 0.15)
        echo[0] = 1
        size = 2 ** int(np.ceil(np.log2(len(x) + m)))
        x = np.fft.irfft(np.fft.rfft(x, size) * np.fft.rfft(echo, size), size)[:len(x) + m // 2]
    out = np.zeros(n)
    first = -int(len(x) * most_lost)
    at = r.integers(first, max(first + 1, n - int(len(x) * (1 - most_lost)) + 1))
    a, b = max(at, 0), min(n, at + len(x))
    out[a:b] = x[a - at:b - at]
    clean = r.random() < 0.35    # a file: digital silence around the sound. Without such examples the network is unsure about them
    if clean:
        return (out / (np.abs(out).max() + 1e-4) * 10 ** -r.uniform(0.05, 1.6) + r.choice([0, 1e-5, 1e-4]) * r.standard_normal(n)).astype("f4")
    loud = np.sqrt((out ** 2).mean()) + 1e-4
    out += band(r, n, r.uniform(20, 300), r.uniform(1500, 7900)) * loud * 10 ** -r.uniform(0.2, 2.5)
    return (out / (np.abs(out).max() + 1e-4) * 10 ** -r.uniform(0.05, 1.6) + r.standard_normal(n) * 10 ** -r.uniform(3, 4.5)).astype("f4")


def save_wav(path, x):
    with wave.open(path, "wb") as w:
        w.setnchannels(1), w.setsampwidth(2), w.setframerate(RATE)
        w.writeframes((np.clip(x, -1, 1) * 32767).astype("<i2").tobytes())


# ---- the network -----------------------------------------------------------------------------------------------------------------
def build(classes):
    import torch
    from torch import nn

    class Ears(nn.Module):
        def __init__(self):
            super().__init__()
            self.start = nn.BatchNorm1d(40)
            self.convs = nn.ModuleList([nn.Conv1d(40, 32, 5, 1, 2), nn.Conv1d(32, 40, 5, 2, 2), nn.Conv1d(40, 48, 5, 2, 2), nn.Conv1d(48, 64, 5, 2, 2)])
            self.norms = nn.ModuleList(nn.BatchNorm1d(c.out_channels) for c in self.convs)
            self.drop, self.end = nn.Dropout(0.2), nn.Linear(128, classes)

        def forward(self, x):
            x = self.start(x)
            for c, n in zip(self.convs, self.norms):
                x = torch.relu(n(c(x)))
            return self.end(self.drop(torch.cat([x.mean(-1), x.amax(-1)], 1)))

    return Ears()


def write(net, name, columns, output, last, description, metadata):
    from onnx_write import Graph, conv, norm, linear
    g = Graph(name)
    x = norm(g, g.input("mel", "f4", ["batch", 40, columns]), net.start)
    for c, n in zip(net.convs, net.norms):
        x = g.op("Relu", [norm(g, conv(g, x, c), n)])
    x = g.op("Concat", [g.op("ReduceMean", [x], axes=[-1], keepdims=0), g.op("ReduceMax", [x], axes=[-1], keepdims=0)], axis=1)
    x = linear(g, x, net.end)
    g.output(g.op("Softmax", [x], axis=-1) if last == "softmax" else g.op("Sigmoid", [x]), output, "f4", ["batch", net.end.out_features])
    path = os.path.join(ONNX, name + ".onnx")
    open(path, "wb").write(g.model(description=description, metadata={"input": "log mel bands: 16000 Hz, fft 512, hop 256, 40 bands", **metadata}))
    print(path, os.path.getsize(path), "bytes")


def ears():
    import torch, torchaudio
    torch.manual_seed(1)
    torch.set_num_threads(int(os.environ.get("THREADS", 4)))
    mel = torchaudio.transforms.MelSpectrogram(RATE, n_fft=512, hop_length=256, n_mels=40)
    return torch, lambda x: torch.log(mel(torch.from_numpy(np.ascontiguousarray(x))).clamp(min=1e-6))


def fit(torch, net, minutes, batch, loss_of, report):
    best = torch.optim.AdamW(net.parameters(), 3e-3, weight_decay=1e-3)
    start, i = time.time(), 0
    while True:
        done = (time.time() - start) / (minutes * 60)
        if done >= 1:
            break
        for group in best.param_groups:
            group["lr"] = 3e-3 * (0.5 + 0.5 * np.cos(np.pi * done)) + 2e-5
        x, y = batch()
        a, b = torch.randint(0, 36, (1,)).item(), torch.randint(0, x.shape[-1] - 8, (1,)).item()  # hide a few bands and moments
        if i % 2:
            x = x.clone()
            x[:, a:a + 4] = x.mean()
            x[:, :, b:b + 6] = x.mean()
        loss = loss_of(net(x), y)
        best.zero_grad()
        loss.backward()
        best.step()
        i += 1
        if i % 200 == 0:
            print(i, f"loss {loss.item():.4f}, {time.time() - start:.0f} s", flush=True)
            net.eval()
            report()
            net.train()
    net.eval()
    print(i, "steps")
    report()


def train_sounds(minutes):
    torch, mel = ears()
    r = np.random.default_rng(11)

    def make(n, r):
        kinds = r.integers(0, len(NAMES), n)
        return mel(np.stack([place(sound(NAMES[k], r), RATE, r, 0.1) for k in kinds])), torch.from_numpy(kinds)

    print("making sounds", flush=True)
    x, y = make(7000, r)
    tx, ty = make(900, np.random.default_rng(99))
    net = build(len(NAMES))

    def report():
        with torch.no_grad():
            p = net(tx).argmax(1)
        print("   new sounds:", f"{(p == ty).float().mean() * 100:.1f} % right;", ", ".join(f"{n} {(p == ty)[ty == k].float().mean() * 100:.0f}" for k, n in enumerate(NAMES)), flush=True)

    def batch():
        at = torch.randint(0, len(x), (64,))
        return x[at], y[at]

    fit(torch, net, minutes, batch, torch.nn.functional.cross_entropy, report)
    write(net, "sounds", 63, "chances", "softmax", "Which sound is it, in one second", {"labels": ",".join(NAMES), "licence": "MIT, GMONNX", "trained_on": "sounds made with numpy, tools/py/train_sounds.py"})
    # the sounds of the demo: not from the training set
    r = np.random.default_rng(2026)
    os.makedirs(os.path.join(ONNX, "sounds"), exist_ok=True)
    for n in NAMES[:-1]:
        s = sound(n, r) * 0.7
        save_wav(os.path.join(ONNX, "sounds", n + ".wav"), s)


# ---- "open sesame" ---------------------------------------------------------------------------------------------------------------
SAY = ["ˈəʊpən sˈɛsəmi", "ˈoʊpən sˈɛsəmi", "ˈoʊpən sˈɛsəmi.", "ˈəʊpən sˈɛsəmi!", "ˈoʊpən, sˈɛsəmi"]
CLOSE = ["ˈoʊpən", "sˈɛsəmi", "ˈoʊpən ðə dˈɔːɹ", "ˈəʊpən ðə wˈɪndəʊ", "klˈoʊz sˈɛsəmi", "ˈoʊpən sˈʌmθɪŋ", "ˈoʊpən sˈɛvənti", "sˈɛsəmi stɹˈiːt", "ˈoʊpən sˈiːzən", "ˈoʊvɚ ðə sˈiː",
         "hˈoʊpɪŋ sˈɛləmi", "ˈəʊpən sˈɜːfɪs", "ðə sˈɛsəmi bˈʌn", "ˈoʊpən ænd ʃˈʌt", "wiː ɑːɹ ˈoʊpən", "ˈoʊnli sˈɛvən", "ˈoʊpən ˈɛnəmi", "ˈɛnəmi sˈɛsəmi", "hɛlˈoʊ ðˈɛɹ", "ˈoʊpən jʊɹ ˈaɪz"]


def babble(r):
    """Words of no language"""
    first = ["b", "d", "f", "h", "k", "l", "m", "n", "p", "ɹ", "s", "t", "v", "w", "z", "ʃ", "ð", "θ", "st", "pl", "kɹ", ""]
    heart, last = ["æ", "ɛ", "ɪ", "ɒ", "ʌ", "iː", "uː", "ɔː", "ɑː", "eɪ", "aɪ", "oʊ", "aʊ", "ə"], ["n", "t", "k", "s", "m", "l", "d", "z", "ŋ", "", "", ""]
    return " ".join("ˈ" * (k == 0 or r.random() < 0.5) + "".join(r.choice(first) + r.choice(heart) + r.choice(last) for _ in range(r.integers(1, 4))) for k in range(r.integers(1, 5)))


def speak(folder):
    import onnxruntime, torch, torchaudio
    r = np.random.default_rng(4)
    o = onnxruntime.SessionOptions()
    o.intra_op_num_threads = int(os.environ.get("THREADS", 4))
    down = torchaudio.transforms.Resample(22050, RATE)
    clips, right, who = [], [], []
    start = time.time()
    for name, speakers, each in (("en_GB-vctk-medium", 109, 11), ("en_US-joe-medium", 1, 60), ("en_US-kristin-medium", 1, 60)):
        ids = json.load(open(os.path.join(folder, name + ".onnx.json"), encoding="utf-8"))["phoneme_id_map"]
        s = onnxruntime.InferenceSession(os.path.join(folder, name + ".onnx"), o, providers=["CPUExecutionProvider"])
        for speaker in range(speakers):
            for k in range(each):
                yes = k % 11 < 5
                text = SAY[r.integers(0, len(SAY))] if yes else CLOSE[r.integers(0, len(CLOSE))] if r.random() < 0.6 else babble(r)
                seq = [1, 0]
                for c in text:
                    if c in ids:
                        seq += ids[c] + [0]
                seq.append(2)
                feeds = {"input": np.array([seq], "i8"), "input_lengths": np.array([len(seq)], "i8"),
                         "scales": np.array([r.uniform(0.3, 0.9), r.uniform(0.85, 1.35), r.uniform(0.3, 0.9)], "f4")}
                if speakers > 1:
                    feeds["sid"] = np.array([speaker], "i8")
                x = down(torch.from_numpy(s.run(None, feeds)[0].reshape(-1).astype("f4"))).numpy()
                loud = np.flatnonzero(np.abs(x) > 0.02 * np.abs(x).max())
                clips.append((x[loud[0]:loud[-1] + 1] / np.abs(x).max()).astype("f2"))
                right.append(yes)
                who.append(speaker if speakers > 1 else 200 + len(name))
            if speaker % 10 == 9:
                print(name, speaker + 1, f"{len(clips)} clips, {time.time() - start:.0f} s", flush=True)
    ends = np.cumsum([len(c) for c in clips])
    np.savez(WAKE, sound=np.concatenate(clips), ends=ends, right=np.array(right), who=np.array(who))
    print(len(clips), "clips,", sum(right), "say it, on average", np.mean([len(c) for c, y in zip(clips, right) if y]) / RATE, "s")


def train_wake(minutes):
    torch, mel = ears()
    d = np.load(WAKE)
    clips = [c.astype("f4") for c in np.split(d["sound"], d["ends"][:-1])]
    right, who = d["right"], d["who"]
    held = np.isin(who, np.arange(100, 109))      # nine speakers it never hears
    yes, no = np.flatnonzero(right & ~held), np.flatnonzero(~right & ~held)
    n = int(RATE * 1.5)
    r = np.random.default_rng(12)

    def example(good, pool_yes, pool_no, r):
        if good:
            return place(clips[r.choice(pool_yes)], n, r)
        k = r.random()
        if k < 0.2:
            return place(sound(NAMES[r.integers(0, len(NAMES))], r), n, r, 0.3)
        c = clips[r.choice(pool_no)]
        if k < 0.35:  # only half of it: too early to say
            c = clips[r.choice(pool_yes)]
            c = c[:int(len(c) * r.uniform(0.3, 0.6))] if r.random() < 0.5 else c[int(len(c) * r.uniform(0.4, 0.6)):]
        elif k < 0.6:  # people who talk on
            c = np.concatenate([c, np.zeros(int(RATE * r.uniform(0, 0.2)), "f4"), clips[r.choice(pool_no)]])
            at = r.integers(0, max(1, len(c) - n + 1))
            c = c[at:at + n]
        return place(c[:n], n, r)

    def make(count, a, b, r):
        good = r.random(count) < 0.45
        return mel(np.stack([example(g, a, b, r) for g in good])), torch.from_numpy(good.astype("f4"))[:, None]

    print("making examples", flush=True)
    x, y = make(9000, yes, no, r)
    tx, ty = make(900, np.flatnonzero(right & held), np.flatnonzero(~right & held), np.random.default_rng(98))
    net = build(1)

    def report():
        with torch.no_grad():
            p = torch.sigmoid(net(tx))
        print(f"   speakers it never heard: finds {(p > 0.8)[ty > 0.5].float().mean() * 100:.1f} % of the 'open sesame's, and {(p > 0.8)[ty < 0.5].float().mean() * 100:.2f} % of the others by mistake", flush=True)

    def batch():
        at = torch.randint(0, len(x), (64,))
        return x[at], y[at]

    fit(torch, net, minutes, batch, torch.nn.functional.binary_cross_entropy_with_logits, report)
    credit = "Trained with voices of VCTK Corpus, University of Edinburgh, CC BY 4.0, through Piper's en_GB-vctk-medium (based on Hi-Fi TTS, NVIDIA Corporation, CC BY 4.0); en_US-joe (CC0); en_US-kristin (public domain)"
    write(net, "wake", 94, "chance", "sigmoid", "Did somebody say: open sesame? In 1.5 seconds", {"licence": "MIT, GMONNX", "credit": credit})
    # the demo's recordings: two speakers that it never heard, words around it
    os.makedirs(os.path.join(ONNX, "sounds"), exist_ok=True)
    r = np.random.default_rng(7)
    for k, speaker in enumerate((101, 106)):
        mine, a, b = who == speaker, None, []
        others = np.flatnonzero(mine & ~right)
        quiet = lambda s: np.zeros(int(RATE * s), "f4")
        line = np.concatenate([quiet(0.3), clips[others[0]], quiet(0.6), clips[others[1]], quiet(0.7), clips[np.flatnonzero(mine & right)[0]], quiet(1.0), clips[others[2]], quiet(0.4)])
        save_wav(os.path.join(ONNX, "sounds", f"voice{k + 1}.wav"), line * 0.6 + r.standard_normal(len(line)) * 0.002)


if __name__ == "__main__":
    what = sys.argv[1]
    if what == "speak":
        speak(sys.argv[2])
    if what == "sounds":
        train_sounds(float(sys.argv[2]) if len(sys.argv) > 2 else 8)
    if what == "wake":
        train_wake(float(sys.argv[2]) if len(sys.argv) > 2 else 10)
