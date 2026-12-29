#!/bin/zsh
# Usage: tools/shot.sh out.png "m,l,s,t" [width height]   (width < 500 -> phone via iframe)
set -euo pipefail
DIR="${0:A:h}"
ROOT="${DIR:h}"
CH="${CHROME_BIN:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
W=${3:-1440}
H=${4:-900}
# temp-папка уникальна для каждой копии репо (параллельные прогоны не конфликтуют)
T="${MLNP_TMP:-/tmp/mlnp_$(print -rn -- "$ROOT" | shasum | cut -c1-8)}"
mkdir -p "$T"
python3 -I "$DIR/build_test.py" "$ROOT/index.html" $T/index.html
if (( W < 500 )); then
  BG="#fff"; [[ "$2" == *"dark="* ]] && BG="#0E131F"
  print "<html><body style='margin:0;background:${BG}'><iframe src='index.html?shot=$2' style='width:${W}px;height:${H}px;border:0;display:block'></iframe></body></html>" > $T/phone.html
  "$CH" --headless=new --disable-gpu --hide-scrollbars --window-size=520,$H --virtual-time-budget=3000 --screenshot="$1" "file://$T/phone.html" >/dev/null 2>&1
else
  "$CH" --headless=new --disable-gpu --hide-scrollbars --window-size=$W,$H --virtual-time-budget=2500 --screenshot="$1" "file://$T/index.html?shot=$2" >/dev/null 2>&1
fi
