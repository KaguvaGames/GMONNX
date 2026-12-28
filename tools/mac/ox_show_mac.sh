#!/bin/bash
# Makes the film of the painted game on the Mac, after ox_run_mac.sh has built the demo: show/0000.png... in the runner's save folder.
D="${1:-/tmp/gmx_gmonnx}/bin/game.ios"; RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
S="$HOME/Library/Application Support/com.yoyogames.macyoyorunner/show"; rm -rf "$S"; L=/tmp/gmonnx_show.log; rm -f $L
open -n -a "$RT/mac/YoYo Runner.app" --env GMONNX_SHOW=1 --stdout $L --stderr $L --args -game "$D"
sleep 5; for i in $(seq 1500); do pgrep -f "game $D" >/dev/null || break; sleep 1; done
pkill -f "game $D"; grep -A6 "ERROR\|failed\|could not" $L | head -20; ls "$S" | wc -l; echo "film done"
