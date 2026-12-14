"""Writes .onnx files with nothing but numpy: the protobuf messages of onnx.proto3 by hand (github.com/onnx/onnx, Apache-2.0).

    g = Graph("name")
    x = g.input("x", "f4", ["batch", 3])
    y = g.op("Mul", [x, g.const(np.float32(2))])
    g.output(y, "y", "f4", ["batch", 3])
    open("double.onnx", "wb").write(g.model(metadata={"author": "me"}))
"""
import struct
import numpy as np

TYPES = {"f4": 1, "u1": 2, "i1": 3, "u2": 4, "i2": 5, "i4": 6, "i8": 7, "str": 8, "b1": 9, "f2": 10, "f8": 11, "u4": 12, "u8": 13}


def varint(n):
    n &= (1 << 64) - 1
    out = bytearray()
    while True:
        b = n & 127
        n >>= 7
        out.append(b | (128 if n else 0))
        if not n:
            return bytes(out)


def num(field, n):
    return varint(field << 3) + varint(int(n))


def blob(field, data):
    data = data.encode() if isinstance(data, str) else bytes(data)
    return varint(field << 3 | 2) + varint(len(data)) + data


def f32(field, v):
    return varint(field << 3 | 5) + struct.pack("<f", v)


def tensor(a, name=""):
    if isinstance(a, (list, tuple)) and a and isinstance(a[0], str):
        return num(1, len(a)) + num(2, 8) + b"".join(blob(6, s) for s in a) + (blob(8, name) if name else b"")
    a = np.asarray(a)
    out = b"".join(num(1, d) for d in a.shape) + num(2, TYPES[a.dtype.str[1:]])
    return out + (blob(8, name) if name else b"") + blob(9, a.tobytes())


def attribute(name, v):
    out = blob(1, name)
    if isinstance(v, bytes):  # a GraphProto
        return out + blob(6, v) + num(20, 5)
    if isinstance(v, np.ndarray):
        return out + blob(5, tensor(v)) + num(20, 4)
    if isinstance(v, str):
        return out + blob(4, v) + num(20, 3)
    if isinstance(v, float):
        return out + f32(2, v) + num(20, 1)
    if isinstance(v, (bool, int)):
        return out + num(3, int(v)) + num(20, 2)
    if v and isinstance(v[0], str):
        return out + b"".join(blob(9, s) for s in v) + num(20, 8)
    if v and isinstance(v[0], float):
        return out + b"".join(f32(7, x) for x in v) + num(20, 6)
    return out + b"".join(num(8, x) for x in v) + num(20, 7)


def value_info(name, kind, shape):
    if kind is None:
        return blob(1, name)
    dims = b"".join(blob(1, blob(2, d) if isinstance(d, str) else num(1, d) if d is not None else b"") for d in shape)
    return blob(1, name) + blob(2, blob(1, num(1, TYPES[kind]) + blob(2, dims)))


class Graph:
    def __init__(self, name="graph"):
        self.name, self.nodes, self.consts, self.inputs, self.outputs, self.count = name, [], [], [], [], 0

    def fresh(self, hint="t"):
        self.count += 1
        return f"{hint}{self.count}"

    def input(self, name, kind="f4", shape=()):
        self.inputs.append(value_info(name, kind, shape))
        return name

    def const(self, a, name=None):
        name = name or self.fresh("c")
        self.consts.append(tensor(a, name))
        return name

    def op(self, kind, inputs, outputs=None, **attributes):
        """outputs: names, or how many. Returns the name, or the list of names"""
        n = outputs if isinstance(outputs, int) else 1
        names = outputs if isinstance(outputs, (list, tuple)) else [self.fresh(kind.lower()) for _ in range(n)]
        self.nodes.append(b"".join(blob(1, i) for i in inputs) + b"".join(blob(2, o) for o in names) + blob(3, f"{kind}_{len(self.nodes)}") + blob(4, kind)
                          + b"".join(blob(5, attribute(k, v)) for k, v in attributes.items()))
        return names[0] if len(names) == 1 else list(names)

    def output(self, source, name, kind="f4", shape=()):
        if source != name:
            self.op("Identity", [source], [name])
        self.outputs.append(value_info(name, kind, shape))

    def graph(self):
        return b"".join(blob(1, n) for n in self.nodes) + blob(2, self.name) + b"".join(blob(5, c) for c in self.consts) + b"".join(blob(11, i) for i in self.inputs) \
            + b"".join(blob(12, o) for o in self.outputs)

    def model(self, opset=17, producer="GMONNX tools", description="", version=1, metadata=None):
        out = num(1, 8) + blob(2, producer) + blob(3, "1.0") + num(5, version) + (blob(6, description) if description else b"") + blob(7, self.graph())
        out += blob(8, blob(1, "") + num(2, opset))
        return out + b"".join(blob(14, blob(1, k) + blob(2, v)) for k, v in (metadata or {}).items())


# ---- the layers of the demo models, from PyTorch -----------------------------------------------------------------------------
def conv(g, x, layer, pads=None):
    """torch.nn.Conv2d / Conv1d / ConvTranspose2d"""
    import torch
    kind = "ConvTranspose" if isinstance(layer, torch.nn.ConvTranspose2d) else "Conv"
    p = pads if pads is not None else [int(v) for v in layer.padding]
    names = [x, g.const(layer.weight.detach().numpy())] + ([g.const(layer.bias.detach().numpy())] if layer.bias is not None else [])
    return g.op(kind, names, kernel_shape=[int(v) for v in layer.kernel_size], strides=[int(v) for v in layer.stride], pads=list(p) + list(p), group=int(layer.groups),
                dilations=[int(v) for v in layer.dilation])


def norm(g, x, layer):
    """torch.nn.BatchNorm1d / 2d, for use after training"""
    return g.op("BatchNormalization", [x] + [g.const(v.detach().numpy()) for v in (layer.weight, layer.bias, layer.running_mean, layer.running_var)], epsilon=float(layer.eps))


def linear(g, x, layer):
    return g.op("Gemm", [x, g.const(layer.weight.detach().numpy()), g.const(layer.bias.detach().numpy())], transB=1)
