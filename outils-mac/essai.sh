#!/bin/bash
# Vérifie le qpdf compilé (deux architectures, bibliothèques de macOS seulement, chiffrement) et le LibreOffice officiel : Word vers PDF.
set -euo pipefail
Q="$1/bin/qpdf"; D=$(mktemp -d); uname -m; sw_vers -productVersion
lipo "$Q" -verify_arch x86_64 arm64
if otool -L "$Q" | tail -n +2 | grep -vE '^\s+(/usr/lib|/System/Library)/|architecture'; then echo "bibliothèque étrangère à macOS"; exit 1; fi
"$Q" --version | head -1; "$Q" --show-crypto
BASE=https://download.documentfoundation.org/libreoffice/stable
for V in $(curl -fsSL "$BASE/" | grep -oE 'href="[0-9]+\.[0-9]+\.[0-9]+/' | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | sort -Vr | uniq); do
  curl -fsSL --retry 3 -o "$D/lo.dmg" "$BASE/$V/mac/x86_64/LibreOffice_${V}_MacOS_x86-64.dmg" && { echo "LibreOffice $V"; break; }
done
hdiutil attach -quiet -nobrowse -readonly -mountpoint "$D/lo" "$D/lo.dmg"; cp -R "$D/lo/LibreOffice.app" "$D/"; hdiutil detach -quiet "$D/lo"
printf 'Essai de conversion, été 2026.\n' > "$D/essai.txt"
S="$D/LibreOffice.app/Contents/MacOS/soffice"; P="-env:UserInstallation=file://$D/profil"; cd "$D"
"$S" "$P" --headless --convert-to docx essai.txt; "$S" "$P" --headless --convert-to pdf essai.docx
[ "$(head -c 4 essai.pdf)" = "%PDF" ] && echo "ok Word vers PDF"
"$Q" --encrypt a b 256 -- essai.pdf protege.pdf; "$Q" --password=a --check protege.pdf
"$Q" --password=b --decrypt protege.pdf clair.pdf; "$Q" --optimize-images --object-streams=generate --recompress-flate clair.pdf leger.pdf; "$Q" --check leger.pdf
if "$Q" --password=faux --check protege.pdf; then echo "mauvais mot de passe accepté"; exit 1; fi
echo "tout est bon"
