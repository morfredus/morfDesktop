#!/bin/bash
# setup-wsl.sh - outils Android de morfDesktop sous Ubuntu (WSL), ranges dans ~/android.
# Telecharge environ 5 Go et accepte la licence du SDK Android de Google.
# Prerequis : sudo apt install openjdk-17-jdk-headless python3-venv ninja-build cmake unzip
set -euo pipefail
B="${MORF_ANDROID:-$HOME/android}"
mkdir -p "$B/sdk/cmdline-tools" "$B/dl"

python3 -m venv "$B/aqt"
"$B/aqt/bin/pip" -q install aqtinstall
# Deux Qt de meme version : celui du PC (outils de compilation) et celui du telephone.
"$B/aqt/bin/aqt" install-qt linux desktop 6.8.3 linux_gcc_64 -O "$B/Qt"
"$B/aqt/bin/aqt" install-qt linux android 6.8.3 android_arm64_v8a -O "$B/Qt"

cd "$B/dl"
[ -f cmdline.zip ] || curl -sSfL -o cmdline.zip \
    https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
rm -rf "$B/sdk/cmdline-tools/latest" x
unzip -q cmdline.zip -d x && mv x/cmdline-tools "$B/sdk/cmdline-tools/latest"
S="$B/sdk/cmdline-tools/latest/bin/sdkmanager"
yes | "$S" --sdk_root="$B/sdk" --licenses >/dev/null || true
"$S" --sdk_root="$B/sdk" "platform-tools" "platforms;android-34" "build-tools;34.0.0" \
    "ndk;26.1.10909125" >/dev/null
# OpenSSL : Qt n'a pas d'autre moyen de lire une adresse HTTPS sous Android (vignettes des
# cameras). Bibliotheques du depot KDAB recommande par Qt, a une revision fixee.
mkdir -p "$B/openssl"
for f in libcrypto_3.so libssl_3.so; do
    curl -sSfL -o "$B/openssl/$f" \
        "https://raw.githubusercontent.com/KDAB/android_openssl/b71f1470962019bd89534a2919f5925f93bc5779/ssl_3/arm64-v8a/$f"
done
echo "Outils prets dans $B"
