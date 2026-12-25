#!/bin/bash
# build-apk.sh [fichier.apk] - APK arm64 de morfDesktop.
# Sous Ubuntu (WSL ou CI), apres setup-wsl.sh. Signe avec la cle MORF_KEYSTORE (mot de passe
# dans MORF_KEYSTORE_PASS) si elle est donnee, sinon avec une cle de test locale.
set -euo pipefail
B="${MORF_ANDROID:-$HOME/android}"
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
OUT="${1:-$B/morfDesktop.apk}"
# Un dossier de compilation par emplacement des sources : CMake refuse de reutiliser celui
# d'un autre clone (deux copies du depot sur la meme machine).
BUILD="$B/build-morfdesktop-$(printf %s "$SRC" | cksum | cut -d' ' -f1)"
export JAVA_HOME="${JAVA_HOME:-/usr/lib/jvm/java-17-openjdk-amd64}"

"$B/Qt/6.8.3/android_arm64_v8a/bin/qt-cmake" -G Ninja -S "$SRC" -B "$BUILD" \
    -DQT_HOST_PATH="$B/Qt/6.8.3/gcc_64" -DANDROID_SDK_ROOT="$B/sdk" \
    -DANDROID_NDK_ROOT="$B/sdk/ndk/26.1.10909125" -DCMAKE_BUILD_TYPE=Release \
    -DMORF_OPENSSL_DIR="$B/openssl"
cmake --build "$BUILD" --target apk
UNSIGNED="$(find "$BUILD" -name "*-unsigned.apk" | head -1)"

if [ -n "${MORF_KEYSTORE:-}" ]; then
    export MORF_KEYSTORE_PASS
    "$B/sdk/build-tools/34.0.0/apksigner" sign --ks "$MORF_KEYSTORE" \
        --ks-pass env:MORF_KEYSTORE_PASS --out "$OUT" "$UNSIGNED"
    rm -f "$OUT.idsig"
    echo "APK : $OUT"
    exit 0
fi

# Cle de TEST, creee une fois et gardee : Android exige la meme pour les mises a jour.
# Son mot de passe est la convention publique des cles de debug, pas un secret.
KS="$B/test.keystore"
[ -f "$KS" ] || keytool -genkeypair -keystore "$KS" -storepass android -keypass android \
    -alias test -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=morfDesktop test"
"$B/sdk/build-tools/34.0.0/apksigner" sign --ks "$KS" --ks-pass pass:android \
    --out "$OUT" "$UNSIGNED"
rm -f "$OUT.idsig"
echo "APK : $OUT"
