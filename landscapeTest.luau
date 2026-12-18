-- Run the embedded client generator with actual instances and a simulated
-- character. Reject both early creation and accidental local collisions.
local r,fs,luau=require("@lune/roblox"),require("@lune/fs"),require("@lune/luau")
local place=r.deserializePlace(fs.readFile("SkyExpress.rbxl"))
local source=place:GetService("StarterGui").ExpressHUD.Landscape
local rep=place:GetService("ReplicatedStorage")
local workspace=r.Instance.new("Folder")
local function get(self,name) return assert(self[name],name) end
local root={Position=r.Vector3.new(0,63,75)}
local player={Character={HumanoidRootPart=root,FindFirstChild=get},World=1,Phase="Lobby",Loaded=false,
 GetAttribute=function(self,name) return self[name] end}
local batch,frames,parts=0,0,0
local cleanup
local mock={WaitForChild=function(_,name)return assert(source:FindFirstChild(name))end,
 Destroying={Connect=function(_,f) cleanup=f end}}
local services={Players={LocalPlayer=player},ReplicatedStorage={WaitForChild=function(_,name)
 return assert(rep:FindFirstChild(name)) end},RunService={Heartbeat={Wait=function()
 assert(batch<=60)
 batch=0
 frames+=1
end}}}
local loaded=false
local game={IsLoaded=function() return loaded end,Loaded={Wait=function()
 assert(parts==0)
 loaded=true
end},GetService=get}
for k,v in services do game[k]=v end
local env={game=game,script=mock,workspace=workspace,task={wait=function()
 assert(batch<=60)
 batch=0
 coroutine.yield()
end},require=function(m) return luau.load(m.Source)() end,Instance={new=function(kind)
 assert(loaded and player.Loaded)
 local o=r.Instance.new(kind)
 if kind=="Part" then batch+=1 parts+=1 end
 return o
end}}
for _,key in {"Vector3","Vector2","CFrame","Color3","Enum","UDim2","Font"} do env[key]=r[key] end
local thread=coroutine.create(luau.load(source.Source,{environment=env}))
local function step()
 local ok,msg=coroutine.resume(thread)
 assert(ok,tostring(msg))
end
step()
assert(loaded and parts==0)
player.Loaded=true
step()
local R=require("./Route")
local arrivals={"Ветка","Радуга","Коралл","Базальт","Телескоп"}
local finishes={"Мельница","Дверь","Маяк глубин","Жерло","Телескоп"}
local function inspect(world,arches)
 for _,folder in workspace:GetChildren() do
  for _,o in folder:GetDescendants() do
   if o:IsA("BasePart") then
    assert(o.Anchored and not o.CanCollide and not o.CanTouch and not o.CanQuery)
    assert(math.abs(o.CFrame.Position.X-R.course(world).origin)<530)
   end
   if o.Name=="Арка" then arches[-o.CFrame.Position.Z]=true end
  end
 end
end
assert(parts>3000 and frames>50)
for world,course in R.courses do
 assert(workspace:FindFirstChild(arrivals[world],true),course.title)
 local arches={}
 inspect(world,arches)
 for i=1,course.count do
  local d=i*course.length
  root.Position=r.Vector3.new(course.origin,63,-d)
  step()
  inspect(world,arches)
 end
 for i=1,course.count do assert(arches[i*course.length]) end
 assert(workspace:FindFirstChild(finishes[world],true),course.title)
 local nextWorld=world%#R.courses+1
 player.TrainTarget=nextWorld
 player.Phase="Train"
 root.Position=r.Vector3.new(course.origin,63,132)
 local before=parts
 step()
 assert(parts>before+1500)
 local boarded=parts
 player.World=nextWorld
 player.Phase="Lobby"
 root.Position=r.Vector3.new(R.course(nextWorld).origin,63,75)
 step()
 assert(parts==boarded and workspace:FindFirstChild(arrivals[nextWorld],true),arrivals[nextWorld])
end
cleanup()
step()
assert(#workspace:GetChildren()==0)
print("Local scenery, five regions:",parts,"parts,",frames,"yields, travel and cleanup OK")
