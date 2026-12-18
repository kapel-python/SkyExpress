local r,fs,process,serde=require("@lune/roblox"),require("@lune/fs"),require("@lune/process"),require("@lune/serde")
local game=r.deserializePlace(fs.readFile(process.args[1] or "../SkyExpress.rbxl"))
local w=game:GetService("Workspace")
-- Rebuild the local scene for the offline viewer from the embedded modules.
local luau=require("@lune/luau")
local client=game:GetService("StarterGui").ExpressHUD:FindFirstChild("Landscape")
local world=tonumber(process.args[2]) or 1
local items
if client then
 local R=luau.load(game:GetService("ReplicatedStorage").Route.Source)()
 local geometry=luau.load(client.Geometry.Source)()
 local function new(kind,parent,name,props)
  local o=r.Instance.new(kind)
  o.Name=name
  for k,v in props do o[k]=v end
  o.Parent=parent
  return o
 end
 local course=R.courses and R.course(world) or R
 items=course.items
 for _,item in items do item.x+=course.origin end
 do
  local g=geometry(r,R,course,w,new)
  g.details()
  if client:FindFirstChild("biomes") then
   luau.load(client.Track.Source)()(g,world)
   luau.load(client.biomes.Source)()(g,world,nil,luau.load(client.scenery.Source)(),luau.load(client.aurora.Source)())
  else
   luau.load(client.scenery.Source)()(g)
  end
 end
end
local data={parts={},signs={},sphereMeshes=0}
local function rgb(c) return {c.R*255,c.G*255,c.B*255} end
for _,o in w:GetDescendants() do
 if o:IsA('BasePart') and o.Transparency<.95 then
  local s=o.Size
  local shape=o:IsA('Part') and o.Shape.Name or 'Block'
  local pose=o.CFrame
  local mesh=o:FindFirstChildOfClass('SpecialMesh')
  if mesh and mesh.MeshType.Name=='Sphere' then
    shape='Ball'
    s=s*mesh.Scale
    pose=pose*r.CFrame.new(mesh.Offset)
    data.sphereMeshes+=1
  end
  local cf={pose:GetComponents()}
  local extents={s.X,s.Y,s.Z}
  table.insert(data.parts,{shape,cf,extents,rgb(o.Color),o.Material.Name})
  local gui=o:FindFirstChildOfClass('SurfaceGui')
  if gui then
    local lab=gui:FindFirstChildOfClass('TextLabel')
    if lab then table.insert(data.signs,{lab.Text,cf,extents,rgb(lab.TextColor3)}) end
  end
 end
end
local R=require("../Route")
data.items=items or R.items
fs.writeFile('scene.json',serde.encode("json",data))
print(#data.parts,#data.signs,#data.items,data.sphereMeshes,"sphere meshes")
