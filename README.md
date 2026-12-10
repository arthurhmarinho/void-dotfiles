# Void Linux: SwayFX + Noctalia

Notebook Lenovo IdeaPad 330 (UHD 620), Void Linux com runit e **sem systemd**.
Tela `eDP-1` 1920x1080, monitor externo AOC 24G4 por cima (via kanshi), teclado ABNT2.

| Peça | O que é |
|---|---|
| Visual | inspirado no macOS: barra de menus translúcida (emblema do Void + nome do app em negrito), Dock com magnificação, Spotlight, janelas de cantos 16 |
| Compositor | **SwayFX** 0.6 (cantos 16, sombra larga, blur no vidro do Noctalia) + `autotiling` |
| Barra, launcher, painéis, lockscreen | **Noctalia** 5.1 (repo voiders.dev) |
| Login | SDDM 0.21 + tema SilentSDDM, rodando em `weston --shell=kiosk` (não há Xorg) |
| Terminal | kitty (padrão, opacidade 0.80) e alacritty (0.72) |
| Shell | fish + starship + fastfetch |
| Cores | paleta fixa `macOS` (cinzas da Apple e azul `#0A84FF`); o Noctalia gera as cores do starship, sway e kitty |
| Fonte | Inter (interface) e JetBrainsMono Nerd Font (terminal) |
| GTK / ícones / cursor | MacTahoe-Dark, MacTahoe-grey-dark, capitaine-cursors |
| PDF | zathura e sioyek |

## Estrutura

`home/` espelha a home (`home/.config/sway/config` vai em `~/.config/sway/config`).
`system/` espelha a raiz e precisa de root.

## Pacotes

```sh
sudo xbps-install -S swayfx autotiling kitty alacritty fish-shell starship fastfetch \
  kanshi wdisplays sddm weston zathura zathura-pdf-mupdf sioyek \
  qt5ct qt6ct qt5-wayland qt6-wayland adw-gtk-theme adwaita-plus \
  pipewire wireplumber libspa-bluetooth polkit-gnome elogind dbus \
  xdg-desktop-portal-wlr xdg-desktop-portal-gtk \
  grim slurp wl-clipboard brightnessctl playerctl nerd-fonts-ttf \
  python3-gobject python3-Pillow font-inter
```

- **Noctalia** vem do repositório voiders.dev, não do oficial.
- **swayfx** e **sway** brigam pelo `/usr/bin/sway`: remova o sway antes.
  Se voltar ao sway puro, comente a seção "swayfx" do `sway/config`.
- **Sem `qt5-wayland`/`qt6-wayland`** os apps Qt (e o greeter do SDDM) morrem com
  "no Qt platform plugin". O wrapper exporta `QT_QPA_PLATFORM=wayland`.
- **Sem `libspa-bluetooth`** nenhum fone conecta (o BlueZ não expõe A2DP).

Fora dos repositórios:

- **SilentSDDM**: clonar em `/usr/share/sddm/themes/silent`. O `install.sh` dele não
  serve aqui (escreve `[General]` triplicado e ignora o modo wayland).
- **MacTahoe icons** (vinceliuice) em `~/.local/share/icons`. Use `-t grey`;
  a variante padrão é apagada pelo próprio instalador do cursor.
- **MacTahoe GTK** (vinceliuice) em `~/.themes`; o `gtk-4.0` aponta para o `gtk-Dark.css` dele.
- **capitaine-cursors**: compilado do fonte. O `build.sh` precisa de patch para Inkscape 1.4.
- **shellcord** (`~/go/bin/shellcord`): o `sway/config` e o `fish/config.fish` o
  chamam. Sem ele, apague essas linhas.
- **zapterm** (`~/go/bin/zapterm`, WhatsApp no terminal): o `sway/config` sobe o
  daemon e a barra usa o widget `arthurhmarinho/zapterm:unread`, um plugin do
  Noctalia registrado a partir de `~/GitHub/zapterm/noctalia`. Sem ele, tire o
  bloco `>>> zapterm >>>` e o widget da lista `end`.

## Instalar

```sh
./install.sh
```

Copia `home/` para `$HOME` e guarda o que for substituído em `~/.ricing-backup/<data>/`.
Depois lista os comandos `sudo` para a parte do sistema e para o SDDM.

Para o SDDM: `sudo rm /var/service/greetd; sudo ln -s /etc/sv/sddm /var/service/`.
O teclado ABNT2 na tela de login vem do `system/etc/sv/sddm/conf`.

Tela de login sincronizada com o wallpaper e o avatar: crie uma vez, com root,
`/var/lib/sddm-ricing/` (dono `arthur`, 755) e os links
`/usr/share/sddm/themes/silent/backgrounds/current.jpg -> /var/lib/sddm-ricing/wallpaper.jpg`
e `/usr/share/sddm/faces/arthur.face.icon -> /var/lib/sddm-ricing/avatar.png`.
A partir daí o `sddm-wallpaper-sync` e o `avatar-sync` cuidam sozinhos.

## Visual macOS

- **Nome do app na barra.** O widget `active_window` do Noctalia só mostra ícone e
  título da janela ("Configurações — Mozilla Firefox"). O plugin próprio
  `~/.local/share/noctalia-plugins/macbar` mostra o nome do app ("Firefox"), que o
  `appname-watch` tira do `.desktop` e empurra por IPC. A fonte do plugin já vem
  registrada no `settings.toml`; se faltar:
  `noctalia msg plugins source add macbar path ~/.local/share/noctalia-plugins`
  e `noctalia msg plugins enable arthurhmarinho/macbar`.
- **Vidro.** O Noctalia só baixa a opacidade; quem borra é o `layer_effects` do
  swayfx, com `blur_ignore_transparent`.
- **Emblema do Void** recortado do `/usr/share/void-artwork/void-logo.svg` (pacote
  `void-artwork`), sem o texto e em branco.

| Atalho | Faz |
|---|---|
| `Super+Espaço` | Spotlight (launcher do Noctalia) |
| `Alt+Tab` | alternador de janelas, por ordem de uso |
| `Super+Alt+D` | mostra/esconde o dock (o estado persiste entre logins) |

## Ajustes específicos desta máquina

- `kanshi/config`: perfis casados pelo EDID do AOC 24G4. Em outro monitor, troque.
- `sway/config`: workspaces 1 a 5 no externo, 6 a 10 no `eDP-1`.
- `wireplumber/.../51-bluez-codec.conf`: LDAC desligado (Wi-Fi 2.4 GHz congestionado).
  Re-adicione `ldac` em rede tranquila.
- `noctalia/config.toml`: clima por IP (`auto_locate`).

## Scripts em `~/.local/bin`

| Script | Função |
|---|---|
| `avatar-sync` | gera avatar redondo para a barra e quadrado para o AccountsService/SDDM |
| `avatar-watch` | reexecuta o `avatar-sync` quando a foto muda (o Noctalia não tem hook de avatar) |
| `sddm-wallpaper-sync` | hook `wallpaper_changed`: copia o wallpaper para a tela de login |
| `audio-reset`, `audio-watchdog` | sobem e vigiam pipewire/wireplumber (sem systemd) |
| `rollback-gtk-mactahoe` | desfaz o tema GTK MacTahoe |
| `appname-watch` | nome do app em foco para a barra (plugin `macbar`) |

## Armadilhas

- A paleta ativa mora em `~/.local/state/noctalia/settings.toml` e **ganha** do
  `config.toml`. Troque com `noctalia msg color-scheme-set custom <nome>`.
- Pare o Noctalia antes de editar o `settings.toml` à mão, senão ele sobrescreve o arquivo.
- O sway não aceita comentário na mesma linha de um comando. Valide com
  `sway --validate -c ~/.config/sway/config`, porque o `swaymsg reload` não acusa o erro.
- Erros de config do Noctalia aparecem em `~/.local/state/noctalia/noctalia.log`.
- **Sombra do Noctalia + blur do swayfx = halo escuro retangular.** A sombra tem alpha
  acima de zero, então o `blur_ignore_transparent` também borra a faixa dela. Por
  isso o dock e os painéis estão com `shadow = false`.
- Borda de janela com alpha deixa o wallpaper atravessar e sai colorida: use cinza opaco.
- O Noctalia guarda imagem em cache pelo caminho. Ao regerar o emblema ou o avatar,
  salve com outro nome.
