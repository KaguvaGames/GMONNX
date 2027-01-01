# GMONNX

Neural networks in GameMaker, on the player's device. GMONNX runs any model in the open [ONNX](https://onnx.ai) format with
Microsoft's [ONNX Runtime](https://onnxruntime.ai): a brain for enemies trained in Python, sounds and words recognised, pictures
cut out, measured or painted. No internet, no server. Every function starts with `onnx_`.

- **Doesn't stop the game:** models load and run on threads of their own; a callback brings the result. Several models work side by
  side, and a run can be cancelled.
- **Numbers in and out** from buffers, arrays, surfaces, sprites, recorded sound and `.wav` files, with the sizes, colours and scales that
  models expect.
- **The usual steps around a model are built in:** resizing and normalising, softmax, top-k, non-maximum suppression, mel spectrograms.
- **The graphics card where there is one for it**, and the processor everywhere. `onnx_session_get_info()` says what really runs the model,
  how many of its steps, and why if it is not what you asked for.
- **Clear errors:** a wrong shape, type or name is reported with what the model wants and what it got.

![The demo's painted game: a boat, waves and an island, painted by a network while the game runs](docs/images/painted.jpg)

For hands, faces, poses, objects and people in front of a camera, use our extension GMMediaPipe: it has those models inside.

## When to use it

**A good choice for:**

- Running a model you trained yourself, such as an enemy's brain or a sound recogniser, on the player's device without internet.
- Many small decisions at once: 60 creatures with a trained brain took 0.3 ms on our Windows PC from 2017.

**Better with something else:**

- Hands, faces, poses or objects in front of a camera: GMMediaPipe has those models inside. For speech to text, use GMWhisper.
- Enemies that patrol, chase and search: plain GML or GMBehaviorTree is easier to change and needs no training.
- Small downloads and big models on the web: it adds 14 MB on Windows, and a browser loads 12 MB with the first model.

## Status

Tested on 2026-12-13 (Pixel 9 on 2026-12-22, HTML5 and Windows on 2027-01-01) with GameMaker runtime 2024.14.4.268 and the demo's self-test, which compares results with Python's ONNX Runtime.

| Platform | State |
|---|---|
| Windows x64 | passes, 337 checks |
| macOS, Apple silicon | passes, 334 checks. The Intel half of the library builds and has not run |
| Linux, Ubuntu 24.04 x64 | passes, 332 checks |
| Android, arm64 | passes on a Pixel 9 (Android 17), 334 checks, Photos: cut-out 0.70 s, depth 0.39 s on the processor; and on an Android 15 emulator, 334 checks. armeabi-v7a and x86_64 build and have not run |
| iOS | passes on an iPhone 13 (iOS 27.2), 334 checks, with the page Photos: cut-out 0.35 s, depth 0.17 s |
| HTML5 | passes in headless Edge on Windows, 337 checks without a graphics card (six are new: sounds made after another one was freed). With one (WebGPU) it passed on 2026-12-13, before those. No other browser and no phone tried yet |
| Together with GMPiper | one game with both passes on macOS and in HTML5; not tried on the others |

Not tried: a real microphone, a model over 27 MB.

![Photos: cut-out, depth and fog](docs/images/photos.png)

## Quick start

A creature's brain: 12 numbers in, 2 numbers out.

```gml
// Create
brain = onnx_session_load("onnx/creature.onnx", onnx_session_options({ threads: 1 }), function(_info)
{
    if (!_info.ready) show_debug_message(_info.error_message);
});
thinking = false;
turn = 0;
swim = 0;

// Step
if (onnx_session_is_ready(brain) && !thinking)
{
    thinking = true;
    var _senses = onnx_tensor_from_array([/* 12 numbers */], [1, 12]);
    onnx_run(brain, [_senses], undefined, function(_result)
    {
        thinking = false;
        if (_result.success)
        {
            var _answer = onnx_tensor_to_array(_result.outputs[0]);
            turn = _answer[0];
            swim = _answer[1];
        }
        onnx_result_free(_result);
    });
    onnx_tensor_free(_senses);      // at once: the run keeps its own copy
}

// Clean Up
onnx_session_free(brain);
```

A picture, cut out of its background:

```gml
var _input = onnx_tensor_from_surface(photo, { width: 320, height: 320, mean_value: [0.485, 0.456, 0.406], deviation: [0.229, 0.224, 0.225] });
onnx_run(cutter, [_input], undefined, function(_result)
{
    if (_result.success) onnx_tensor_to_alpha(_result.outputs[0], photo);    // the surface "photo" keeps its colours, and its background is gone
    onnx_result_free(_result);
});
onnx_tensor_free(_input);
```

A sound, as it comes from the microphone:

```gml
// Create
listener = new OnnxListener(1, 16000);                          // the model wants the last second, 16,000 samples per second

// Async - Audio Recording
listener.push(async_load[? "buffer_id"], 0, async_load[? "data_len"], 16000);
if (listener.ready(0.25))                                       // four times a second
{
    var _sound = listener.get_tensor(), _picture = onnx_tensor_mel(_sound, onnx_mel_options({ sample_rate: 16000 }));
    onnx_run(ears, [_picture], undefined, function(_result)
    {
        if (_result.success) heard = onnx_tensor_top_k(_result.outputs[0], 1).indices[0];
        onnx_result_free(_result);
    });
    onnx_tensor_free(_sound);
    onnx_tensor_free(_picture);
}
```

The settings of `onnx_mel_options` must be the ones that the model was trained with.

## Adding it to a game

1. Copy the extensions `GMONNX`, `GMONNXRuntime` and `ExtensionCore`, and the scripts `GMONNX_API`, `GMONNX_Tools`, `GMONNX_web`,
   `ExtensionCore_api` and `ExtensionCore_exports`.
2. Microsoft's libraries are too big for this repository. This downloads them, each checked against a SHA-256:

   ```powershell
   python tools/fetch_onnxruntime.py
   python tools/fetch_onnxruntime.py web
   python tools/fetch_onnxruntime.py webgpu    # only for the graphics card in browsers
   ```

   GMONNX's own libraries are built, not downloaded: [docs/TESTING.md](docs/TESTING.md) has the script for each platform.
3. Put your `.onnx` file into the included files, with a lower-case name. [docs/MODELS.md](docs/MODELS.md) tells how to export one, and
   which known models allow commercial use.
4. Add the credits of [docs/LICENSING.md](docs/LICENSING.md), and read your model's own licence.
5. Android: minimum SDK 24 or newer. iOS: 15.1 or newer (Microsoft's library asks for it).

**Together with GMPiper:** `GMONNXRuntime` is the same extension in both. Keep one copy.

### What it adds to a game

| | Size | What it is |
|---|---|---|
| Windows | 14 MB + 0.3 MB | onnxruntime.dll, GMONNX.dll |
| macOS | 75 MB + 1 MB | libonnxruntime.dylib, libGMONNX.dylib, both for Apple silicon and Intel |
| Linux | 22 MB + 0.5 MB | libonnxruntime.so, libGMONNX.so |
| Android | about 20 MB on the phone | Microsoft's Maven package `onnxruntime-android` and libGMONNX.so |
| iOS | 40 MB for the whole program of the demo, arm64 | linked into the game's program |
| HTML5 | 0.1 MB at the start (zipped), and the runtime from `datafiles/onnx/web` when the first model loads: 12 MB, and 26 MB more only for WebGPU | GMONNX.js; the Copy To of `onnx/web` is HTML5 only |

## Accelerators

`Hardware` asks for the platform's own, `Fastest` loads the model with each one and keeps the quickest. If one is missing or
refuses the model, the processor runs it and `fallback_reason` says why, unless you set `allow_fallback: false`.

This is what Microsoft's official 1.23.2 libraries have:

| Platform | In the library | What happened in the self-test |
|---|---|---|
| macOS | Core ML, WebGPU | both ran whole models with the right results |
| Android | NNAPI, XNNPACK | right results on the emulator and a Pixel 9. On the Pixel 9, NNAPI refused the test model (its Edge TPU driver cannot run it), so it fell back to the processor with that reason. XNNPACK took 6 of 12 steps: 3.8 ms against 4.0 ms on one processor thread for the small benchmark |
| iOS | Core ML | the self-test passes on an iPhone 13 |
| Windows | none | the processor, with the reason |
| Linux | none | the processor, with the reason |
| HTML5 | WebGPU, when the game adds its files and asks for it | ran on an Intel and an NVIDIA graphics card in Edge, with the right results. Otherwise the processor, with the reason |

DirectML needs another build of `onnxruntime.dll` (Microsoft's NuGet package `Microsoft.ML.OnnxRuntime.DirectML`). The code for it is in
GMONNX and has never run.

### The graphics card in a browser

Only for a model that asks for it. The game has to bring the files, and the browser fetches them (26 MB, 6 MB zipped) with the first such model:

```powershell
python tools/fetch_onnxruntime.py webgpu
python tools/gen_project.py
```

```gml
cutter = onnx_session_load("onnx/extra/u2netp.onnx", onnx_session_options({ accelerator: OnnxAccelerator.WebGPU }), function(_info)
{
    show_debug_message(_info.accelerator_name + " " + _info.fallback_reason);
});
```

On the Windows PC with nothing else running, in Edge, milliseconds per photo after the first one:

| Where | U²-Net-p, cut-out | Depth Anything V2 Small, 8 bits | Our small cut-out model |
|---|---|---|---|
| Processor, 1 thread | 2,560 | 870 | 18 |
| Intel graphics in the processor (gen 9) | 810 | 1,100 | 18 |
| NVIDIA GTX 1050 | **160** | 1,260 | 37 |

- **Use it for large models with ordinary numbers** (float32). Models in 8 bits and small ones are as fast or faster on the processor: measure yours.
- **The first run takes about 3 seconds longer**, while the browser prepares the programs for the graphics card. `warm_up: true` moves that into the loading.
- **On a Windows computer with two graphics cards the browser chooses**, and it took the slower Intel one. A game can't change that.
- **It falls back to the processor**, and `fallback_reason` says why: no WebGPU, no graphics card, files missing, the model refused, or the
  graphics card lost while the game runs (`onnx_session_get_info` tells it then). With `allow_fallback: false` loading fails instead.
- Which browsers have it switched on, from the [WebGPU group's list](https://github.com/gpuweb/gpuweb/wiki/Implementation-Status) (2026-12-13). The page must come over https or from localhost. **We only tried Edge 159 on Windows.**

| Browser | WebGPU |
|---|---|
| Chrome, Edge: Windows (x64), macOS, ChromeOS | 113 and newer |
| Chrome on Android | 121 and newer with Android 12 and an ARM or Qualcomm graphics chip; others later or not yet |
| Chrome on Linux | 144 and newer on newer Intel chips, 147 with NVIDIA and Wayland |
| Safari: macOS, iPhone, iPad | 26 and newer |
| Firefox | 141 and newer on Windows, 145 to 147 on Macs with Apple silicon; not on Linux or Android |

**A small model is faster on the processor:** moving the numbers to the graphics card and back takes longer than the work. Measure with
`onnx_session_get_stats()`.

## Speed

From the demo's autotest, milliseconds per run. "Benchmark" is a network of five convolutions on a 128 x 128 picture: the average, and the best
of its runs in brackets. "Painting" is the style model on 320 x 180. All of these machines were also busy with other work, so expect the same or better.

| Machine | Benchmark | Painting | 60 creatures |
|---|---|---|---|
| Mac mini, Apple M1, processor | 2.5 (1.9) | 15 | 0.05 |
| the same, WebGPU | 1.5 (1.3) | | |
| the same, Core ML | 0.3 (0.2) | | |
| Windows PC, Core i7-7700HQ (2017) | 7.5 (3.4) | 58 | 0.3 |
| Ubuntu 24.04, virtual machine on that PC | 13 to 35 (7.6) | 156 to 198 | 0.4 to 0.9 |
| Android 15 emulator on the Mac mini | 2.5 (1.4) | 22 | 0.05 |
| Edge, on a laptop with all cores busy | 34 (18) | 510 | 5.4 |

The page "Painted game" now shows a 3D scene and a larger painter with four styles (`painter.onnx`, 1.3 MB), measured on 2026-12-28 at 480 x 272: 54 ms a
picture on the Mac mini's processor and 111 to 118 ms on the Windows PC. "Painting" above is the small network, which the page still offers for slow devices.
The new page has been tried on macOS and Windows only so far.

Photos, with the two models of the page Photos (U²-Net-p at 320 x 320, Depth Anything V2 Small in 8 bits at 252 x 252), on the processor of the
same busy machines:

| Machine | Cut-out, ms | Depth, ms |
|---|---|---|
| Mac mini | 233 | 144 |
| Android 15 emulator on the Mac mini | 599 | 210 |
| Windows PC (2017) | 1,533 | 1,447 |
| Ubuntu 24.04, virtual machine on that PC | 3,252 | 2,823 |
| Edge, on a busy laptop | 24,505 | 28,757 |

That is fine for a picture that the player chose and too slow for a camera. In a browser these two models are too big for most games: use
smaller ones there.


- **In a browser** models work in a worker, so the game goes on, but all of them share that one worker and one processor core, because
  portals run games without the headers that more threads need. Keep models for HTML5 small. A run that has started can't be
  interrupted there: `onnx_cancel` reports it as cancelled at once, but it works to its end, and the next run waits for it.
- Reading a surface makes the processor wait for the graphics card. Do it once per run, not every frame.
- Put many creatures into one run (`[60, 12]` in the demo) instead of one run for each.

## What to know

- **Sessions, tensors and runs are numbers.** Free tensors when you are done: `onnx_tensor_free`, `onnx_result_free`. `onnx_get_stats()` shows
  how many there are and their memory.
- Functions that fail return a negative `OnnxStatus`, and `onnx_last_error()` says why in words.
- Every run's callback comes exactly once, also when the run fails or is cancelled, and never inside `onnx_run` itself.
- `onnx_run_options({ output_tensors: [mine] })` writes results into your own tensors: nothing to free, good for every-frame work.
- `onnx_run_named(session, { image: a, size: b }, callback)` takes inputs by name.
- Models with text, sequences or maps as inputs or outputs load, but those values can't be read.
- Numbers travel through GML as reals: whole numbers beyond 2^53 lose their last digits.
- The whole API with its comments: [spec.gmidl](source/GMONNX_gml/extensions/GMONNX/source/spec.gmidl) and the script `GMONNX_Tools`.

## The demo

`source/GMONNX_gml/GMONNX.yyp`: **Creatures** (60 animals with a trained brain), **Cut-out and depth**, **Photos** (the same for real pictures), **Painted game** (a network repaints a
running game), **What was that sound?**, **Open sesame** (a wake word) and the self-test. Its models are small and were trained for
this demo by the scripts in [tools/py](tools/py), without downloads: what they can and can't do is in [docs/MODELS.md](docs/MODELS.md).
Only **Photos** needs two models of others (Apache-2.0, 32 MB): run `python tools/fetch_models.py` before you open the project.

## For developers

| | |
|---|---|
| `extensions/GMONNX/source/spec.gmidl` | the API; `tools/extgen.sh` makes the glue from it and `tools/gen_project.py` the GameMaker files |
| `source/src/core` | tensors, pictures, sound, the queue of runs: plain C++17, no platform code |
| `source/src/native`, `source/src/web`, `tools/web/bridge.js` | threads, files and ONNX Runtime; the browser's version of the same |
| [docs/TESTING.md](docs/TESTING.md) | the self-test, how to run it on each platform, traps |

GMONNX: free to use, also in games you sell. Your game's credits must say "Uses GMONNX by Kaguva". See [LICENSE](LICENSE). The parts by others: [docs/LICENSING.md](docs/LICENSING.md).

## Support

GMONNX is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.
