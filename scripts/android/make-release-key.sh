#!/bin/bash
# make-release-key.sh - cle de signature des APK publies, a lancer UNE FOIS, sous Ubuntu (WSL).
# Cree la cle (ou reprend celle qui existe) et la depose dans les secrets GitHub Actions du
# depot public. A sauvegarder avec son mot de passe : la perdre oblige chaque telephone a
# desinstaller l'application avant la mise a jour suivante.
set -euo pipefail
REPO="${1:-morfredus/morfDesktop}"
KS="${MORF_ANDROID:-$HOME/android}/morfdesktop-release.keystore"
gh auth status >/dev/null
read -rsp "Mot de passe de la cle (6 caracteres au moins) : " MORF_PASS; echo
export MORF_PASS
if [ ! -f "$KS" ]; then
    read -rsp "Encore une fois : " again; echo
    [ "$again" = "$MORF_PASS" ] || { echo "Les deux saisies different."; exit 1; }
    mkdir -p "$(dirname "$KS")"
    keytool -genkeypair -storetype PKCS12 -keystore "$KS" -storepass:env MORF_PASS \
        -alias morfdesktop -keyalg RSA -keysize 4096 -validity 10000 -dname "CN=morfredus"
fi
keytool -list -keystore "$KS" -storepass:env MORF_PASS >/dev/null
base64 -w0 "$KS" | gh secret set ANDROID_KEYSTORE_B64 -R "$REPO"
printf %s "$MORF_PASS" | gh secret set ANDROID_KEYSTORE_PASSWORD -R "$REPO"
echo "Secrets deposes dans $REPO. Sauvegarder : $KS"
