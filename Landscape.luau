-- No other script waits for this LocalScript. A missing decoration must
-- never block the character, prompts, race controls or collision surfaces.
if not game:IsLoaded() then game.Loaded:Wait() end
local player=game:GetService("Players").LocalPlayer
local run=game:GetService("RunService")
local rep=game:GetService("ReplicatedStorage")
local R=require(rep:WaitForChild("Route"))
local geometry=require(script:WaitForChild("Geometry"))
local sky=require(script:WaitForChild("scenery"))
local aurora=require(script:WaitForChild("aurora"))
local draw=require(script:WaitForChild("biomes"))
local track=require(script:WaitForChild("Track"))
local types={Vector3=Vector3,Vector2=Vector2,CFrame=CFrame,Color3=Color3,Enum=Enum,UDim2=UDim2,Font=Font}
local groups={}
local built={}
local alive=true
local function focus()
 local ch=player.Character
 local root=ch and ch:FindFirstChild("HumanoidRootPart")
 return root and root.Position
end
local function visibility(group,pos)
 local near=math.abs(pos.X-group.x)<530 and math.abs(pos.Z-group.z)<480
 if group.visible~=near then
  group.visible=near
  group.folder.Parent=near and workspace or nil
 end
end
local function build(world)
 local course=R.course(world)
 local cells={}
 local made=0
 local deadline=os.clock()+.002
 local function create(kind,parent,name,props)
  -- Bound work on both mobile and desktop. Finish each part and its
  -- optional mesh / label before yielding to the next frame.
  if kind=="Part" then
   if made>=60 or os.clock()>=deadline then
    run.Heartbeat:Wait()
    made=0
    deadline=os.clock()+.002
   end
   made+=1
   local cell=math.floor(props.CFrame.Position.Z/90)
   if not cells[cell] then
    local folder=Instance.new("Folder")
    folder.Name="Дальний план"
    local group={folder=folder,world=world,x=course.origin,z=(cell+.5)*90}
    cells[cell]=folder
    table.insert(groups,group)
    local pos=focus()
    if pos then visibility(group,pos) end
   end
   parent=cells[cell]
  end
  local o=Instance.new(kind)
  o.Name=name
  for k,v in props do o[k]=v end
  o.Parent=parent
  return o
 end
 local g=geometry(types,R,course,nil,create)
 track(g,world)
 g.details()
 draw(g,world,nil,sky,aurora)
end
script.Destroying:Connect(function()
 alive=false
 for _,group in groups do group.folder:Destroy() end
end)
while alive do
 local pos=focus()
 if pos and player:GetAttribute("Loaded") then
  local world=player:GetAttribute("World") or 1
  local origin=world
  if player:GetAttribute("Phase")=="Train" then world=player:GetAttribute("TrainTarget") or world end
  if not built[world] then
   -- Leave room for the incoming region while retaining the platform
   -- the player can still see. Never cache an entire lap on mobile.
   for i=#groups,1,-1 do
    local group=groups[i]
    if group.world~=origin then
     built[group.world]=nil
     group.folder:Destroy()
     table.remove(groups,i)
    end
   end
   built[world]=true
   build(world)
  end
  for _,group in groups do visibility(group,pos) end
 end
 task.wait(.2)
end
