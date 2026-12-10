#!/bin/sh
# Copia void/home/ para $HOME. Antes de sobrescrever, guarda o que for
# diferente em ~/.ricing-backup/<data>/, com o mesmo caminho relativo.
#
# Os arquivos de void/system/ precisam de root e NAO sao copiados aqui:
# o script so lista os comandos no final (ver README.md, secao "Sistema").
set -eu

AQUI=$(cd "$(dirname "$0")" && pwd)
ORIGEM="$AQUI/home"
BACKUP="$HOME/.ricing-backup/$(date +%Y-%m-%d_%H%M%S)"

# O Noctalia reescreve o settings.toml enquanto roda; com ele aberto, a copia
# seria sobrescrita pelo estado em memoria.
if pgrep -x noctalia >/dev/null 2>&1; then
    echo "O Noctalia esta rodando. Feche com 'pkill -x noctalia' e rode de novo." >&2
    exit 1
fi

cd "$ORIGEM"
find . -type f | sed 's|^\./||' | while read -r rel; do
    destino="$HOME/$rel"
    if [ -e "$destino" ] && ! cmp -s "$rel" "$destino"; then
        mkdir -p "$BACKUP/$(dirname "$rel")"
        cp -a "$destino" "$BACKUP/$rel"
    fi
    mkdir -p "$(dirname "$destino")"
    cp -a "$rel" "$destino"
    echo "  $rel"
done

chmod +x "$HOME"/.local/bin/audio-reset "$HOME"/.local/bin/audio-watchdog \
         "$HOME"/.local/bin/avatar-sync "$HOME"/.local/bin/avatar-watch \
         "$HOME"/.local/bin/sddm-wallpaper-sync "$HOME"/.local/bin/rollback-gtk-mactahoe \
         "$HOME"/.local/bin/appname-watch

[ -d "$BACKUP" ] && echo "Backup do que foi substituido: $BACKUP"

cat <<EOF

Pronto na home. Falta a parte do sistema (precisa de sudo):

  sudo install -m755 $AQUI/system/usr/local/bin/sway-void /usr/local/bin/
  sudo install -m644 $AQUI/system/usr/share/wayland-sessions/sway-void.desktop /usr/share/wayland-sessions/
  sudo install -Dm644 $AQUI/system/etc/sddm.conf.d/10-silent.conf /etc/sddm.conf.d/10-silent.conf
  sudo install -m644 $AQUI/system/etc/sv/sddm/conf /etc/sv/sddm/conf
  sudo install -m644 $AQUI/system/usr/share/sddm/themes/silent/configs/default.conf \\
       /usr/share/sddm/themes/silent/configs/default.conf

Depois: noctalia (setsid -f noctalia) e swaymsg reload.
EOF
