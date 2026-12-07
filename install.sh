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
echo "Descarga de .deb completa en: $DEST"
ls -lh "$DEST"
echo ""

ans="n"
if [ -r /dev/tty ]; then
  read -rp "¿Instalar los 6 .deb y descargar las librerías de muestras de Drums y Piano? [s/N]: " ans </dev/tty || ans="n"
fi

if [[ "${ans,,}" == "s" || "${ans,,}" == "y" ]]; then
  sudo apt-get update
  sudo apt-get install -y p7zip-full curl tar
  sudo apt-get install -y "$DEST"/*.deb

  echo ""
  echo "=== Instalando librería de Don-Key Drums (Muldjord Kit) ==="
  DRUMS_KIT_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/don-key-drums/kits/Muldjord"
  mkdir -p "$DRUMS_KIT_DIR"
  curl -fL -o "$DRUMS_KIT_DIR/donkey-kit.json" \
    "https://raw.githubusercontent.com/manueljcamargop/Don-Key-Drums/main/packs/muldjord/donkey-kit.json"
  if [ ! -d "$DRUMS_KIT_DIR/DrumGizmo.MuldjordKit-master" ]; then
    curl -fL --progress-bar -o /tmp/muldjord.tar.gz \
      "https://github.com/sfzinstruments/DrumGizmo.MuldjordKit/archive/refs/heads/master.tar.gz"
    tar -xzf /tmp/muldjord.tar.gz -C "$DRUMS_KIT_DIR"
    rm -f /tmp/muldjord.tar.gz
  fi

  echo ""
  echo "=== Instalando librerías de Don-Key Piano (Upright KW + Salamander Grand) ==="
  PIANO_SAMPLES="/usr/lib/vst3/Don-Key Piano.vst3/Contents/Resources/Samples"
  sudo mkdir -p "$PIANO_SAMPLES"
  if [ ! -d "$PIANO_SAMPLES/UprightPianoKW" ]; then
    curl -fL --progress-bar -A "DonKeyPiano/1.0" -o /tmp/UprightPianoKW.7z \
      "https://freepats.zenvoid.org/Piano/UprightPianoKW/UprightPianoKW-SFZ+FLAC-20220221.7z"
    sudo 7z x -y -o"$PIANO_SAMPLES" /tmp/UprightPianoKW.7z >/dev/null
    rm -f /tmp/UprightPianoKW.7z
  fi
  if [ ! -d "$PIANO_SAMPLES/SalamanderGrandPiano" ] && [ ! -d "$PIANO_SAMPLES/SalamanderGrandPianoV3" ]; then
    curl -fL --progress-bar -A "DonKeyPiano/1.0" -o /tmp/SalamanderGrandPiano.tar.gz \
      "https://freepats.zenvoid.org/Piano/SalamanderGrandPiano/SalamanderGrandPiano-SFZ+FLAC-V3+20200602.tar.gz"
    sudo tar -xzf /tmp/SalamanderGrandPiano.tar.gz -C "$PIANO_SAMPLES"
    rm -f /tmp/SalamanderGrandPiano.tar.gz
  fi
  sudo chmod -R a+rX "$PIANO_SAMPLES"

  echo ""
  echo "¡Listo! Todos los plugins Don-Key y las librerías de Drums y Piano quedaron instalados."
fi
