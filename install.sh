#!/usr/bin/env bash
set -euo pipefail

DEST="${HOME}/Descargas/don-key-linux-installers"
mkdir -p "$DEST"
BASE="https://github.com/manueljcamargop/don-key-linux-installers/releases/download/v1.0.0"

DEBS=(
  "don-key-organ-b2_1.0.0_amd64.deb"
  "don-key-salsa-perc_1.4.0_amd64.deb"
  "don-key-bass_0.1.0_amd64.deb"
  "don-key-drums_0.1.0_amd64.deb"
  "don-key-piano_0.1.0_amd64.deb"
  "don-key-gm_0.1.1_amd64.deb"
)

echo "Descargando los 6 instaladores Don-Key (.deb) en $DEST ..."
for deb in "${DEBS[@]}"; do
  echo " -> $deb"
  curl -fL --progress-bar -o "$DEST/$deb" "$BASE/$deb"
done

echo ""
echo "Descarga completa en: $DEST"
ls -lh "$DEST"
echo ""
ans="n"
if [ -r /dev/tty ]; then
  read -rp "¿Instalar los 6 plugins ahora con sudo apt install? [s/N]: " ans </dev/tty || ans="n"
fi
if [[ "${ans,,}" == "s" || "${ans,,}" == "y" ]]; then
  sudo apt-get update
  sudo apt-get install -y "$DEST"/*.deb
  echo "¡Listo! Todos los plugins Don-Key VST3 instalados en /usr/lib/vst3/."
fi
