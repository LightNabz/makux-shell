#!/bin/sh
# usage: apply.sh accent bg surface raised cream muted radius wallpaper timefmt
dir=$(dirname "$0")
cfg=${XDG_CONFIG_HOME:-$HOME/.config}
esc() { printf '%s' "$1" | sed 's/[\\&|]/\\&/g'; }
wall=$(esc "$(printf '%s' "$8" | sed 's/#/##/g')") # "#" starts a comment in hyprlock

render() { # template target
    mkdir -p "$(dirname "$2")"
    # keep one copy of whatever was there before the rice took over
    if [ -f "$2" ] && ! grep -q nabz-rice "$2" && [ ! -e "$2.bak" ]; then cp -P "$2" "$2.bak"; fi
    [ -L "$2" ] && rm "$2" # never write through a link into an installed theme
    sed -e "s|@accent@|${a_accent}|g" -e "s|@bg@|${a_bg}|g" -e "s|@surface@|${a_surface}|g" \
        -e "s|@raised@|${a_raised}|g" -e "s|@cream@|${a_cream}|g" -e "s|@muted@|${a_muted}|g" \
        -e "s|@radius@|${a_radius}|g" -e "s|@wallpaper@|${wall}|g" -e "s|@timefmt@|${a_time}|g" -e "s|@cfg@|$(esc "$cfg")|g" \
        "$dir/$1" > "$2.tmp" && cat "$2.tmp" > "$2"
    rm -f "$2.tmp"
}
a_accent=${1#\#} a_bg=${2#\#} a_surface=${3#\#} a_raised=${4#\#} a_cream=${5#\#} a_muted=${6#\#}
a_radius=$7 a_time=$9

render kitty.conf     "$cfg/kitty/kitty.conf"
render nabz.zsh       "$cfg/zsh/nabz.zsh"
render fastfetch.json "$cfg/fastfetch/config.jsonc"
render hyprlock.conf  "$cfg/hypr/hyprlock.conf"
render btop.theme     "$cfg/btop/themes/nabz.theme"
for v in 3 4; do
    render gtk.css          "$cfg/gtk-$v.0/gtk.css"
    render gtk-settings.ini "$cfg/gtk-$v.0/settings.ini"
done
for q in qt5ct qt6ct; do
    render qt-colors.conf "$cfg/$q/colors/nabz.conf"
    render $q.conf        "$cfg/$q/$q.conf"
done
render hypridle.conf  "$cfg/hypr/hypridle.conf"
render kdeglobals      "$cfg/kdeglobals"
render cursor.theme "$HOME/.icons/default/index.theme"

# Wayland GTK apps read these instead of settings.ini
if command -v gsettings >/dev/null; then
    s=org.gnome.desktop.interface
    gsettings set $s color-scheme prefer-dark
    gsettings set $s gtk-theme adw-gtk3-dark
    gsettings set $s icon-theme Papirus-Dark
    gsettings set $s cursor-theme Bibata-Modern-Classic
    gsettings set $s cursor-size 22
    gsettings set $s font-name "JetBrainsMono Nerd Font 10"
fi 2>/dev/null
command -v hyprctl >/dev/null && hyprctl setcursor Bibata-Modern-Classic 22 >/dev/null 2>&1

pkill -USR1 -x kitty 2>/dev/null # live reload
true
