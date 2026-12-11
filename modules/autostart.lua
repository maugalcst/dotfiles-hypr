-- Antes: exec-once = ...
-- Ahora: se ejecutan una sola vez cuando arranca Hyprland
local apps = {
    "waybar",
    "~/.config/hypr/scripts/wallpaper.sh",
    "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP",
    "dunst -config ~/.config/dunst/dunstrc",
    "systemctl --user start hyprpolkitagent",
    "wl-paste --type text --watch cliphist store",
    "wl-paste --type image --watch cliphist store",
    "swayosd-server",
    "/usr/bin/gnome-keyring-daemon --start --components=secrets",
    "hypridle",
    "hyprsunset",
    "/home/mau/.config/hypr/scripts/monitor-events.sh",
    "~/.config/hypr/scripts/battery-notify.sh",
}

hl.on("hyprland.start", function()
    for _, cmd in ipairs(apps) do
        hl.exec_cmd(cmd)
    end
end)
