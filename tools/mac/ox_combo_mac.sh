#!/bin/bash
# Runs the game that tools/test_with_piper.py made (GMPiper and GMONNX in one) on the Mac.
#     bash tools/mac/ox_combo_mac.sh <folder of GMPiper.yyp> [work folder]
set -u
P="$1"; WORK="${2:-/tmp/gmx_gmonnx_combo}"; BIN="$WORK/bin"
RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
UF=$(dirname "$(ls -t "$HOME/Library/Application Support/GameMakerStudio2"/*/licence.plist | head -1)")
rm -rf "$BIN" "$WORK/cache" "$WORK/temp"; mkdir -p "$BIN"
(cd "$WORK" && "$RT/bin/igor/osx/arm64/Igor" -j=8 "--project=$P/GMPiper.yyp" --config=Default "--rp=$RT" "--uf=$UF" "--cache=$WORK/cache" \
    "--temp=$WORK/temp" "--of=$BIN/game.ios" "--tf=$BIN/game.zip" -r=VM -- mac PackageZip > "$WORK/igor.log" 2>&1)
[ -f "$BIN/assets/game.ios" ] || { echo "COMPILE FAILED"; grep -i error "$WORK/igor.log" | head; exit 1; }
grep "Error : gml" "$WORK/igor.log" | sort -u | head -20 | grep . && { echo "COMPILE ERRORS"; exit 1; }
cp "$BIN/assets/game.ios" "$BIN/game.ios"
ls "$BIN" | grep dylib
SAVE="$HOME/Library/Application Support/com.yoyogames.macyoyorunner"
rm -f "$SAVE/gmonnx_combo_log.txt"
open -n -a "$RT/mac/YoYo Runner.app" --stdout "$WORK/runner.log" --stderr "$WORK/runner.log" --args -game "$BIN/game.ios"
for _ in $(seq 1 240); do sleep 1; grep -q "done RESULT" "$WORK/runner.log" && break; done
pkill -f "game $BIN/game.ios"
grep "COMBO" "$WORK/runner.log"
