#!/bin/bash
# Builds GMONNX.dll on the Windows PC, brings it here, then runs the demo's autotest there and its screenshots back to _dl/.
cd "$(dirname "$0")/.."
bash tools/sync_win.sh ox_build.ps1 | grep -iE "error|warning|FAILED|GMONNX.dll "
scp -q windowspc:C:/gmx/gmonnx/GMONNX/source/GMONNX_gml/extensions/GMONNX/GMONNX.dll source/GMONNX_gml/extensions/GMONNX/ 2>/dev/null
bash tools/sync_win.sh ox_task.ps1 > _dl/win.log 2>&1
timeout 60 scp -q 'windowspc:C:/gmx/gmonnx/work/out/gmonnx_autotest_*' _dl/ 2>/dev/null
grep -v "^PASS\|^SUM" _dl/win.log
