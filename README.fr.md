# morfDesktop

*Lire dans une autre langue : [English](README.md) · **Français** (ce document).*

[![Version](https://img.shields.io/badge/version-0.1.0-blue)](CHANGELOG.md)
![C++](https://img.shields.io/badge/C%2B%2B-17-00599C?logo=cplusplus)
![Qt](https://img.shields.io/badge/Qt-6%20Quick-41CD52?logo=qt)
![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20Linux-lightgrey)
![License](https://img.shields.io/badge/License-GPL--3.0--only-blue)

**morfDesktop commande les objets connectés de la maison, depuis un terminal posé dans une pièce.**

L'idée vient de vieux téléphones qui dorment dans un tiroir : un dans la cuisine, un dans le salon,
chacun montrant ce qu'il y a autour de lui. morfDesktop ne connaît aucun fabricant. Il demande tout
à morfIoT, qu'il trouve seul sur le réseau.

<img src="docs/terminal.png" alt="morfDesktop : une bande LED, un chauffage et une prise" width="260" />

## Utiliser

Au premier lancement, choisir en haut la pièce à afficher ; le terminal s'en souvient. Si la
découverte ne passe pas sur ce réseau, saisir l'adresse de morfIoT dans les réglages (⚙).

```sh
morfdesktop --fullscreen
```

## Compiler

Qt 6 (Gui, Network, Qml, Quick, Quick Controls 2).

```sh
cmake --preset mingw        # ou linux / linux-arm64
cmake --build --preset mingw
ctest --test-dir build-mingw
```

Sous MSYS2 : `pacman -S mingw-w64-ucrt-x86_64-qt6-declarative`. Sous Debian :
`apt install qt6-declarative-dev qml6-module-qtquick-controls qml6-module-qtquick-layouts`.

## Limites

- Pas encore d'application Android : le code n'a rien de propre au bureau, mais l'empaquetage
  (SDK et NDK Android) reste à faire.
- La configuration des équipements se fait dans la page d'administration de morfIoT, pas ici.

## Licence

GPL-3.0-only - © 2026 morfredus.
