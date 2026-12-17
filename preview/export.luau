local r,fs,process,serde=require("@lune/roblox"),require("@lune/fs"),require("@lune/process"),require("@lune/serde")
local game=r.deserializePlace(fs.readFile(process.args[1] or "../SkyExpress.rbxl"))
local w=game:GetService("Workspace")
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
data.items=R.items
fs.writeFile('scene.json',serde.encode("json",data))
print(#data.parts,#data.signs,#data.items,data.sphereMeshes,"sphere meshes")
