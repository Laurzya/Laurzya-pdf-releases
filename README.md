# Laurzya PDF

Lire, annoter, signer, convertir et capturer vos PDF, 100 % hors ligne — gamme [Laurzya](https://laurzya.com).
Debian, Fedora, OpenBSD et FreeBSD (Windows et macOS : voir l'onglet Releases).

Dernière version : **1.13.5** (français, English, español). L'application se met ensuite à jour toute seule.

**Debian / Laurzya Linux**
```
wget https://raw.githubusercontent.com/Laurzya/Laurzya-pdf-releases/main/laurzya-pdf_latest_amd64.deb
sudo apt install ./laurzya-pdf_latest_amd64.deb
```

**Fedora**
```
wget https://raw.githubusercontent.com/Laurzya/Laurzya-pdf-releases/main/laurzya-pdf-latest.x86_64.rpm
sudo dnf install ./laurzya-pdf-latest.x86_64.rpm
```

**OpenBSD 8.0**, version 1.13.6 (en root ; garder le nom du fichier)
```
ftp https://raw.githubusercontent.com/Laurzya/Laurzya-pdf-releases/main/1.13.6/laurzya-pdf-1.13.6.tgz
pkg_add -r -D unsigned laurzya-pdf-1.13.6.tgz
```

**FreeBSD 15.1** (en root)
```
fetch https://raw.githubusercontent.com/Laurzya/Laurzya-pdf-releases/main/1.13.5/laurzya-pdf-1.13.5-freebsd-amd64.pkg
pkg install -y ./laurzya-pdf-1.13.5-freebsd-amd64.pkg
```

Conversions Office sur OpenBSD et FreeBSD : installer `libreoffice` à part.

Remplace l'ancien paquet SXM PDF (`sxm-pdf`). Vos signatures et réglages sont repris automatiquement.

© 2026 Laurzya.
