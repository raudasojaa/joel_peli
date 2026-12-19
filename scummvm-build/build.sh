#!/usr/bin/env bash
# Rakentaa ScummVM:n (vain Director-moottori) WebAssemblyksi ja kopioi tiedostot repon juureen.
#
# Käyttö:  ./scummvm-build/build.sh [työkansio]
# Tarvitsee: git, python3, make, zip. Emscripten SDK asennetaan työkansioon.
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
WORK="${1:-$HOME/joulukuu-build}"
SCUMMVM_COMMIT="c9b53dce527cdd23c192cf06b94e7a11dd5c18f3"
SDL_TAG="release-3.4.2"
mkdir -p "$WORK" && cd "$WORK"

# 1. Emscripten SDK
[ -d emsdk ] || git clone --depth 1 https://github.com/emscripten-core/emsdk
(cd emsdk && ./emsdk install latest && ./emsdk activate latest)
source emsdk/emsdk_env.sh

# 2. SDL3 paikallisena porttina (Emscripten ei silloin lataa sitä itse)
[ -d sdl3 ] || git clone --depth 1 --branch "$SDL_TAG" https://github.com/libsdl-org/SDL sdl3
export EMCC_LOCAL_PORTS="sdl3=$WORK/sdl3"

# 3. ScummVM + tämän repon muutokset
if [ ! -d scummvm ]; then
  git clone https://github.com/scummvm/scummvm
  git -C scummvm checkout "$SCUMMVM_COMMIT"
  git -C scummvm apply "$REPO/scummvm-build/selain-koukut.patch"
fi
cd scummvm
emconfigure ./configure --host=wasm32-unknown-emscripten --build=wasm32-unknown-emscripten \
  --disable-all-engines --enable-engine=director --enable-release --disable-debug
emmake make -j"$(nproc)"
emmake make dist-emscripten

# 4. Kopioi tarvittavat tiedostot repon juureen
cp scummvm.js scummvm.wasm "$REPO/"
cp COPYING "$REPO/COPYING.ScummVM"
mkdir -p "$REPO/data"
for f in scummmodern.zip scummclassic.zip encoding.dat classicmacfonts.dat macgui.dat translations.dat helpdialog.zip; do
  cp "build-emscripten/data/$f" "$REPO/data/"
done
python3 - "$REPO/data" <<'EOF'
import json, os, sys
d = sys.argv[1]
idx = {f: os.path.getsize(os.path.join(d, f)) for f in sorted(os.listdir(d)) if f != "index.json"}
open(os.path.join(d, "index.json"), "w").write(json.dumps(idx))
EOF
echo "Valmis: $REPO"
