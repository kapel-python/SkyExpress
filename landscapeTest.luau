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
local folders={}
local env={game=game,script=mock,workspace=workspace,task={wait=function()
 assert(batch<=60)
 batch=0
 coroutine.yield()
end},require=function(m) return luau.load(m.Source)() end,Instance={new=function(kind)
 assert(loaded and player.Loaded)
 local o=r.Instance.new(kind)
 if kind=="Part" then batch+=1 parts+=1 end
 if kind=="Folder" then table.insert(folders,o) end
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
local first=parts
assert(first>3000 and frames>50)
assert(workspace:FindFirstChild("Радуга",true))
root.Position=r.Vector3.new(0,63,-1780)
step()
assert(not workspace:FindFirstChild("Телескоп",true))
assert(workspace:FindFirstChild("Дверь",true))
player.Phase="Train"
root.Position=r.Vector3.new(0,63,132)
step()
assert(parts>first+1500)
local both=parts
player.World=2
player.Phase="Lobby"
root.Position=r.Vector3.new(1080,63,75)
step()
assert(workspace:FindFirstChild("Телескоп",true) and not workspace:FindFirstChild("Радуга",true))
root.Position=r.Vector3.new(0,63,75)
player.World=1
step()
assert(parts==both and workspace:FindFirstChild("Радуга",true))
local arches=0
for _,folder in folders do
 for _,o in folder:GetDescendants() do
  if o:IsA("BasePart") then assert(o.Anchored and not o.CanCollide and not o.CanTouch and not o.CanQuery) end
  if o.Name=="Арка" then arches+=1 end
 end
end
assert(arches==15)
cleanup()
step()
assert(#workspace:GetChildren()==0)
print("Local scenery after load:",first,"+",both-first,"parts,",frames,"yields, travel and cleanup OK")
