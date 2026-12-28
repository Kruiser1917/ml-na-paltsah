#!/bin/zsh
set -euo pipefail
DIR="${0:A:h}"
ROOT="${DIR:h}"
CH="${CHROME_BIN:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
W=${1:-1440}
H=${2:-900}
# temp-папка уникальна для каждой копии репо (параллельные прогоны не конфликтуют)
T="${MLNP_TMP:-/tmp/mlnp_$(print -rn -- "$ROOT" | shasum | cut -c1-8)}"
mkdir -p "$T"
python3 -I "$DIR/build_test.py" "$ROOT/index.html" $T/index.html
"$CH" --headless=new --disable-gpu --window-size=$W,$H --virtual-time-budget=8000 --dump-dom "file://$T/index.html?check=1" 2>/dev/null | grep -o 'data-check="[^"]*"' | sed 's/&quot;/"/g' | head -c 4000
echo
