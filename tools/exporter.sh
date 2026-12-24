#!/bin/bash
# Export Android signé. La clé reste hors du dépôt : UMNA_CLE (fichier .keystore) et UMNA_MDP (fichier du mot de passe).
set -e
C=${UMNA_CLE:-/root/cles/umna.keystore}; M=${UMNA_MDP:-/root/cles/mdp}; S=$(realpath -m "${1:-$(dirname "$0")/../sortie/UMNA.apk}"); mkdir -p "$(dirname "$S")"
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH=$C GODOT_ANDROID_KEYSTORE_RELEASE_USER=umna GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=$(cat "$M")
cd "$(dirname "$0")/../game" && godot --headless --export-release Android "$S" 2>&1 | grep -iE "error|warn|fail" || true
ls -la "$S"
