-- thin entrypoint: rice defaults first, then your own overrides from custom/
local modules = { "monitors", "input", "appearance", "rules", "keybinds", "exec" }

for _, name in ipairs(modules) do
  require(name)
end

-- custom/<same name>.lua is optional, yours, and never part of an update
local dir = os.getenv("HOME") .. "/.config/hypr/custom/"
for _, name in ipairs(modules) do
  local file = io.open(dir .. name .. ".lua")
  if file then
    file:close()
    require("custom." .. name)
  end
end
