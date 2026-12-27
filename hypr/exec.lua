hl.env("XCURSOR_SIZE", "22")
hl.env("HYPRCURSOR_SIZE", "22")

hl.on("hyprland.start", function()
  hl.exec_cmd("qs")
  hl.exec_cmd("systemctl --user start hyprpolkitagent")
end)

-- hold Ctrl+Super to show the workspace number (either key first)
local peek = hl.dsp.global("quickshell:peek")
hl.bind("CTRL + Super_L", peek, { non_consuming = true, transparent = true })
hl.bind("SUPER + Control_L", peek, { non_consuming = true, transparent = true })

hl.bind("SUPER + period", hl.dsp.exec_cmd("qs ipc call shell emoji"))

-- toolkit themes ("qt5ct" is answered by qt6ct too, so one value covers both)
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct")
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")

-- brightness keys go through the shell so software dimming and the pop-up work
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("qs ipc call shell brightnessUp"), { repeating = true, locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("qs ipc call shell brightnessDown"), { repeating = true, locked = true })

-- capture
hl.bind("Print", hl.dsp.exec_cmd("qs ipc call shell screenshot"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("qs ipc call shell screenshotFull"))
hl.bind("SUPER + SHIFT + R", hl.dsp.exec_cmd("qs ipc call shell record")) -- again to stop
hl.bind("SUPER + SHIFT + W", hl.dsp.exec_cmd("qs ipc call shell widgets"))
