"""Makes the models and the reference numbers of the self-test: datafiles/onnx/tests.

Python's ONNX Runtime runs the same models on the same inputs; Pillow, torchaudio and ONNX operators are the references of the
helpers. Every number goes into cases.bin, and cases.json says where. Needs numpy, onnxruntime, pillow, torch and torchaudio.

    python tools/py/make_tests.py
"""
import io, json, os, sys, wave
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from onnx_write import Graph, TYPES, blob

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "source", "GMONNX_gml", "datafiles", "onnx", "tests")
rng = np.random.default_rng(7)
data, cases = bytearray(), {"models": [], "helpers": []}


def put(a, name=""):
    shape = list(np.shape(a))  # ascontiguousarray makes [1] of a single number's []
    a = np.ascontiguousarray(a)
    while len(data) % 8:
        data.append(0)
    at = len(data)
    data.extend(a.tobytes())
    return {"name": name, "kind": TYPES[a.dtype.str[1:]], "dims": shape, "at": at, "total": int(a.size)}


# ---- models ----------------------------------------------------------------------------------------------------------------
def basics():
    g = Graph("double_plus_one")
    x = g.input("x", "f4", ["batch", 3])
    g.output(g.op("Add", [g.op("Mul", [x, g.const(np.float32(2))]), g.const(np.float32(1))]), "y", "f4", ["batch", 3])
    return g.model(description="y = 2 x + 1", version=42, metadata={"labels": "cat,dog,ñandú", "empty": "", "author": "GMONNX"})


def convolution():
    g = Graph("small_net")
    r = lambda *s: g.const((rng.standard_normal(s) * 0.4).astype("f4"))
    x = g.input("image", "f4", [1, 3, 32, 32])
    x = g.op("Conv", [x, r(8, 3, 3, 3), r(8)], kernel_shape=[3, 3], pads=[1, 1, 1, 1])
    x = g.op("BatchNormalization", [x, g.const(np.ones(8, "f4") * 1.1), r(8), r(8), g.const(np.ones(8, "f4") * 0.8)])
    x = g.op("MaxPool", [g.op("Relu", [x])], kernel_shape=[2, 2], strides=[2, 2])
    x = g.op("Conv", [x, r(16, 8, 3, 3), r(16)], kernel_shape=[3, 3], pads=[1, 1, 1, 1], strides=[2, 2])
    x = g.op("LeakyRelu", [x], alpha=0.1)
    x = g.op("Conv", [x, r(16, 1, 3, 3), r(16)], kernel_shape=[3, 3], pads=[1, 1, 1, 1], group=16)
    x = g.op("Flatten", [g.op("GlobalAveragePool", [g.op("Sigmoid", [x])])], axis=1)
    g.output(g.op("Softmax", [g.op("Gemm", [x, r(16, 10), r(10)])], axis=1), "scores", "f4", [1, 10])
    return g.model()


def every_type():
    g = Graph("every_type")
    total = None
    for t in ["f4", "u1", "i1", "u2", "i2", "i4", "i8", "b1", "f2", "f8", "u4", "u8"]:
        x = g.input("in_" + t, t, [5])
        g.output(x, "out_" + t, t, [5])
        c = g.op("Cast", [x], to=1)
        total = c if total is None else g.op("Add", [total, c])
    g.output(total, "total", "f4", [5])
    return g.model()


def several():
    g = Graph("several")
    a, b = g.input("a", "f4", ["rows", "columns"]), g.input("b", "f4", ["rows", "columns"])
    g.output(g.op("Add", [a, b]), "sum", "f4", ["rows", "columns"])
    g.output(g.op("Sub", [a, b]), "difference", "f4", ["rows", "columns"])
    g.output(g.op("MatMul", [a, g.op("Transpose", [b], perm=[1, 0])]), "product", "f4", ["rows", "rows"])
    g.output(g.op("Shape", [a]), "size", "i8", [2])
    return g.model()


def recurrent():
    g = Graph("memory")
    r = lambda *s: g.const((rng.standard_normal(s) * 0.5).astype("f4"))
    x, h = g.input("x", "f4", ["time", 1, 4]), g.input("state", "f4", [1, 1, 8])
    y, s = g.op("GRU", [x, r(1, 24, 4), r(1, 24, 8), r(1, 48), "", h], 2, hidden_size=8)
    g.output(g.op("Squeeze", [y, g.const(np.array([1], "i8"))]), "y", "f4", ["time", 1, 8])
    g.output(s, "next_state", "f4", [1, 1, 8])
    return g.model()


def long_loop():
    """Multiplies matrices `rounds` times: to have something to cancel"""
    b = Graph("body")
    b.input("i", "i8", []), b.input("go", "b1", []), b.input("m", "f4", [128, 128])
    b.output(b.op("Identity", ["go"]), "go_on", "b1", [])
    b.output(b.op("Tanh", [b.op("MatMul", ["m", "turn"])]), "m_next", "f4", [128, 128])
    g = Graph("long")
    n, m = g.input("rounds", "i8", []), g.input("m0", "f4", [128, 128])
    g.const((rng.standard_normal((128, 128)) * 0.2).astype("f4"), "turn")
    g.output(g.op("Loop", [n, g.const(np.array(True)), m], body=b.graph()), "result", "f4", [128, 128])
    return g.model()


def with_text():
    g = Graph("text")
    x = g.input("x", "f4", [3])
    g.output(g.const(["red", "green", "blue"]), "labels", "str", [3])
    g.output(g.op("Neg", [x]), "minus", "f4", [3])
    return g.model()


def big_numbers():
    """Work that is worth an accelerator: for the benchmark"""
    g = Graph("benchmark")
    r = lambda *s: g.const((rng.standard_normal(s) * 0.15).astype("f4"))
    x = g.input("image", "f4", [1, 3, 128, 128])
    c = 3
    for out, stride in ((16, 1), (24, 2), (24, 1), (32, 2), (32, 1)):
        x = g.op("Relu", [g.op("Conv", [x, r(out, c, 3, 3), r(out)], kernel_shape=[3, 3], pads=[1, 1, 1, 1], strides=[stride, stride])])
        c = out
    x = g.op("Flatten", [g.op("GlobalAveragePool", [x])], axis=1)
    g.output(g.op("Gemm", [x, r(32, 10), r(10)]), "scores", "f4", [1, 10])
    return g.model()


def run_models():
    import onnxruntime as ort
    ort.disable_telemetry_events()
    models = {"basics": basics(), "net": convolution(), "types": every_type(), "several": several(), "memory": recurrent(), "long": long_loop(), "text": with_text(), "benchmark": big_numbers()}
    f = lambda *s: rng.standard_normal(s).astype("f4")
    feeds = {
        "basics": [{"x": f(1, 3)}, {"x": f(4, 3)}],
        "net": [{"image": rng.random((1, 3, 32, 32), "f4")}],
        "types": [{"in_f4": np.array([0, 1.5, -2.25, 3e10, 1e-20], "f4"), "in_u1": np.array([0, 1, 127, 128, 255], "u1"), "in_i1": np.array([-128, -1, 0, 1, 127], "i1"),
                   "in_u2": np.array([0, 1, 32768, 65534, 65535], "u2"), "in_i2": np.array([-32768, -1, 0, 1, 32767], "i2"), "in_i4": np.array([-2**31, -1, 0, 1, 2**31 - 1], "i4"),
                   "in_i8": np.array([-2**53, -1, 0, 2**40 + 1, 2**53], "i8"), "in_b1": np.array([True, False, True, True, False]), "in_f2": np.array([0, 0.5, -1.25, 65504, 6e-8], "f2"),
                   "in_f8": np.array([0, 0.1, -1e100 / 1e90, 1 / 3, 2**40 + 0.5], "f8"), "in_u4": np.array([0, 1, 2**31, 2**32 - 2, 2**32 - 1], "u4"),
                   "in_u8": np.array([0, 1, 2**40, 2**52, 2**53], "u8")}],
        "several": [{"a": f(3, 5), "b": f(3, 5)}, {"a": f(1, 2), "b": f(1, 2)}],
        "memory": [{"x": f(6, 1, 4), "state": np.zeros((1, 1, 8), "f4")}, {"x": f(1, 1, 4), "state": f(1, 1, 8)}],
        "long": [{"rounds": np.array(5, "i8"), "m0": f(128, 128)}],
        "benchmark": [{"image": rng.random((1, 3, 128, 128), "f4")}],
    }
    for name, model in models.items():
        with open(os.path.join(OUT, name + ".onnx"), "wb") as h:
            h.write(model)
        for feed in feeds.get(name, []):
            s = ort.InferenceSession(model, providers=["CPUExecutionProvider"])
            names = [o.name for o in s.get_outputs()]
            outs = s.run(names, feed)
            cases["models"].append({"file": name, "ins": [put(v, k) for k, v in feed.items()], "outs": [put(v, k) for k, v in zip(names, outs)]})
            print(name, {k: v.shape for k, v in zip(names, outs)})
    print("reference: onnxruntime", ort.__version__)


def op_run(kind, inputs, outputs=1, **attributes):
    """Runs one ONNX operator"""
    import onnxruntime as ort
    g = Graph(kind)
    for k, v in inputs.items():
        g.input(k, v.dtype.str[1:], v.shape)
    names = [f"o{i}" for i in range(outputs)]
    g.op(kind, list(inputs), names, **attributes)
    g.outputs = [blob(1, n) for n in names]
    return ort.InferenceSession(g.model(), providers=["CPUExecutionProvider"]).run(names, inputs)


# ---- helpers ---------------------------------------------------------------------------------------------------------------
def helper(what, options=None, **arrays):
    cases["helpers"].append({"what": what, "options": options or {}, "arrays": {k: put(v, k) for k, v in arrays.items()}})


def arithmetic():
    x = (rng.standard_normal((2, 5, 7)) * 3).astype("f4")
    for axis in (-1, 1, 0):
        helper("softmax", {"axis": axis}, given=x, want=op_run("Softmax", {"x": x}, axis=axis)[0])
        helper("argmax", {"axis": axis}, given=x, want=op_run("ArgMax", {"x": x}, axis=axis, keepdims=0)[0].astype("i4"))
    helper("softmax", {"axis": -1}, given=np.array([[1000, 1001, 999]], "f4"), want=op_run("Softmax", {"x": np.array([[1000, 1001, 999]], "f4")}, axis=-1)[0])
    helper("sigmoid", given=x, want=op_run("Sigmoid", {"x": x})[0])
    helper("transpose", {"axes": [0, 2, 1]}, given=x, want=x.transpose(0, 2, 1).copy())
    helper("transpose", {"axes": [2, 0, 1]}, given=x, want=x.transpose(2, 0, 1).copy())
    helper("slice", {"axis": 1, "start": 1, "length": 3}, given=x, want=x[:, 1:4].copy())
    helper("slice", {"axis": -1, "start": 6, "length": 1}, given=x, want=x[:, :, 6:7].copy())
    v = rng.permutation(5000).astype("f4")
    best, at = op_run("TopK", {"x": v, "k": np.array([20], "i8")}, 2)
    helper("top_k", {"k": 20}, given=v, values=best, indices=at.astype("i4"))
    f8 = np.concatenate([rng.standard_normal(200) * 10.0 ** rng.integers(-8, 5, 200), [0, 65504, 65519, 65520, 1e9, -1e9, 5.96e-8, 2.9e-8]])
    with np.errstate(over="ignore"):
        helper("half", given=f8.astype("f4"), want=f8.astype("f4").astype("f2").view("u2"))


def boxes():
    n, classes = 400, 3
    centre, size = rng.random((n, 2)) * 300, rng.random((n, 2)) * 60 + 20
    corners = np.concatenate([centre - size / 2, centre + size / 2], 1).astype("f4")
    scores = (rng.random((n, classes)) ** 2).astype("f4")
    picked = op_run("NonMaxSuppression", {"boxes": corners[None], "scores": scores.T[None], "most": np.array([1000], "i8"), "overlap": np.array([0.3], "f4"), "least": np.array([0.35], "f4")})[0]
    rows = sorted(((float(scores[b, c]), int(c), int(b)) for _, c, b in picked), reverse=True)[:60]
    want = np.array([[c, b] for _, c, b in rows], "i4")
    print("boxes:", len(picked), "kept")
    xywh = np.concatenate([(corners[:, :2] + corners[:, 2:]) / 2, corners[:, 2:] - corners[:, :2]], 1).astype("f4")
    size_boxes = np.concatenate([corners[:, :2], corners[:, 2:] - corners[:, :2]], 1).astype("f4")
    o = {"score": 0.35, "overlap": 0.3, "most": 60}
    helper("nms", {**o, "box_format": 0, "classes_first": False}, boxes=corners, scores=scores, want=want, corners=corners)
    helper("nms", {**o, "box_format": 1, "classes_first": True}, boxes=xywh[None], scores=scores.T[None].copy(), want=want, corners=corners)
    helper("nms", {**o, "box_format": 2, "classes_first": False}, boxes=size_boxes, scores=scores, want=want, corners=corners)


def pictures():
    from PIL import Image, ImageOps
    w, h = 200, 150
    yy, xx = np.mgrid[0:h, 0:w]
    rgba = np.stack([xx * 255 // (w - 1), yy * 255 // (h - 1), ((xx // 10 + yy // 10) % 2) * 255, 255 - (xx + yy) * 200 // (w + h)], -1).astype("u1")
    rgba[40:90, 60:140, :3] = rng.integers(0, 256, (50, 80, 3))
    im = Image.fromarray(rgba, "RGBA")
    rgb = im.convert("RGB")

    def planes(p):
        return np.asarray(p, "f4").reshape(p.size[1], p.size[0], -1).transpose(2, 0, 1)[None].copy()

    # Pillow rounds to whole pixel values between its two passes: each channel may differ by 1 of 255
    for size in ((64, 48), (53, 37), (320, 333), (200, 150), (1, 1)):
        helper("from_image", {"width": size[0], "height": size[1], "scale": 1, "tol": 1.01}, pixels=rgba, want=planes(rgb.resize(size, Image.BILINEAR)))
    grey = np.asarray(rgb, "f4") @ np.array([0.299, 0.587, 0.114], "f4")
    helper("from_image", {"scale": 1, "channels": 2, "tol": 0.01}, pixels=rgba, want=grey[None, None].astype("f4"))
    mean, dev = np.array([0.485, 0.456, 0.406]), np.array([0.229, 0.224, 0.225])
    want = ((planes(rgb.resize((64, 48), Image.BILINEAR))[0].transpose(1, 2, 0) / 255 - mean) / dev).astype("f4")
    helper("from_image", {"width": 64, "height": 48, "mean_value": list(mean), "deviation": list(dev), "tol": 0.019}, pixels=rgba, want=want.transpose(2, 0, 1)[None].copy())
    helper("from_image", {"width": 64, "height": 48, "mean_value": list(mean), "deviation": list(dev), "layout": 1, "channels": 1, "tol": 0.019}, pixels=rgba,
           want=((planes(rgb.resize((64, 48), Image.BILINEAR))[0][::-1].transpose(1, 2, 0) / 255 - mean) / dev).astype("f4")[None].copy())
    helper("from_image", {"width": 60, "height": 60, "fit": 1, "scale": 1, "tol": 1.01}, pixels=rgba, want=planes(rgb.resize((60, 60), Image.BILINEAR, box=(25, 0, 175, 150))))
    pad = Image.new("RGB", (80, 80), (10, 20, 30))
    pad.paste(rgb.resize((80, 60), Image.BILINEAR), (0, 10))
    helper("from_image", {"width": 80, "height": 80, "fit": 2, "pad_colour": 10 | 20 << 8 | 30 << 16, "scale": 1, "tol": 1.01}, pixels=rgba, want=planes(pad))
    helper("from_image", {"source_x": 60, "source_y": 40, "source_width": 80, "source_height": 50, "scale": 1, "tol": 0.01}, pixels=rgba, want=planes(rgb.crop((60, 40, 140, 90))))
    helper("from_image", {"width": 64, "height": 48, "tensor_type": 2, "tol": 1.01}, pixels=rgba, want=planes(rgb.resize((64, 48), Image.BILINEAR)).astype("u1"))
    helper("from_image", {"width": 50, "height": 30, "smooth": False, "scale": 1, "tol": 0.01}, pixels=rgba, want=planes(rgb.resize((50, 30), Image.NEAREST)))
    # back to a picture
    t = planes(rgb) / 255
    helper("to_image", {}, given=t.astype("f4"), want=np.asarray(rgb.convert("RGBA")))
    helper("to_image", {"width": 90, "height": 70}, given=t.astype("f4"), want=np.asarray(rgb.resize((90, 70), Image.BILINEAR).convert("RGBA")))
    norm = ((t[0].transpose(1, 2, 0) - mean) / dev).astype("f4")
    helper("to_image", {"layout": 1, "mean_value": list(mean), "deviation": list(dev)}, given=norm, want=np.asarray(rgb.convert("RGBA")))


def sound():
    import torch, torchaudio
    t = np.arange(13230) / 44100
    s = (0.5 * np.sin(2 * np.pi * (300 * t + 4000 * t * t)) + 0.2 * np.sin(2 * np.pi * 5000 * t) + 0.02 * rng.standard_normal(t.size))
    i16 = np.round(s * 32767).clip(-32768, 32767).astype("i2")
    x = torch.from_numpy(i16.astype("f4") / 32768)
    F, T = torchaudio.functional, torchaudio.transforms
    for to in (16000, 22050, 48000):
        helper("from_audio", {"sample_rate": 44100, "target_rate": to, "sample_type": 5, "tol": 2e-5}, samples=i16, want=F.resample(x, 44100, to)[None].numpy())
    stereo = np.stack([i16, -(i16 // 2)], 1)
    helper("from_audio", {"sample_rate": 44100, "channels": 2, "sample_type": 5, "flat": True, "tol": 1e-6}, samples=stereo, want=(stereo.astype("f4").mean(1) / 32768).astype("f4"))
    helper("from_audio", {"sample_rate": 44100, "sample_type": 5, "length": 14000, "normalize": True, "tol": 1e-6}, samples=i16,
           want=np.pad(x.numpy() / np.abs(x.numpy()).max(), (0, 14000 - i16.size))[None].astype("f4"))
    y = F.resample(x, 44100, 16000)[None]

    def mel(tol, o, **k):
        m = T.MelSpectrogram(sample_rate=16000, **k)(y)
        helper("mel", {**o, "sample_rate": 16000, "tol": tol}, given=y.numpy(), want=m.numpy())

    log = lambda m: torch.log(m.clamp(min=1e-6))
    base = dict(sample_rate=16000, n_fft=512, hop_length=160, n_mels=40)
    helper("mel", {"tol": 2e-3}, given=y.numpy(), want=log(T.MelSpectrogram(**base)(y)).numpy())
    helper("mel", {"fft_size": 400, "hop_size": 200, "mel_count": 32, "logarithm": 0, "low_hz": 60, "high_hz": 7000, "tol": 2e-3}, given=y.numpy(),
           want=T.MelSpectrogram(16000, n_fft=400, hop_length=200, n_mels=32, f_min=60, f_max=7000)(y).numpy())
    helper("mel", {"fft_size": 512, "window_size": 400, "spectrum_power": 1, "logarithm": 2, "log_floor": 1e-5, "center": False, "tol": 2e-3}, given=y.numpy(),
           want=torch.log10(T.MelSpectrogram(**base, win_length=400, power=1, center=False)(y).clamp(min=1e-5)).numpy())
    helper("mel", {"mel_scale": 1, "area_norm": True, "logarithm": 3, "log_floor": 1e-10, "mel_count": 64, "time_first": True, "tol": 3e-3}, given=y.numpy(),
           want=(10 * torch.log10(T.MelSpectrogram(16000, n_fft=512, hop_length=160, n_mels=64, mel_scale="slaney", norm="slaney")(y).clamp(min=1e-10))).transpose(1, 2).contiguous().numpy())
    dct = F.create_dct(13, 40, "ortho")
    helper("mel", {"mfcc_count": 13, "tol": 5e-3}, given=y.numpy(), want=torch.matmul(log(T.MelSpectrogram(**base)(y)).transpose(1, 2), dct).transpose(1, 2).contiguous().numpy())
    # .wav files: 8, 16, 24 bits and floats
    for bits in (1, 2, 3):
        b = io.BytesIO()
        with wave.open(b, "wb") as f:
            f.setnchannels(2), f.setsampwidth(bits), f.setframerate(11025)
            if bits == 1:
                raw = (stereo[::4] // 256 + 128).astype("u1")
                want = (raw.astype("f4") - 128).mean(1) / 128
                f.writeframes(raw.tobytes())
            elif bits == 2:
                raw = stereo[::4]
                want = raw.astype("f4").mean(1) / 32768
                f.writeframes(raw.tobytes())
            else:
                raw = stereo[::4].astype("i4") * 256 + 77
                want = raw.astype("f8").mean(1) / 2**23
                f.writeframes(raw.reshape(-1).astype("<i4").view("u1").reshape(-1, 4)[:, :3].tobytes())
        helper("from_wav", {"tol": 1e-6}, samples=np.frombuffer(b.getvalue(), "u1"), want=want[None].astype("f4"))


os.makedirs(OUT, exist_ok=True)
run_models()
arithmetic()
boxes()
pictures()
sound()
with open(os.path.join(OUT, "cases.bin"), "wb") as f:
    f.write(data)
with open(os.path.join(OUT, "cases.json"), "w", newline="\n") as f:
    json.dump(cases, f, separators=(",", ":"))
print(len(cases["models"]), "runs,", len(cases["helpers"]), "helper cases,", len(data) // 1024, "KB;", sum(os.path.getsize(os.path.join(OUT, f)) for f in os.listdir(OUT)) // 1024, "KB in all")
