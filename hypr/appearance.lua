hl.config({
  general = {
    gaps_in = 5,
    gaps_out = 12,
    border_size = 2,
    layout = "dwindle",
    col = {
      active_border = "rgba(e6e0d4ff)",
      inactive_border = "rgba(22201dff)",
    },
  },
  decoration = {
    rounding = 8,
    shadow = { enabled = false },
    blur = { enabled = false },
  },
  animations = { enabled = true },
  dwindle = { preserve_split = true },
  misc = { disable_hyprland_logo = true, force_default_wallpaper = 0 },
})

hl.curve("snappy", { type = "bezier", points = { { 0.2, 0.9 }, { 0.2, 1 } } })
hl.animation({ leaf = "windows", enabled = true, speed = 3, bezier = "snappy", style = "popin 90%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "snappy", style = "slide" })
