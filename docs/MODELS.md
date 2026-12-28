# Models

## The demo's own models

They are in [datafiles/onnx](../source/GMONNX_gml/datafiles/onnx), small, and free to use in commercial games (MIT, like GMONNX).
But for `painter.onnx`, nothing was downloaded to make them: the training data are made by the scripts too. They show how the extension is
used, and their quality is that of small networks trained for minutes on a processor.

| File | What it does | Input | Output | Trained on | Made by |
|---|---|---|---|---|---|
| `creature.onnx` | brain of a creature: swims to food, around rocks | `senses` [creatures, 12] | `actions` [creatures, 2] | its own simulated world | [train_creature.py](../tools/py/train_creature.py) |
| `sounds.onnx` | clap, whistle, bell, siren, laser, explosion, coin, knock or nothing | `mel` [batch, 40, 63] | `chances` [batch, 9] | sounds made with numpy | [train_sounds.py](../tools/py/train_sounds.py) |
| `wake.onnx` | "open sesame" or not | `mel` [batch, 40, 94] | `chance` [batch, 1] | voices of Piper | [train_sounds.py](../tools/py/train_sounds.py) |
| `cutout.onnx` | which pixels belong to a thing | `image` [1, 3, 128, 128] | `solid` [1, 1, 128, 128] | made-up 3D scenes | [train_pictures.py](../tools/py/train_pictures.py) |
| `depth.onnx` | how near each pixel is: 4 / distance | `image` [1, 3, 128, 128] | `nearness` [1, 1, 128, 128] | made-up 3D scenes | [train_pictures.py](../tools/py/train_pictures.py) |
| `painter.onnx` | paints a picture like Van Gogh, like Hokusai, as stained glass, in neon, or in a mix of them | `image` [1, 3, height, width] (sizes that 4 divides), `styles` [1, 4], together 1 | `painted` [1, 3, height, width] | pictures of our own demos, two paintings and two pictures of our own | [train_painter.py](../tools/py/train_painter.py) |
| `style.onnx` | a smaller painter for slow devices: 0 = oil paint, 1 = neon | `image` [1, 3, height, width], `style` [1] | `painted` [1, 3, height, width] | made-up 3D scenes and a filter | [train_pictures.py](../tools/py/train_pictures.py) |

How good they are, on examples that were not in their training:

- `creature.onnx`: in 30 seconds each one eats 7 to 8 times, and spends about a tenth of the time against a rock: it finds food well and rocks badly.
- `sounds.onnx`: 98.4% of new sounds right, and all eight sounds of the demo.
- `wake.onnx`: hears 96% of the "open sesame"s of voices it never met, and takes 0.4% of other phrases for one.
- `cutout.onnx`: its outline overlaps the true one by 91%. `depth.onnx`: 25% off on average.
- `style.onnx`: its pictures differ from the filter it learned from by 4% of the brightness range on average.

`painter.onnx` learned its styles from The Starry Night (Vincent van Gogh, 1889) and The Great Wave off Kanagawa (Katsushika Hokusai, 1831), both in the
public domain, and from two pictures that the script draws. Its teacher was the network VGG-16 (K. Simonyan and A. Zisserman, Visual Geometry Group,
University of Oxford, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)), which compares pictures. The teacher is not in the file, and not
in this repository. The method is that of J. Johnson, A. Alahi and L. Fei-Fei (2016), with the mixing of V. Dumoulin and others (2016). For a style of
your own, put your picture into the script's list. Use pictures that are yours or in the public domain: a living painter's style learned from
their paintings is not a nice thing to ship.

**What they can't do.** The cut-out and depth models know spheres, boxes and cylinders on a ground: on a photo they are wrong. The
sound model knows synthetic sounds: how well it hears real ones through a microphone has not been tried. The wake word model has heard
111 synthetic voices, all English, and no person.

`wake.onnx` needs a credit when you ship it, because most of its training voices come from a CC BY 4.0 corpus:

> Wake word trained with voices of the VCTK Corpus, University of Edinburgh, CC BY 4.0, through Piper's en_GB-vctk-medium (based on
> Hi-Fi TTS, NVIDIA Corporation, CC BY 4.0).

The two recordings `sounds/voice1.wav` and `voice2.wav` are made with the same voices and need the same credit. The others
(en_US-joe: CC0, en_US-kristin: public domain) need none.

To train them again, with Python, PyTorch, torchaudio and onnxruntime:

```powershell
python tools/py/train_creature.py 25
python tools/py/train_pictures.py data 1400
python tools/py/train_pictures.py scene 50
python tools/py/train_pictures.py style 40
python tools/py/train_painter.py styles <folder>
python tools/py/train_painter.py train <folder> 85        # the head of the script says what the folder needs. A graphics card helps
python tools/py/train_sounds.py sounds 12
python tools/py/train_sounds.py speak <GMPiper repository>/source/GMPiper_gml/datafiles/piper
python tools/py/train_sounds.py wake 10
```

## Well-known models for real pictures

The demo's page **Photos** uses the first two. They are a separate download (32 MB, checked against a SHA-256), because they belong to others:

```powershell
python tools/fetch_models.py
python tools/gen_project.py
```

| For | Model | Licence | Size | How to feed it |
|---|---|---|---|---|
| Cut-out | [U²-Net-p](https://github.com/xuebinqin/U-2-Net), as ONNX from [rembg](https://github.com/danielgatis/rembg) | Apache-2.0, [text](licenses/U2Net.txt) | 4.6 MB | 320 x 320, `mean_value: [0.485, 0.456, 0.406]`, `deviation: [0.229, 0.224, 0.225]`. Seven outputs: use the first, 0 to 1 |
| Depth | [Depth Anything V2 **Small**](https://github.com/DepthAnything/Depth-Anything-V2), 8 bits, as ONNX from [onnx-community](https://huggingface.co/onnx-community/depth-anything-v2-small) | Apache-2.0, [text](licenses/DepthAnythingV2.txt). The larger ones are **not** for commercial use | 27.3 MB | any multiple of 14, such as 252 x 252 (the demo) or 518 x 518 (finer, four times the work); the same mean and deviation. Larger numbers are nearer, in another range for every picture: use `onnx_tensor_get_range` |
| Style | fast-neural-style, from the ONNX model zoo. **Not tried** with GMONNX: check its size and licence first | Apache-2.0 / BSD-3 | about 7 MB each | any size, `scale: 1`; the output is 0 to 255, so `scale: 1` back too |

When you ship one, keep its licence text and name it in your credits. The licences are those of the projects; what each model was trained
on is described in its paper.

In the self-test three photos go through both models, and the results are compared with Python's ONNX Runtime
(`tools/py/make_photos.py`). The photos, made smaller, only belong to the demo, and the people in them have nothing to do with this project:

| File | Picture | Source | Licence |
|---|---|---|---|
| `photos/photo0.jpg` | "NASA astronaut Leland D. Melvin with his dogs Jake and Scout.jpg" | NASA, Wikimedia Commons | public domain |
| `photos/photo1.jpg` | "Woman yoga pose.jpg" | Wikimedia Commons | CC0 |
| `photos/photo2.jpg` | "Thumbs Up.JPG" | Wikimedia Commons | CC0 |

For hands, faces, poses, objects and people in front of a camera, use our extension GMMediaPipe instead: it has those models built in.

## Your own model

From PyTorch:

```python
torch.onnx.export(model, example, "game.onnx", opset_version=17, input_names=["senses"], output_names=["actions"],
                  dynamic_axes={"senses": {0: "batch"}, "actions": {0: "batch"}})
```

- **Opset up to 23** loads in ONNX Runtime 1.23.2. 17 is a safe choice for all platforms and accelerators.
- **One file.** A model whose weights are in a second file (`.onnx.data`, made for models over 2 GB) doesn't load here. Save it again with
  `onnx.save(onnx.load("game.onnx"), "game_one.onnx")`.
- Included files are lower-case on Linux and iPhones: name them so from the start.
- Put what the game needs to know into the file itself (labels, sizes): `onnx_session_get_metadata(session, "labels")`.
- Smaller files: 16-bit weights halve the size, 8-bit weights make it a quarter (`onnxruntime.quantization.quantize_dynamic`).
- A model's licence is not everything: look at the licence of the pictures, sounds or texts it was trained on too.
