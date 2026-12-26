-- end-4 muscle memory, wired to our own shell
local apps = {
  terminal = "kitty",
  files    = "dolphin",
  browser  = "firefox",
  code     = "kitty nvim",
  text     = "kitty nvim",
  office   = "libreoffice",
  mixer    = "pavucontrol",
  settings = "kitty --directory ~/.config nvim",
  tasks    = "kitty btop",
}

local function run(cmd) return hl.dsp.exec_cmd(cmd) end
local function bind(keys, action, opts) hl.bind(keys, action, opts) end
local function shell(fn) return run("qs ipc call shell " .. fn) end
local locked = { locked = true }
local held = { locked = true, repeating = true }

-- shell
bind("SUPER + SUPER_L", shell("launcher"), { release = true })
bind("SUPER + SUPER_R", shell("launcher"), { release = true })
bind("ALT + Space", shell("launcher"))
bind("SUPER + V", shell("clipboard"))
bind("SUPER + N", shell("center"))
bind("SUPER + M", shell("center")) -- media card lives there
bind("CTRL + ALT + Delete", shell("center")) -- power button too
bind("SUPER + J", shell("bar"))
bind("CTRL + SUPER + R", run("sh -c 'killall qs quickshell; qs &'"))

-- utilities
bind("SUPER + SHIFT + S", run([[sh -c 'pidof slurp || grim -g "$(slurp)" - | wl-copy']]))
bind("SUPER + SHIFT + X", run([[sh -c 'pidof slurp || grim -g "$(slurp)" - | tesseract stdin stdout | wl-copy']]))
bind("SUPER + SHIFT + C", run("hyprpicker -a"))
local monshot = [[grim -o "$(hyprctl activeworkspace -j | jq -r .monitor)"]]
bind("Print", run(monshot .. " - | wl-copy"), locked)
bind("CTRL + Print", run('mkdir -p ~/Pictures/Screenshots && f=~/Pictures/Screenshots/$(date +%F_%H.%M.%S).png && '
  .. monshot .. ' "$f" && wl-copy < "$f"'), locked)

-- zoom
local function zoom(step)
  return function()
    local z = hl.get_config("cursor:zoom_factor") + step
    hl.config({ cursor = { zoom_factor = math.max(1, math.min(3, z)) } })
  end
end
bind("SUPER + Minus", zoom(-0.3), { repeating = true })
bind("SUPER + Equal", zoom(0.3), { repeating = true })

-- media + volume
bind("XF86AudioRaiseVolume", run("wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%+ -l 1.5"), held)
bind("XF86AudioLowerVolume", run("wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-"), held)
bind("XF86MonBrightnessUp", run("brightnessctl s 5%+"), held)
bind("XF86MonBrightnessDown", run("brightnessctl s 5%-"), held)
for _, k in ipairs({ "XF86AudioMute", "SUPER + SHIFT + M" }) do
  bind(k, run("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), locked)
end
for _, k in ipairs({ "XF86AudioMicMute", "ALT + XF86AudioMute", "SUPER + ALT + M" }) do
  bind(k, run("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), locked)
end
for _, k in ipairs({ "XF86AudioNext", "SUPER + SHIFT + N" }) do bind(k, run("playerctl next"), locked) end
for _, k in ipairs({ "XF86AudioPrev", "SUPER + SHIFT + B" }) do bind(k, run("playerctl previous"), locked) end
for _, k in ipairs({ "XF86AudioPlay", "XF86AudioPause", "SUPER + SHIFT + P" }) do
  bind(k, run("playerctl play-pause"), locked)
end

-- windows
bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
bind("SUPER + mouse:274", hl.dsp.window.drag(), { mouse = true })
bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })
for key, dir in pairs({ Left = "l", Right = "r", Up = "u", Down = "d" }) do
  bind("SUPER + " .. key, hl.dsp.focus({ direction = dir }))
  bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ direction = dir }))
end
bind("SUPER + BracketLeft", hl.dsp.focus({ direction = "l" }))
bind("SUPER + BracketRight", hl.dsp.focus({ direction = "r" }))
bind("SUPER + Q", hl.dsp.window.close())
bind("SUPER + SHIFT + ALT + Q", run("hyprctl kill"))
bind("SUPER + Semicolon", hl.dsp.layout("splitratio -0.1"), { repeating = true })
bind("SUPER + Apostrophe", hl.dsp.layout("splitratio +0.1"), { repeating = true })
bind("SUPER + ALT + Space", hl.dsp.window.float({ action = "toggle" }))
bind("SUPER + D", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
bind("SUPER + ALT + F", hl.dsp.window.fullscreen_state({ internal = 0, client = 3, action = "toggle" }))
bind("SUPER + P", hl.dsp.window.pin())
bind("CTRL + SUPER + Backslash", hl.dsp.window.resize({ x = 640, y = 480 }))

-- workspaces, grouped in tens like end-4
local function in_group(i)
  local ws = hl.get_active_workspace()
  local id = ws and ws.id or 1
  return math.floor((math.max(id, 1) - 1) / 10) * 10 + i
end
-- raw keycodes so any keyboard layout works: number row, then keypad
local numrow = { 10, 11, 12, 13, 14, 15, 16, 17, 18, 19 }
local numpad = { 87, 88, 89, 83, 84, 85, 79, 80, 81, 90 }
for _, codes in ipairs({ numrow, numpad }) do
  for i, code in ipairs(codes) do
    bind("SUPER + code:" .. code, function()
      hl.dispatch(hl.dsp.focus({ workspace = in_group(i) }))
    end)
    bind("SUPER + ALT + code:" .. code, function()
      hl.dispatch(hl.dsp.window.move({ workspace = in_group(i), follow = false }))
    end)
  end
end

local function focus_ws(keys, ws) bind(keys, hl.dsp.focus({ workspace = ws })) end
local function send_ws(keys, ws) bind(keys, hl.dsp.window.move({ workspace = ws })) end

for _, d in ipairs({ { "Left", "-1" }, { "Right", "+1" } }) do
  focus_ws("CTRL + SUPER + " .. d[1], "r" .. d[2])
  focus_ws("CTRL + SUPER + ALT + " .. d[1], "m" .. d[2])
  send_ws("CTRL + SUPER + SHIFT + " .. d[1], "r" .. d[2])
end
for _, d in ipairs({ { "Page_Up", "-1" }, { "Page_Down", "+1" } }) do
  focus_ws("SUPER + " .. d[1], "r" .. d[2])
  focus_ws("CTRL + SUPER + " .. d[1], "r" .. d[2])
  send_ws("SUPER + SHIFT + " .. d[1], "r" .. d[2])
  send_ws("SUPER + ALT + " .. d[1], "r" .. d[2])
end
for _, d in ipairs({ { "mouse_up", "-1" }, { "mouse_down", "+1" } }) do
  focus_ws("SUPER + " .. d[1], d[2])
  focus_ws("CTRL + SUPER + " .. d[1], "r" .. d[2])
  send_ws("SUPER + SHIFT + " .. d[1], "r" .. d[2])
  send_ws("SUPER + ALT + " .. d[1], "r" .. d[2])
end
focus_ws("CTRL + SUPER + BracketLeft", "-1")
focus_ws("CTRL + SUPER + BracketRight", "+1")
focus_ws("CTRL + SUPER + Up", "r-5")
focus_ws("CTRL + SUPER + Down", "r+5")

-- scratchpad
bind("SUPER + S", hl.dsp.workspace.toggle_special("special"))
bind("CTRL + SUPER + S", hl.dsp.workspace.toggle_special("special"))
bind("SUPER + mouse:275", hl.dsp.workspace.toggle_special("special"))
bind("SUPER + ALT + S", hl.dsp.window.move({ workspace = "special:special", follow = false }))

-- VM passthrough: SUPER+ALT+F1 in and out
hl.define_submap("virtual-machine", function()
  bind("SUPER + ALT + F1", function()
    local inside = hl.get_current_submap() == "virtual-machine"
    hl.dispatch(hl.dsp.submap(inside and "reset" or "virtual-machine"))
    hl.dispatch(run("notify-send Hyprland 'VM mode " .. (inside and "off" or "on") .. "'"))
  end, { submap_universal = true })
end)

-- session
bind("SUPER + L", run("pidof hyprlock || hyprlock"))
bind("SUPER + SHIFT + L", run("systemctl suspend"), locked)
bind("CTRL + SHIFT + ALT + SUPER + Delete", run("systemctl poweroff"))

-- apps
for keys, cmd in pairs({
  ["SUPER + Return"] = apps.terminal,
  ["SUPER + T"] = apps.terminal,
  ["CTRL + ALT + T"] = apps.terminal,
  ["SUPER + E"] = apps.files,
  ["SUPER + W"] = apps.browser,
  ["SUPER + C"] = apps.code,
  ["SUPER + X"] = apps.text,
  ["CTRL + SUPER + SHIFT + ALT + W"] = apps.office,
  ["CTRL + SUPER + V"] = apps.mixer,
  ["SUPER + I"] = apps.settings,
  ["CTRL + SHIFT + Escape"] = apps.tasks,
}) do bind(keys, run(cmd)) end
