# ~/.config/fish/config.fish — Void Linux
# (no desktop CachyOS isto era: source /usr/share/cachyos-fish-config/cachyos-config.fish)

if status is-interactive
    starship init fish | source
end

# Claude Code e outros binarios locais
fish_add_path -g $HOME/.local/bin
# Ferramentas instaladas com "go install" (zapterm, shellcord)
fish_add_path -g $HOME/go/bin

function fish_greeting
    command -q fastfetch; and fastfetch
end

# >>> shellcord >>>
# Integração do shellcord com o fish. Gerada por "shellcord install fish".
if status is-interactive; and test -x '/home/arthur/go/bin/shellcord'
    '/home/arthur/go/bin/shellcord' init fish | source
end
# <<< shellcord <<<
