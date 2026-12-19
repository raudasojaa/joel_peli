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
# Teemat, käännökset ja ohje (valinnaisia: ilman niitä ScummVM käyttää sisäistä teemaa)
for f in scummmodern.zip scummclassic.zip translations.dat helpdialog.zip; do
  cp "build-emscripten/data/$f" "$REPO/data/"
done
# Director-moottorin tarvitsemat datatiedostot pakataan extra-data.js:ään (sivu kirjoittaa ne /extra-kansioon)
python3 - "$REPO" build-emscripten/data <<'EOF'
import base64, json, os, sys
repo, src = sys.argv[1], sys.argv[2]
files = ["macgui.dat", "classicmacfonts.dat", "encoding.dat"]
d = {f: base64.b64encode(open(os.path.join(src, f), "rb").read()).decode() for f in files}
open(os.path.join(repo, "extra-data.js"), "w").write(
    "// ScummVM data files (macgui.dat, classicmacfonts.dat, encoding.dat) from ScummVM, GPLv3+, base64.\n"
    "window.scummvmExtraFiles = " + json.dumps(d) + ";\n")
dd = os.path.join(repo, "data")
idx = {f: os.path.getsize(os.path.join(dd, f)) for f in sorted(os.listdir(dd)) if f != "index.json"}
open(os.path.join(dd, "index.json"), "w").write(json.dumps(idx))
EOF
echo "Valmis: $REPO"
