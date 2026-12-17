-- Isolate script execution without deleting any code, parts or services.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local source = fs.readFile("v27.rbxl")
local variants = {
  ["01-map"] = {},
  ["02-server"] = { Dispatch = true },
  ["03-server-hud"] = { Dispatch = true, Cockpit = true },
  ["04-server-flight"] = { Dispatch = true, Flight = true },
}
for name, enabled in variants do
  local game = r.deserializePlace(source)
  local scripts = {}
  for _, o in game:GetDescendants() do
    if o:IsA("BaseScript") then
      scripts[o.Name] = o.Source
      o.Disabled = not enabled[o.Name]
    end
  end
  local file = name .. ".rbxl"
  fs.writeFile(file, r.serializePlace(game))
  local copy = r.deserializePlace(fs.readFile(file))
  local count = 0
  assert(#copy:GetDescendants() == #game:GetDescendants())
  for _, o in copy:GetDescendants() do
    if o:IsA("BaseScript") then
      assert(o.Disabled == not enabled[o.Name] and o.Source == scripts[o.Name])
      count += 1
    end
  end
  assert(count == 3)
  print("Verified", file)
end
