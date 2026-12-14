#!/bin/bash
# Serves an unpacked HTML5 export from this machine and runs a plan in an Edge with a real graphics card, on the Windows PC
# (alias windowspc; both ports go through one tunnel, so the page is on 127.0.0.1 there, as WebGPU wants).
#     bash tools/web/run_web_pc.sh <site folder> <output folder> [query]          PLAN=other.json  EDGE_FLAGS="--disable-features=WebGPU"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"; PORT=$((20000 + RANDOM % 10000)); DP=$((PORT + 10000))
python "$ROOT/../GameNetworkingSockets/tools/html5_check/serve.py" "$1" $PORT > /dev/null 2>&1 &
SERVER=$!; mkdir -p "$2"
scp -q "$ROOT/tools/windows/ox_edge.ps1" windowspc:C:/gmx/gmonnx/ox_edge.ps1 2>/dev/null
ssh -o BatchMode=yes -L $DP:127.0.0.1:$DP -R $PORT:127.0.0.1:$PORT windowspc "powershell -NoProfile -ExecutionPolicy Bypass -File C:\\gmx\\gmonnx\\ox_edge.ps1 -Port $DP -Limit ${LIMIT:-900} -Flags \"${EDGE_FLAGS:-}\"" > "$2/edge.log" 2>&1 </dev/null &
TUNNEL=$!
EDGE_PORT=$DP node "$ROOT/tools/web/ox_cdp.mjs" "http://127.0.0.1:$PORT/index.html${3:-}" "$2" "${PLAN:-$ROOT/tools/web/plan_autotest.json}"
for _ in $(seq 30); do kill -0 $TUNNEL 2>/dev/null || break; sleep 1; done   # it cleans up after itself
kill $SERVER $TUNNEL 2>/dev/null
exit 0
