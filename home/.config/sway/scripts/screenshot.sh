#!/bin/sh
# Uso: screenshot.sh area|screen|window — salva em ~/Pictures/Screenshots e copia.
# (usa python3 no lugar do jq, que nao esta instalado no Void)
dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"
file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"

case "$1" in
  area)
    geo=$(slurp) || exit 0
    grim -g "$geo" "$file" ;;
  window)
    geo=$(swaymsg -t get_tree | python3 -c '
import json,sys
def walk(n):
    if n.get("focused"): return n["rect"]
    for k in ("nodes","floating_nodes"):
        for c in n.get(k,[]):
            r = walk(c)
            if r: return r
r = walk(json.load(sys.stdin))
print(f"{r[\"x\"]},{r[\"y\"]} {r[\"width\"]}x{r[\"height\"]}") if r else sys.exit(1)
') || exit 0
    grim -g "$geo" "$file" ;;
  *)
    grim "$file" ;;
esac

wl-copy < "$file"
notify-send "Screenshot" "Salvo e copiado: $(basename "$file")"
