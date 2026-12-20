#!/usr/bin/env bash
# Compila el mod en Release (queda en out/HKMultiplayer). Con --game lo instala también en el juego de Steam
# (en macOS, el de ~/Library/Application Support/Steam; en Linux, el de ~/.local/share/Steam).
# Uso: bash tools/test-cycle.sh [--game [ruta]]
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# Carpeta del juego de Steam según el sistema; HK_GAME_DIR o HK_STEAM_GAME mandan si está en otra ruta
case "$(uname -s)" in
  Darwin) STEAM_GAME="$HOME/Library/Application Support/Steam/steamapps/common/Hollow Knight" ;;
  Linux) STEAM_GAME="$HOME/.local/share/Steam/steamapps/common/Hollow Knight" ;;
  *) STEAM_GAME="/c/Program Files (x86)/Steam/steamapps/common/Hollow Knight" ;;
esac
GAME="${HK_GAME_DIR:-${HK_STEAM_GAME:-$STEAM_GAME}}"
MOD_NAME="HKMultiplayer"
INSTALL_GAME=false
while [ $# -gt 0 ]; do
  case "$1" in
    --game)
      INSTALL_GAME=true
      if [ $# -gt 1 ] && [[ "$2" != -* ]]; then
        GAME="$2"
        shift
      fi
      ;;
  esac
  shift
done

dotnet build "$ROOT/src/$MOD_NAME/$MOD_NAME.csproj" -c Release -nologo -v:q 2>&1 \
  | grep -E " error |Errores" | sed -E 's/ \[.*//'

if ! $INSTALL_GAME; then
  echo "compilado en out/$MOD_NAME"
  exit 0
fi

# En macOS los datos del juego van dentro de la app
if [ -d "$GAME/hollow_knight.app" ]; then
  managed="$GAME/hollow_knight.app/Contents/Resources/Data/Managed"
else
  managed="$GAME/hollow_knight_Data/Managed"
fi
if [ ! -d "$managed" ]; then
  echo "no está el juego en $GAME" >&2
  exit 1
fi

# El mod anterior (HollowKnightCoop) también abre la red: no pueden estar los dos a la vez
rm -rf "$managed/Mods/HollowKnightCoop"
mkdir -p "$managed/Mods/$MOD_NAME"
cp "$ROOT/out/$MOD_NAME/"* "$managed/Mods/$MOD_NAME/" || { echo "no se pudo instalar en $managed (¿juego abierto?)" >&2; exit 1; }
echo "instalado en el juego"
