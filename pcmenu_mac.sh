#!/bin/bash
# pcmenu_mac.sh <carpeta-del-Steam-de-BO1>: MENU PRINCIPAL DE PC en una ventana del Mac (prueba de la OLA "menu de PC").
# Monta una carpeta de datos temporal (overlay de enlaces) que junta los datos del port (../../gamedata) con los archivos ORIGINALES del usuario
# (zone/Common/frontend.ff, ui_mp.ff, zone/<Idioma>/sp_frontend.ff y main/*.iwd). No copia ni toca nada del Steam; no hay datos del juego en git.
#   OSUF=pc (binario out_vk_<OSUF>_h5/p3; compilar con: OSUF=pc OPT=-O2 BACKEND=vk WIN=1 H5G=1 H5FX=1 ./build.sh)
#   LOCZONE=Spanish (carpeta de zone/ del Steam con la zona localizada del frontend; se usa como english/en_frontend.ff)
#   LOCPFX=sp (prefijo de sus archivos), MENU=main_text (menu inicial), OV=carpeta del overlay (por defecto un temporal)
# Estado (2026-11-25): ver docs/PENDIENTE.md, seccion "Menu principal de PC".
cd "$(dirname "$0")"; HERE=$PWD
STEAM=${1:?uso: pcmenu_mac.sh <carpeta del Steam de BO1 (la que tiene main/ y zone/)>}
LOCZONE=${LOCZONE:-Spanish}; LOCPFX=${LOCPFX:-sp}; MENU=${MENU:-main_text}
OSUF=${OSUF:-pc}; BIN=$HERE/out_vk_${OSUF}_h5/p3
[ -x "$BIN" ] || { echo "no existe $BIN (compilalo: OSUF=$OSUF OPT=-O2 BACKEND=vk WIN=1 H5G=1 H5FX=1 ./build.sh)"; exit 1; }
[ -f "$STEAM/zone/Common/frontend.ff" ] || { echo "no encuentro $STEAM/zone/Common/frontend.ff"; exit 1; }
G=$(cd ../../gamedata && pwd)
OV=${OV:-$(mktemp -d)/ov}; rm -rf "$OV"; mkdir -p "$OV/zone/Common" "$OV/zone/english" "$OV/main"
ln -s "$G/players" "$OV/players"
for f in "$G"/zone/Common/*; do ln -s "$f" "$OV/zone/Common/$(basename "$f")"; done
for f in "$G"/zone/english/*; do ln -s "$f" "$OV/zone/english/$(basename "$f")"; done
for f in frontend ui_mp; do ln -sf "$STEAM/zone/Common/$f.ff" "$OV/zone/Common/$f.ff"; done
[ -f "$STEAM/zone/$LOCZONE/${LOCPFX}_frontend.ff" ] && ln -sf "$STEAM/zone/$LOCZONE/${LOCPFX}_frontend.ff" "$OV/zone/english/en_frontend.ff"
# .iwd originales de Steam (deflate; iwd.cpp los lee) y despues los del port con prefijo zz_ (los posteriores pisan a los anteriores)
for f in "$STEAM"/main/*.iwd; do ln -s "$f" "$OV/main/$(basename "$f")"; done
for f in "$G"/main/*.iwd; do ln -s "$f" "$OV/main/zz_$(basename "$f")"; done
mkdir -p jugar_out/v9cache
echo "overlay en $OV; menu $MENU; cerrar la ventana o Cmd+Q = salir. Log: jugar_out/pcmenu.log"
env P3_GAMEDATA="$OV" P3_TRACE=off V9_CACHE_DIR="$HERE/jugar_out/v9cache" V9_MAXTEX=512 V9_MAX_MB=2000 V9_RESMAX_MB=64 V9_VALIDATE=0 \
    P4_WINDOW=1 H10_MANUAL=1 P5_IMGFALLBACK=1 H5_MAP=frontend H5_ZONES=common_zombie_patch,frontend H5_GAME=1 H5_PLAY=1 H5_VIEW=1 \
    H5_PLAY_SHOT=0 H5_PLAY_SECONDS=1000000 H10_OPEN="$MENU" "$@" ../vk/run_vk.sh "$BIN" > jugar_out/pcmenu.log 2>&1
rc=$?; grep -aE "\[SIGNAL|Com_Error|TOPE .*SUPERADO" jugar_out/pcmenu.log | head -5; echo "fin (codigo $rc)"; exit $rc
