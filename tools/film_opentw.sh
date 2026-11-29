#!/bin/bash
# Films what OpenTW adds (tests/ingame/scripts/tomorrowind_test/opentw_film.lua) on
# the OpenTW engine, every frame saved, with high graphics settings in the
# sandboxed playtest config. Then tools/make_opentw_film.py <out-dir> cuts it
# into <out-dir>/opentw.mp4 with captions.
#   tools/film_opentw.sh <out-dir>
# OPENMW defaults to the OpenTW build from tools/build_opentw.sh.
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:?out dir}"
OPENMW="${OPENMW:-$ROOT/../opentw/build/OpenMW.app/Contents/MacOS/openmw}"
[ -x "$OPENMW" ] || OPENMW="$HOME/repos/opentw/build/OpenMW.app/Contents/MacOS/openmw"
[ -x "$OPENMW" ] || { echo "no OpenTW build: run tools/build_opentw.sh (or set OPENMW)"; exit 1; }
rm -rf "$OUT/userdata/screenshots"
OPENMW="$OPENMW" FORCE_MOD_DATA=1 RES_X=${RES_X:-1920} RES_Y=${RES_Y:-1080} MAX_SECONDS=${MAX_SECONDS:-900} SHOTS="" \
  TEST_CONTENT=opentw_film.omwscripts EXTRA_SETTINGS="[General]
screenshot format = jpg
[Camera]
viewing distance = 16000
[Terrain]
distant terrain = true
[Shadows]
enable shadows = true
actor shadows = true
object shadows = true
terrain shadows = true
[Shaders]
force shaders = true
[Water]
shader = true
[Video]
antialiasing = 4" "$ROOT/tools/playtest.sh" "$OUT" Pelagiad
grep -h 'OPENTW_FILM' "$OUT/stdout.log" || true
