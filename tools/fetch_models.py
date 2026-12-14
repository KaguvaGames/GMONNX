"""Downloads the two models of the demo's Photos page into datafiles/onnx/extra. Every file is checked against a SHA-256.
Python 3.8+, nothing to install.

    python tools/fetch_models.py

u2netp.onnx                    U2-Net-p, cut-out. Apache-2.0, github.com/xuebinqin/U-2-Net; as ONNX from github.com/danielgatis/rembg
depth_anything_v2_small.onnx   Depth Anything V2 Small in 8 bits, depth. Apache-2.0, github.com/DepthAnything/Depth-Anything-V2; as ONNX
                               from huggingface.co/onnx-community/depth-anything-v2-small. The larger ones are not for commercial use

Without them the rest of the demo works, and the Photos page says what is missing. Licence texts: docs/licenses."""
import os

from fetch_onnxruntime import GML, get, put

MODELS = {
    "u2netp.onnx": ("https://github.com/danielgatis/rembg/releases/download/v0.0.0/u2netp.onnx",
                    "309c8469258dda742793dce0ebea8e6dd393174f89934733ecc8b14c76f4ddd8"),
    "depth_anything_v2_small.onnx": ("https://huggingface.co/onnx-community/depth-anything-v2-small/resolve/4472b7362082ad9968fee890ca0f1e5aca36b93d/onnx/model_quantized.onnx",
                                     "fcf51f1b230362b28690bb9d1809bf0431f29cad20534e3f589bd7285547f20d"),
}

if __name__ == "__main__":
    for name, what in MODELS.items():
        put(os.path.join(GML, "datafiles", "onnx", "extra", name), get(what))
    print("done. Now: python tools/gen_project.py")
