"""The photos of the demo's Photos page, and what Python's ONNX Runtime says about them (datafiles/onnx/photos).
Needs tools/fetch_models.py, numpy, Pillow, onnxruntime.

    python tools/py/make_photos.py <picture> <picture> ..."""
import json, os, sys
import numpy as np, onnxruntime as ort
from PIL import Image

ONNX = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "source", "GMONNX_gml", "datafiles", "onnx")
MEAN, DEV, GRID = np.array([.485, .456, .406], "f4"), np.array([.229, .224, .225], "f4"), 12


def run(name, im, size):
    s = ort.InferenceSession(os.path.join(ONNX, "extra", name))
    x = ((np.asarray(im.resize((size, size), Image.BILINEAR), "f4") / 255 - MEAN) / DEV).transpose(2, 0, 1)[None]
    return np.squeeze(s.run(None, {s.get_inputs()[0].name: x})[0])


def grid(a):  # single pixels: the demo reads the same ones
    at = [int((k + 0.5) * a.shape[0] / GRID) for k in range(GRID)]
    return [round(float(a[y, x]), 4) for y in at for x in at]


os.makedirs(os.path.join(ONNX, "photos"), exist_ok=True)
out = {"grid": GRID, "photos": []}
for k, path in enumerate(sys.argv[1:]):
    im = Image.open(path).convert("RGB")
    im.thumbnail((720, 720), Image.LANCZOS)
    name = os.path.join(ONNX, "photos", "photo%d.jpg" % k)
    im.save(name, quality=88)
    im = Image.open(name).convert("RGB")
    d = run("depth_anything_v2_small.onnx", im, 252)
    out["photos"].append({"cut": grid(run("u2netp.onnx", im, 320)), "near": grid((d - d.min()) / (d.max() - d.min()))})
    print(name, im.size, os.path.getsize(name))
with open(os.path.join(ONNX, "photos", "expected.json"), "w") as f:
    json.dump(out, f)
