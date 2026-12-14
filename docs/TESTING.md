# Testing

## The self-test

The demo (`source/GMONNX_gml/GMONNX.yyp`) tests itself: the page **Self-test**, or by itself when the game starts with
`GMONNX_AUTOTEST=1` in its environment, `?autotest=1` in a browser's address, or the configuration `Autotest` (phones). It then
opens every page of the demo, checks that the models do their work and saves a screenshot of each. The log ends with
`done RESULT=PASS passed=... failed=0`. With `pages` instead of `1` it skips the self-test and shows only the pages.

What it checks:

- **Results against Python.** [make_tests.py](../tools/py/make_tests.py) builds eight small models (convolution, recurrent, every
  number type, free sizes, a loop that runs for seconds, text, a benchmark) and runs them with Python's ONNX Runtime. The game runs the
  same files on the same inputs and compares every output.
- **Helpers against other libraries:** resizing against Pillow, mel spectrograms against torchaudio (both scales),
  softmax, transpose, top-k and non-maximum suppression against ONNX Runtime's own operators.
- **Mistakes:** damaged files, missing files, wrong shapes, types, names and handles, buffers that are too small, freed sessions and tensors.
- **Order and threads:** runs of several sessions at once, cancelling one run or all, freeing a session that works, a callback exactly
  once per run, the game's frame time while a long run works, starting again after the shutdown.
- **Accelerators:** asks for each one, writes down what really ran the model, and compares the result with the processor's.

## Running it

| Where | Command (Git Bash, from the repository) |
|---|---|
| Windows | `bash tools/win_all.sh` (builds and runs on the PC with the alias `windowspc`) |
| macOS | `bash tools/sync_mac.sh "bash tools/mac/ox_run_mac.sh"` (alias `macmini`) |
| Linux | `bash tools/linux_run.sh` (alias `ubuntuvm`) |
| HTML5 | `bash tools/web/build_wasm.sh`, then `bash tools/web/run_web.sh <work folder>` (headless Edge) |
| HTML5 with a real graphics card | `bash tools/web/run_web_pc.sh <site folder> <output folder> "?autotest=1"` (headless Edge on `windowspc`, in the desktop session) |
| Android | `tools/windows/ox_android_libs.ps1`, then `tools/windows/ox_android.ps1 -Autotest`; `tools/mac/ox_android_run.sh` runs the APK on an emulator |
| iOS | `bash tools/sync_mac.sh "bash tools/mac/ox_ios_build.sh"` builds and links, without signing |
| Together with GMPiper | `python tools/test_with_piper.py <GMPiper repository> <new folder>` makes a game with both extensions |

Run `python tools/gen_project.py` after adding files to `datafiles` or after extgen.

## Traps we met

- **GML has no numbers like `2e-5`.** Igor writes an error in its log, goes on, and leaves out the rest of that script: the game
  starts and functions are missing. The run scripts look for `Error : gml` in the log.
- **`self` inside a struct literal is the new struct**, not the one whose function is running: `var _me = self;` before it.
- **Don't name a struct's function `begin`**: GML's other word for `{`. It worked on macOS, and in HTML5 it was not there.
- **`buffer_copy` in HTML5 copies on past the size it was given**, to the end of the source.
- **`array_equals` in HTML5** finds a large whole number (int64) different from the same number as a real.
- **A browser started from SSH on Windows has no graphics card** (session 0): `ox_edge.ps1` starts it as a task of the logged-in user.
- **onnxruntime-web with WebGPU does one thing at a time:** a second model that loads meanwhile is refused ("another WebGPU EP inference
  session is being created"). `bridge.js` waits its turn.
- **Core ML's newer model format (`MLProgram`) ended the game** on macOS 27 while a small network was loading: an exception inside
  Apple's library that no program can catch. GMONNX asks for the older format, `NeuralNetwork`.
