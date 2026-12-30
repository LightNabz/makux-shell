# nabz-rice

A Hyprland desktop for Arch Linux with one Quickshell process as the whole shell: bar, launcher, control center, notifications, OSD, wallpaper, desktop widgets and an optional assistant. You configure Hyprland in Lua.

Developed on Hyprland 0.57.2. Older releases without Lua config support will not work.

## Features

- **Bar:** movable modules; attached, floating or island styles; battery appears on laptops
- **Launcher:** apps, clipboard history, emoji, calculator, `remind 30m laundry`
- **Widgets:** clock, weather, GitHub graph, system monitor, notes, cassette player, pomodoro, stickers
- **Theming:** accent from your wallpaper through matugen
- **Maki-chan:** a rule-based tsundere reminder. Off by default.

## Install

### 1. Packages

```bash
sudo pacman -S --needed hyprland quickshell hypridle hyprlock hyprsunset hyprpicker \
  hyprpolkitagent xdg-desktop-portal-hyprland xdg-desktop-portal-gtk xdg-utils \
  kitty dolphin firefox neovim btop fastfetch \
  pipewire pipewire-pulse pipewire-alsa wireplumber libpulse pavucontrol playerctl \
  networkmanager bluez bluez-utils upower brightnessctl libnotify \
  wl-clipboard cliphist grim slurp satty wf-recorder jq tesseract tesseract-data-eng \
  matugen qt5ct qt6ct adw-gtk-theme papirus-icon-theme \
  ttf-jetbrains-mono-nerd noto-fonts-emoji
```

From the AUR, with your helper of choice: `bibata-cursor-theme-bin`.

```bash
sudo systemctl enable --now NetworkManager bluetooth
```

### 2. Back up

**The shell rewrites several app configs** so they match its theme (see [What it overwrites](#what-it-overwrites)). Back up first:

```bash
cp -a ~/.config ~/.config.backup-$(date +%F)
```

### 3. Copy the files

Clone somewhere else. Do not clone on top of `~/.config`.

```bash
git clone <repo-url> ~/nabz-rice
cp -r ~/nabz-rice/{hypr,quickshell,matugen} ~/.config/
mkdir -p ~/Pictures/Wallpapers
```

Put a wallpaper in `~/Pictures/Wallpapers`, log into Hyprland, then tap `SUPER` and open Settings to pick it.

## First keys

| Keys | Action |
|---|---|
| tap `SUPER` | Launcher |
| `SUPER+Return` | Terminal |
| `SUPER+Q` | Close window |
| `SUPER+N` | Control center and settings |
| `SUPER+V` | Clipboard history |
| `SUPER+.` | Emoji |
| `SUPER+SHIFT+W` | Edit desktop widgets |
| `Print` / `SHIFT+Print` | Screenshot / full screen |
| `SUPER+SHIFT+R` | Start or stop recording |
| `SUPER+L` | Lock |
| `SUPER+1`…`0` | Switch workspace |
| `SUPER+ALT+1`…`0` | Send window to workspace |

The layout follows [end-4's dots](https://github.com/end-4/dots-hyprland). The full list is in `hypr/keybinds.lua` and `hypr/exec.lua`.

## Make it yours

Don't edit the files in `hypr/`, since an update replaces them. Create `~/.config/hypr/custom/` and add a file with the same name as the one you want to change. It loads after the defaults.

```lua
-- custom/monitors.lua
hl.monitor({ output = "DP-1", mode = "2560x1440@144", position = "0x0", scale = 1 })
```

```lua
-- custom/keybinds.lua: unbind first or both actions fire. Keys are case sensitive.
hl.unbind("SUPER + W")
hl.bind("SUPER + W", hl.dsp.exec_cmd("chromium"))
```

Bar layout, colors, wallpaper and widgets are all set from the UI.

### Stickers and Maki

Stickers go in `~/.local/share/nabz-shell/stickers`, Maki art in `~/.local/share/nabz-shell/maki`. The folder button in each picker opens them.

Weather and the GitHub graph ask for a city or username through the gear on the widget. No API keys. Your city goes to [Open-Meteo](https://open-meteo.com); the graph reads your public GitHub profile page.

Enable Maki from the launcher: **Maki-chan rules**. Triggers: login, time, interval, rain, finished pomodoro, no commits, up late.

## Update

```bash
cd ~/nabz-rice && git pull
cp -r hypr quickshell matugen ~/.config/
pkill qs; qs & disown
```

Your `hypr/custom/` files and the shell's JSON settings are not in the repo, so copying leaves them alone. Direct edits to any other tracked file are lost.

## Internals

```
hypr/
  hyprland.lua      loads the modules, then custom/*.lua
  *.lua             monitors, input, appearance, rules, keybinds, exec
quickshell/
  shell.qml         entry point and IPC handler
  Theme.qml         color tokens and persisted preferences
  Bar.qml           module registry and layout
  Widgets.qml       per-screen desktop layer and edit mode
  maki/             assistant; windows are lazy loaded
  rice/             templates and apply.sh for external app themes
matugen/            writes quickshell/colors.json
```

- Keybinds reach the shell through `qs ipc call shell <function>`.
- State lives in `quickshell/{settings,widgets,maki,colors}.json`.
- Services fetch or poll when something uses them: weather and GitHub need a widget or an enabled Maki rule.
- To add a widget: write `FooWidget.qml` on top of `RetroWindow`, register it in the `views` map in `Widget.qml`, and add a button in `WidgetDock.qml`.
- To add a bar module: add a `Component` to `Bar.qml` with a `shown` property, register it in `modules`, and list it in `BarLayout.qml`.

## What it overwrites

On startup and on theme changes, `quickshell/rice/apply.sh` renders:

`kitty/kitty.conf`, `gtk-3.0` and `gtk-4.0` (CSS and settings), `qt5ct`, `qt6ct`, `kdeglobals`, `btop/themes/nabz.theme`, `fastfetch/config.jsonc`, `hypr/hyprlock.conf`, `hypr/hypridle.conf`, `zsh/nabz.zsh`, `~/.icons/default/index.theme`, plus the GTK `gsettings` keys.

It keeps one `.bak` of each file it replaces. To change the output, edit the templates in `quickshell/rice/`. The zsh file does nothing until you `source` it.

Idle defaults: dim at 4 min, lock at 5, screen off at 5.5, **suspend at 15**. Edit `quickshell/rice/hypridle.conf` to change them.

## Troubleshooting

- **Shell missing or half loaded:** run `qs` in a terminal and read the first `ERROR` line.
- **"Built against Qt X but the system has Qt Y":** update or rebuild `quickshell`.
- **Widgets invisible:** windows cover them. Switch to an empty workspace.
- **No accent change:** run `matugen image <wallpaper>` by hand and check its output.

## Note on packages

The author tracks packages with a personal pacman wrapper, `kept`; `kept/system.toml` is that machine's full list. You don't need it.
