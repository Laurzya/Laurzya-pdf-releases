#!/bin/bash
# qpdf pour Mac, compilé sans modification depuis les sources officielles, pour Intel et Apple Silicon (macOS 12 et plus).
# Un seul programme, qui n'utilise que les bibliothèques de macOS.      usage : construire.sh <dossier de travail>
set -euo pipefail
W="$1"; mkdir -p "$W/src" "$W/out/bin" "$W/out/licences"; W=$(cd "$W" && pwd)
export MACOSX_DEPLOYMENT_TARGET=12.0
get() { # dossier adresse étiquette commit
  git -c advice.detachedHead=false clone -q --depth 1 -b "$3" "https://github.com/$2" "$W/src/$1"
  [ "$(git -C "$W/src/$1" rev-parse HEAD)" = "$4" ] || { echo "commit inattendu pour $1"; exit 1; }
  for l in LICENSE.txt LICENSE.md NOTICE.md README.ijg; do [ -f "$W/src/$1/$l" ] && cp "$W/src/$1/$l" "$W/out/licences/$1-$l"; done
  echo "$1 $3 https://github.com/$2 $4" >> "$W/out/licences/SOURCES.txt"
}
get libjpeg-turbo libjpeg-turbo/libjpeg-turbo 3.2.2 1c00544ba99ec151c3f4aa3c93c099f9079950cc
get qpdf qpdf/qpdf v12.4.4 007cd91a12f33407b403da68f8610afaf9eefca5
for A in arm64 x86_64; do
  I="$W/i-$A"; C="-DCMAKE_BUILD_TYPE=Release -DCMAKE_OSX_ARCHITECTURES=$A -DCMAKE_SYSTEM_NAME=Darwin -DCMAKE_SYSTEM_PROCESSOR=$A -DCMAKE_OSX_DEPLOYMENT_TARGET=12.0"
  echo "== $A"
  export PKG_CONFIG_LIBDIR="$I/lib/pkgconfig"   # sinon pkg-config choisit les bibliothèques de Homebrew
  { cmake -S "$W/src/libjpeg-turbo" -B "$W/j-$A" $C -DCMAKE_INSTALL_PREFIX="$I" -DCMAKE_INSTALL_LIBDIR=lib -DENABLE_SHARED=OFF -DWITH_SIMD=OFF -DWITH_TURBOJPEG=OFF
    cmake --build "$W/j-$A" -j4 && cmake --install "$W/j-$A"
    # Chiffrement fourni par qpdf lui-même : ni OpenSSL ni GnuTLS
    cmake -S "$W/src/qpdf" -B "$W/q-$A" $C -DBUILD_SHARED_LIBS=OFF -DBUILD_STATIC_LIBS=ON -DREQUIRE_CRYPTO_NATIVE=ON -DUSE_IMPLICIT_CRYPTO=OFF -DBUILD_DOC=OFF \
      "-DCMAKE_IGNORE_PREFIX_PATH=/opt/homebrew;/usr/local" -DLIBJPEG_H_PATH="$I/include" -DLIBJPEG_LIB_PATH="$I/lib/libjpeg.a"
    cmake --build "$W/q-$A" -j4 --target qpdf; } > "$W/$A.log" 2>&1 || { grep -nE "error|Error" "$W/$A.log" | head -20; tail -40 "$W/$A.log"; exit 1; }
done
B=$(cd "$W/q-arm64" && find . -name qpdf -type f -perm +111 | head -1)
lipo -create "$W/q-arm64/$B" "$W/q-x86_64/$B" -output "$W/out/bin/qpdf"
strip -S -x "$W/out/bin/qpdf"; codesign -f -s - "$W/out/bin/qpdf"
if otool -L "$W/out/bin/qpdf" | grep -E "^\s" | grep -v "/usr/lib/"; then echo "bibliothèque étrangère à macOS"; exit 1; fi
ls -l "$W/out/bin"; tar cJf "$W/qpdf-mac.tar.xz" -C "$W/out" .; shasum -a 256 "$W/qpdf-mac.tar.xz"
