local fs=require("@lune/fs")
local r=require("@lune/roblox")
local luau=require("@lune/luau")
local function signal()
 local s={}
 function s:Connect(cb) self.fire=cb return {Disconnect=function() end} end
 return s
end
local R=require("./Route")
local remote={OnClientEvent=signal()}
local rep={WaitForChild=function(_,key) return key=="Route" and R or remote end}
local run={BindToRenderStep=function(self,_,_,cb) self.guide=cb end,RenderStepped=signal(),UnbindFromRenderStep=function() end}
local cf=r.CFrame
local root={Position=r.Vector3.new(0,63,25)}
local h={FloorMaterial=r.Enum.Material.Plastic,MoveDirection=r.Vector3.new(0,0,-1)}
local ch={WaitForChild=function()return root end,FindFirstChild=function()return root end,FindFirstChildOfClass=function()return h end}
local p={GetAttribute=function(self,k)return self[k]end,GetAttributeChangedSignal=function(self) self.change=signal() return self.change end,Loaded=true,Character=ch,CharacterAdded=signal(),Name="TestPilot"}
local services={ReplicatedStorage=rep,RunService=run,Players={LocalPlayer=p},TweenService={Create=function()return {Play=function()end} end},Debris={AddItem=function()end}}
local function obj(k)
 return {Name=k,Destroy=function() end,PivotTo=function(self,c) self.pose=c end}
end
local workspace={GetServerTimeNow=function()return 100 end,WaitForChild=function()return nil end,CurrentCamera={CFrame=cf.new(0,69,43)},Gravity=160}
local gui={AutoRun=true,Destroying=signal(),GetAttribute=p.GetAttribute,SetAttribute=function(self,k,v)self[k]=v end}
local env={game={GetService=function(_,k)return services[k]end},task={spawn=function(f,...) f(...) end},script={Parent=gui},require=function(m)return m end,workspace=workspace,Instance={new=obj},TweenInfo={new=function()return {}end}}
for _,k in {"Vector3","Color3","Enum","CFrame","NumberSequence","ColorSequence"} do env[k]=r[k] end
luau.load(fs.readFile("Flight.luau"),{environment=env})()
for j,at in {0,20,48,60,90,120,240,480,1000} do
 root.Position=r.Vector3.new(0,63,-at)
 p.Wins=j-1
 p.change.fire()
 run.guide(.025)
 run.RenderStepped.fire(.04)
 for _,evt in {"pick","combo","skin","boost","station","restart"} do remote.OnClientEvent.fire(evt,j) end
end
gui.Destroying.fire()
print("Flight mock playback passed")

-- Exercise the full cutscene at mobile and desktop aspect ratios.
env.UDim2=r.UDim2
services.Debris.AddItem=function()end
local vector=r.Vector3.new
local function instance(kind)
 local o=obj(kind)
 function o:Play() end
 return o
end
env.Instance.new=instance
local aurora=luau.load(fs.readFile("Aurora.luau"),{environment=env})()
local cam=workspace.CurrentCamera
local now=100
workspace.GetServerTimeNow=function() return now end
local shoulder={C0=cf.new(1,.5,0),Parent=ch}
local head={CFrame=cf.new(0,64.5,0),Parent=ch}
ch.FindFirstChild=function(self,name)
 return ({Head=head,HumanoidRootPart=root,RightShoulder=shoulder})[name]
end
local body={CFrame=cf.new(),Size=vector(1.72,1.62,1.65),Name="Пик"}
local wing={CFrame=cf.new(1,0,0),Size=vector(1,.2,.4),Name="Крыло"}
local beak={CFrame=cf.new(0,0,.8),Size=vector(.4,.2,.3),Name="Клюв"}
local pet={Clone=function()
 return {PrimaryPart=body,GetChildren=function()return {body,wing,beak} end}
end}
local notes=0
for _,width in {390,1600} do
 cam.ViewportSize=r.Vector2.new(width,840)
 cam.CameraType=r.Enum.CameraType.Custom
 cam.FieldOfView=70
 root.CFrame=cf.new(0,63,0)
 root.Position=root.CFrame.Position
 root.Parent=ch
 local scene=aurora(gui,p,pet,{},instance,function() notes+=1 end,R)
 for frame=0,139 do
  now=100+frame/30
  assert(scene.step(100,1/30))
  assert(cam.CameraType==r.Enum.CameraType.Scriptable and not gui.Enabled)
  assert(cam.CFrame.Position.Magnitude<200)
  if frame==118 then assert(body.Size.X>15 and beak.Size.X>8) end
 end
 root.Position=vector(R.islandX,63,0)
 assert(not scene.step(-1,.03))
 scene.step(-1,.03)
 assert(not gui.Enabled and cam.CameraType==r.Enum.CameraType.Custom and cam.FieldOfView==70)
 scene.stop()
 assert(gui.Enabled)
end
assert(notes==2)
print("Aurora camera, growth, beak, cleanup and musical keys OK")
