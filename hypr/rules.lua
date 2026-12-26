hl.window_rule({
  name = "suppress-maximize",
  match = { class = ".*" },
  suppress_event = "maximize",
})

hl.window_rule({
  name = "float-utils",
  match = { class = "^(org\\.pulseaudio\\.pavucontrol|nm-connection-editor|blueman-manager)$" },
  float = true,
})

-- the shell animates itself
hl.layer_rule({ name = "qs-no-anim", match = { namespace = "^qs-" }, no_anim = true })
