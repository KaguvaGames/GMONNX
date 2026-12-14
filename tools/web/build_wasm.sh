#!/bin/bash
# Compiles the extension to WebAssembly on the Mac (emsdk 4.0.15) and makes GMONNX.js here. From the laptop, Git Bash.
set -e
cd "$(dirname "$0")/../.."
bash tools/sync_mac.sh
cat > _dl/wasm_mac.sh <<'R'
source ~/tools/emsdk/emsdk_env.sh >/dev/null 2>&1
S=~/Github/GMONNX/source/GMONNX_gml/extensions/GMONNX/source; O=~/gmonnx_wasm; mkdir -p $O; cd $O
INC="-I$S -I$S/src -I$S/src/native -I$S/src/core -I$S/code_gen"
F="-O2 -DNDEBUG -fno-exceptions -fno-rtti -fvisibility=hidden -ffunction-sections -fdata-sections"
rm -f *.o
for f in $S/src/core/*.cpp $S/src/native/GMONNX_native.cpp $S/src/web/*.cpp $S/code_gen/native/*.cpp $S/code_gen/core/*.cpp; do
  em++ -std=c++17 $F -Wall -Wextra $INC -c $f -o $(basename $f).o &
done; wait
EXPORTS=$(grep -o '__EXT_NATIVE__[A-Za-z0-9_]*' $S/code_gen/native/GMONNXInternal_exports.h | sort -u | sed 's/^/,_/' | tr -d '\n')
WEB=$(grep -o '^EXPORT .* gox_web_[a-z_]*(' $S/src/web/ox_web.cpp | grep -o 'gox_web_[a-z_]*' | sed 's/^/,_/' | tr -d '\n')
em++ $F *.o -o raw.wasm -sSTANDALONE_WASM --no-entry -sALLOW_MEMORY_GROWTH=1 -sINITIAL_MEMORY=16MB -sMAXIMUM_MEMORY=2GB -sSTACK_SIZE=1MB \
  -sEXPORTED_FUNCTIONS=_malloc,_free$WEB$EXPORTS -sERROR_ON_UNDEFINED_SYMBOLS=0 -sFILESYSTEM=0 -Wl,--gc-sections
WO=$(find ~/tools/emsdk -name wasm-opt -type f | head -1)
$WO raw.wasm -o GMONNX.wasm --all-features -O2
ls -la raw.wasm GMONNX.wasm
R
scp -q _dl/wasm_mac.sh macmini:/tmp/gmonnx_wasm_mac.sh
ssh macmini '~/tools/heavy.sh bash /tmp/gmonnx_wasm_mac.sh </dev/null' 2>&1 | grep -v "^\*\*"
scp -q macmini:gmonnx_wasm/GMONNX.wasm _dl/
python tools/web/make_web.py _dl/GMONNX.wasm
