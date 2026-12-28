# Licences and privacy

## What ships in a game

| Part | Licence | What you must do |
|---|---|---|
| GMONNX (its C++, JavaScript and GML) | free with credit, [LICENSE](../LICENSE) | write "Uses GMONNX by Kaguva Games" in your credits |
| ONNX Runtime 1.23.2, Microsoft | MIT | keep the text of [docs/licenses/ONNXRuntime.txt](licenses/ONNXRuntime.txt) |
| Libraries inside ONNX Runtime | MIT, BSD, Apache-2.0 and others | ship `ThirdPartyNotices.txt` from [extensions/GMONNXRuntime](../source/GMONNX_gml/extensions/GMONNXRuntime) |
| U²-Net-p, only if you ship it | Apache-2.0 | keep [docs/licenses/U2Net.txt](licenses/U2Net.txt) and name it in your credits |
| Depth Anything V2 Small, only if you ship it | Apache-2.0 | keep [docs/licenses/DepthAnythingV2.txt](licenses/DepthAnythingV2.txt) and name it in your credits |
| Your model | **look it up** | a model is somebody's work, and so is what it was trained on |

There is no GPL code. Only the demo uses the font Noto Sans (SIL Open Font License 1.1, text in tools/assets/OFL.txt) and the demo's models and voices
([MODELS.md](MODELS.md), one of them needs a credit).

**Not every model on the internet may be used in a game you sell.** "Non-commercial" (CC BY-NC), "research only" and the AGPL-3.0
(the YOLO models of Ultralytics, for example) are common. No licence at all means no permission.

## Privacy

GMONNX sends nothing anywhere: pictures, sounds and results stay on the device. In an HTML5 game the browser fetches the model and
the runtime from the game's own site.

**Why ONNX Runtime stays at 1.23.2:** Microsoft's official builds of newer versions (checked: 1.32.0) have a telemetry library inside
("1DS") on macOS, Linux and Android. It is not in the 1.23.2 binaries used here. On Windows 1.23.2 can still write trace events
to Windows' own event log (ETW); GMONNX switches that off when it starts. This was checked by searching the files, not by watching
network traffic. Look again before you raise the version. GMPiper uses the same extension `GMONNXRuntime`, so both change together.

A game that listens to the microphone or looks through a camera has to say so, whether or not anything leaves the device: the app
stores ask for it, and so do most privacy laws.
