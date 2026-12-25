# morfDesktop

*Lire dans une autre langue : [English](README.md) · **Français** (ce document).*

[![Version](https://img.shields.io/badge/version-0.5.0-blue)](CHANGELOG.md)
![C++](https://img.shields.io/badge/C%2B%2B-17-00599C?logo=cplusplus)
![Qt](https://img.shields.io/badge/Qt-6%20Quick-41CD52?logo=qt)
![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20Linux%20%7C%20Android-lightgrey)
![License](https://img.shields.io/badge/License-GPL--3.0--only-blue)

**morfDesktop commande les objets connectés de la maison, depuis un terminal posé dans une pièce.**

L'idée vient de vieux téléphones qui dorment dans un tiroir : un dans la cuisine, un dans le salon,
chacun montrant ce qu'il y a autour de lui. morfDesktop ne connaît aucun fabricant. Il demande tout
à morfIoT, qu'il trouve seul sur le réseau.

<img src="docs/terminal.png" alt="morfDesktop : une bande LED, un chauffage et une prise" width="260" /> <img src="docs/terminal-capteurs.png" alt="morfDesktop : détecteurs avec leur pastille et une caméra" width="260" />

*Captures faites avec des données de démonstration.*

## Ce que montrent les cartes

Chaque carte ne propose que ce que l'équipement sait faire, et prend la hauteur de son contenu :
interrupteur, luminosité, blanc et couleur d'une lampe, consigne d'un chauffage, température et
humidité d'une sonde, dernière image, mouvements et batterie d'une caméra. Pour une caméra, on peut
actualiser l'image, choisir entre la dernière et celle du dernier événement, et ouvrir le direct
dans le navigateur. Les scènes et ambiances d'une lampe sont
dans une liste déroulante.

Les capteurs et les caméras portent une pastille :

| Pastille | Signification |
|---|---|
| verte | en ligne, tout va bien |
| orange | pile faible, défaut, fin de vie ou sirène coupée |
| rouge | alarme, ou hors ligne |


## Utiliser

Au premier lancement, choisir en haut la pièce à afficher ; le terminal s'en souvient. Si la
découverte ne passe pas sur ce réseau, saisir l'adresse de morfIoT dans les réglages (⚙).
Au lancement, le dernier morfIoT qui a répondu est essayé tout de suite ; une animation montre
la recherche tant que rien ne répond.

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

## Android

Chaque release propose l'APK (arm64, Android 9 et plus), construit par la CI : le télécharger sur
le téléphone et accepter l'installation depuis cette source. Il se construit aussi sous Ubuntu, y
compris WSL, signé alors avec une clé de test (incompatible avec celui des releases : désinstaller
avant de passer de l'un à l'autre) :

```bash
sudo apt install openjdk-17-jdk-headless python3-venv ninja-build cmake unzip
bash scripts/android/setup-wsl.sh     # une seule fois, environ 5 Go
bash scripts/android/build-apk.sh     # produit ~/android/morfDesktop.apk
```

Sur le téléphone, activer le débogage USB, puis installer avec `adb install -r morfDesktop.apk`.
Pour un terminal laissé en charge, l'option développeur « Rester activé » garde l'écran allumé.

## Limites

- L'application Android n'est pas publiée dans les releases : elle se construit soi-même et elle
  est signée avec une clé de test.
- La configuration des équipements se fait dans la page d'administration de morfIoT, pas ici.

## Licence

GPL-3.0-only - © 2026 morfredus.
