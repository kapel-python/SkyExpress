local fs=require("@lune/fs")
local r=require("@lune/roblox")
local luau=require("@lune/luau")
local function signal()
 local s={}
 function s:Connect(cb) self.fire=cb return {Disconnect=function() self.fire=nil end} end
 return s
end
local R=require("./Route")
local remote={OnClientEvent=signal()}
local rep={WaitForChild=function(_,key) return key=="Route" and R or remote end}
local run={RenderStepped=signal()}
function run:BindToRenderStep(name,priority,cb)
 assert(name=="ExpressFlight" and priority>r.Enum.RenderPriority.Camera.Value+2)
 self.RenderStepped.fire=cb
end
function run:UnbindFromRenderStep() self.RenderStepped.fire=nil end
local V,T=r.Vector3.new,r.CFrame.new
local root={Position=V(0,63,-R.start),Size=V(2,2,1),AssemblyLinearVelocity=V(0,0,0)}
local h={FloorMaterial=r.Enum.Material.Plastic,MoveDirection=V(0,0,0),WalkSpeed=17,Health=100,HipHeight=2}
local torso={CFrame=T(root.Position),Size=V(2,2,1)}
local ch={Humanoid=h,HumanoidRootPart=root,UpperTorso=torso,
 WaitForChild=function(self,name)return self[name] end,FindFirstChild=function(self,name)return self[name] end,
 FindFirstChildOfClass=function()return h end}
local events={}
local p={GetAttribute=function(self,k)return self[k]end,
 GetAttributeChangedSignal=function(self,key) events[key]=signal() return events[key] end,
 CameraMinZoomDistance=.5,CharacterRemoving=signal(),Loaded=true,Character=ch,CharacterAdded=signal(),Name="TestPilot",Phase="Lobby"}
local services={ReplicatedStorage=rep,RunService=run,Players={LocalPlayer=p,PlayerAdded=signal(),PlayerRemoving=signal(),GetPlayers=function() return {p} end},
 TweenService={Create=function()return {Play=function()end} end},Debris={AddItem=function()end}}
local objects={}
local function obj(k)
 local o={Name=k,Destroy=function(self) self.dead=true end,
  Clear=function(self)self.cleared=true end,PivotTo=function(self,c) self.pose=c end}
 table.insert(objects,o)
 return o
end
local function find(name)
 for _,o in objects do if o.Name==name then return o end end
end
local function countCoins(visible)
 local n=0
 for _,o in objects do
  if (o.Name=="Искра" or o.Name=="Суперискра") and o.PrimaryPart and (not visible or o.Parent) then n+=1 end
 end
 return n
end
local function prop(name,d)
 return {Name=name,IsA=function(_,k)return k=="Model" end,PrimaryPart=true,
  GetPivot=function()return T(0,75,-d)end,PivotTo=function(self,cf) self.pose=cf end}
end
local hand,parcel,rotor,planet=prop("Часы",-51),prop("Почта",-24),prop("Ветряк",232),prop("Орбита",1300)
local train=prop("Экспресс",-132)
local template={Clone=function() return train end}
function rep:WaitForChild(name)
 if name=="Экспресс" then return template end
 return name=="Route" and R or remote
end
function train:Destroy() self.dead=true end
local timetables,boarding={},{}
local prompt={}
local function get(self,name)return self[name] end
local map={FindFirstChild=get,WaitForChild=get,["Заказ"]={WaitForChild=get,Fragile=prompt},
 ["Винты"]={GetChildren=function()return {rotor}end},
 ["Движение"]={GetChildren=function()return {hand,parcel,planet}end}}
for world in R.courses do
 timetables[world]={}
 boarding[world]={}
 map["Расписание "..world]={WaitForChild=get,Display={WaitForChild=get,Departure=timetables[world]}}
 map["Посадка "..world]={FindFirstChild=get,Board=boarding[world]}
end
for i=1,7 do map["Призма "..i]={Position=V(R.islandX+32,60,-i*14)} end
local now=100
local workspace={FindFirstChild=get,GetServerTimeNow=function()return now end,WaitForChild=get,["Небесный экспресс"]=map,
 CurrentCamera={CFrame=T(0,69,43)}}
local gui={Destroying=signal()}
local env={game={IsLoaded=function()return true end,GetService=function(_,k)return services[k]end},task={spawn=function(f,...) f(...) end},
 script={Parent=gui},require=function(m)return m end,workspace=workspace,Instance={new=obj},
 os={clock=function()return now end},TweenInfo={new=function()return {}end}}
for _,k in {"Vector3","Color3","Enum","CFrame","NumberSequence","ColorSequence"} do env[k]=r[k] end
local aurora=luau.load(fs.readFile("CandyScene.luau"),{environment=env})()
local wait=rep.WaitForChild
local created,stopped=0,0
local function mockScene()
 created+=1
 return {step=function()return true end,stop=function() stopped+=1 end}
end
rep.WaitForChild=function(self,k) return k=="CandyScene" and mockScene or wait(self,k) end
luau.load(fs.readFile("Flight.luau"),{environment=env})()
local function frame(dt)
 now+=dt
 torso.CFrame=T(root.Position)
 run.RenderStepped.fire(dt)
 assert(not h.Jump and h.WalkSpeed==17,"visuals must never control movement")
end
local send=remote.OnClientEvent.fire
local function piece(class,props)
 props.IsA=function(_,kind)return kind==class end
 props.Parent=true
 return props
end
local body=piece("BasePart",{LocalTransparencyModifier=.15})
local name=piece("Humanoid",{DisplayDistanceType=r.Enum.HumanoidDisplayDistanceType.Viewer})
local hat=piece("BasePart",{LocalTransparencyModifier=0})
local peer={Character={DescendantAdded=signal(),GetDescendants=function() return {body,name} end},
 CharacterAdded=signal(),CharacterRemoving=signal(),GetAttribute=p.GetAttribute,changed=signal(),
 GetAttributeChangedSignal=function(self) return self.changed end,Phase="Lobby"}
services.Players.PlayerAdded.fire(peer)
assert(body.LocalTransparencyModifier==.15)
peer.Phase="Train"
peer.changed.fire()
peer.Character.DescendantAdded.fire(hat)
assert(body.LocalTransparencyModifier==1 and hat.LocalTransparencyModifier==1)
assert(name.DisplayDistanceType==r.Enum.HumanoidDisplayDistanceType.None)
peer.Phase="Lobby"
peer.changed.fire()
assert(body.LocalTransparencyModifier==.15 and hat.LocalTransparencyModifier==0)
assert(name.DisplayDistanceType==r.Enum.HumanoidDisplayDistanceType.Viewer)
peer.Phase="Train"
peer.changed.fire()
peer.CharacterRemoving.fire()
assert(body.LocalTransparencyModifier==.15)
peer.CharacterAdded.fire()
assert(body.LocalTransparencyModifier==1)
services.Players.PlayerRemoving.fire(peer)
assert(body.LocalTransparencyModifier==.15)
frame(.05)
local pet,bag,gem,trail=find("Пик"),find("Почтовая сумка"),find("Кристалл"),find("Trail")
assert(pet.Parent and bag.Parent and countCoins(false)==0)
assert(prompt.Enabled and gem.Transparency==1)
local pose,clock=pet.pose,hand.pose
frame(.08)
assert(pet.pose~=pose and clock~=hand.pose and parcel.pose and not rotor.pose and not planet.pose)
assert(string.find(timetables[1].Text,"Сначала заверши рейс"))
p.Cleared=#R.courses
for world,course in R.courses do
 p.World=world
 p.TrainArrival=now+R.approach
 frame(.2)
 assert(not boarding[world].Enabled and timetables[world].Text=="Поезд прибывает")
 assert(math.abs(train.pose.Position.X-course.origin)>10)
 frame(R.approach)
 assert(math.abs(train.pose.Position.X-course.origin)<.01)
 assert(timetables[world].Text=="Поезд ждёт • посадка")
 for index,board in boarding do assert(board.Enabled==(index==world)) end
 local parked=train.pose
 p.TrainArrival,p.TrainRetreat=nil,now
 frame(.4)
 assert(not boarding[world].Enabled and math.abs(train.pose.Position.X-course.origin)>5)
 p.TrainRetreat,p.TrainArrival=nil,now+.4
 frame(.45)
 assert(boarding[world].Enabled and train.pose==parked)
 p.TrainTarget=world%#R.courses+1
 p.Phase="Train"
 p.Departure=now+R.boarding
 p.TrainArrival=nil
 frame(.15)
 assert(train.Parent and train.pose==parked)
 frame(R.boarding+1)
 assert(not pet.Parent and not bag.Parent)
 assert(not boarding[world].Enabled and parked~=train.pose)
 assert(train.Parent)
 p.Phase="Lobby"
 p.Departure=nil
 frame(.1)
 assert(not train.Parent)
end
p.World=1
p.Fragile=true
events.Fragile.fire()
send("fragile")
assert(not prompt.Enabled and gem.Transparency==0)
workspace.CurrentCamera.CFrame=T(root.Position)
frame(.05)
assert(not pet.Parent and not bag.Parent)
workspace.CurrentCamera.CFrame=T(0,69,43)
p.Phase="Countdown"
root.Position=V(0,63,12)
send("face")
frame(.05)
assert(trail.cleared and not trail.Enabled and countCoins(true)>0)
local beforeResume=countCoins(true)
p.Restored="11"..string.rep("0",138)
events.Restored.fire()
frame(.05)
assert(countCoins(true)==beforeResume-2)
p.Restored=nil
events.Restored.fire()
frame(.05)
assert(countCoins(true)==beforeResume)
-- A lateral reversal blends over several frames without changing input.
h.MoveDirection=V(1,0,0)
frame(.4)
local bank=pet.pose.UpVector.X
h.MoveDirection=V(-1,0,0)
frame(.01)
assert(math.abs(pet.pose.UpVector.X-bank)<.12)
frame(.4)
assert(math.abs(pet.pose.UpVector.X-bank)>.3)
p.Phase="Running"
send("go")
h.MoveDirection=V(0,0,-1)
h.FloorMaterial=r.Enum.Material.Air
root.AssemblyLinearVelocity=V(0,30,-17)
local feather=find("Перо")
local folded=feather.CFrame.Position.X
for _=1,5 do frame(.04) end
assert(trail.Enabled and find("Толчок") and math.abs(feather.CFrame.Position.X-folded)>.2)
h.FloorMaterial=r.Enum.Material.Plastic
root.AssemblyLinearVelocity=V(0,0,-17)
frame(.05)
assert(find("Касание"))
local visible=countCoins(true)
send("pick",1)
send("pick",1)
frame(.05)
assert(countCoins(true)==visible-1)
p.Fragile=false
events.Fragile.fire()
send("broken")
send("face")
frame(.05)
assert(prompt.Enabled and gem.Transparency==1)
ch.UpperTorso=nil
ch.Torso=torso
p.CharacterAdded.fire(ch)
for j,at in {0,20,48,60,90,120,240,480,1000,1300,1600,1800} do
 root.Position=V(0,63,-at)
 p.Wins=j-1
 p.Boost=now+1.65
 events.Wins.fire()
 frame(.04)
 for _,evt in {"pick","combo","skin","boost","station","bought"} do send(evt,j) end
end
assert(planet.pose and rotor.pose and bag.Parent and countCoins(false)<#R.items/2)
p.Phase="Lobby"
send("restart")
frame(.05)
assert(countCoins(true)==0)
p.Phase="Countdown"
root.Position=V(0,63,12)
frame(.05)
assert(countCoins(true)==visible)
for world,course in R.courses do
 p.World=world
 events.World.fire()
 root.Position=V(course.origin,63,12)
 frame(.05)
 for _,o in objects do
  if (o.Name=="Искра" or o.Name=="Суперискра") and o.PrimaryPart and o.Parent then
   assert(math.abs(o.pose.Position.X-course.origin)<20)
  end
 end
 assert(countCoins(true)>0)
end
for _,state in {100,100,-1,105,105,-1,0} do
 p.CandyTrip=state
 frame(.06)
 if state~=0 then assert(countCoins(true)==0) end
end
assert(created==2 and stopped==2,"A quick second trip needs its own scene")
local replacement=table.clone(ch)
replacement.Humanoid={Health=100}
replacement.HumanoidRootPart={Position=V(1080,63,75)}
workspace.CurrentCamera.CameraType=r.Enum.CameraType.Scriptable
p.CharacterRemoving.fire(ch)
p.Character=replacement
p.CharacterAdded.fire(replacement)
assert(workspace.CurrentCamera.CameraSubject==replacement.Humanoid)
assert(workspace.CurrentCamera.CameraType==r.Enum.CameraType.Custom)
assert((workspace.CurrentCamera.CFrame.Position-replacement.HumanoidRootPart.Position).Magnitude<15)
p.Character=ch
gui.Destroying.fire()
assert(not run.RenderStepped.fire and pet.dead and bag.dead)
print("Flight: courier R6/R15, manual jump, landing, companion, scenery, fragile cargo, pooled pickups and restart OK")

-- Exercise the full cutscene at mobile and desktop aspect ratios.
env.UDim2=r.UDim2
services.Debris.AddItem=function()end
local vector=r.Vector3.new
local function instance(kind)
 local o=obj(kind)
 if kind=="TextButton" then o.Activated=signal() end
 function o:Play() end
 return o
end
env.Instance.new=instance
aurora=luau.load(fs.readFile("CandyScene.luau"),{environment=env})()
local face={Parent=ch,LocalTransparencyModifier=1,IsA=function(_,kind)return kind=="Decal" end}
function ch:GetDescendants() return {face} end
local cf=r.CFrame
local cam=workspace.CurrentCamera
now=100
workspace.GetServerTimeNow=function() return now end
local shoulder={IsA=function()return true end,C0=cf.new(1,.5,0),Parent=ch}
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
local notes,returns=0,0
for _,width in {390,1600} do
 cam.ViewportSize=r.Vector2.new(width,840)
 cam.CameraType=r.Enum.CameraType.Custom
 cam.FieldOfView=70
 root.CFrame=cf.new(0,63,0)
 root.Position=root.CFrame.Position
 root.Parent=ch
 local scene=aurora(gui,p,pet,{},instance,function() notes+=1 end,R,function() returns+=1 end)
 for frame=0,139 do
  now=100+frame/30
  assert(scene.step(100,1/30))
  assert(cam.CameraType==r.Enum.CameraType.Custom and p.CameraMinZoomDistance>=5 and not gui.Enabled)
  assert(cam.CFrame.Position.Magnitude<200)
  assert(face.LocalTransparencyModifier==0)
  if frame>=65 and frame<=118 then
   local pos=cam.CFrame:PointToObjectSpace(body.CFrame.Position)
   local half=-pos.Z*math.tan(math.rad(cam.FieldOfView/2))
   assert(math.abs(pos.X)<half*width/840 and math.abs(pos.Y)<half,"Pik offscreen "..frame)
  end
  if frame==118 then
   assert(body.Size.X>15 and beak.Size.X>8)
   local at=cam.CFrame:PointToObjectSpace(body.CFrame.Position)
   local half=-at.Z*math.tan(math.rad(cam.FieldOfView/2))
   assert(math.abs(at.X)<half*width/840 and math.abs(at.Y)<half)
  end
 end
 root.Position=vector(R.islandX,63,0)
 assert(not scene.step(-1,.03))
 scene.step(-1,.03)
 assert(not gui.Enabled and cam.CameraType==r.Enum.CameraType.Custom and cam.FieldOfView==70)
 for i=#objects,1,-1 do
  local button=objects[i]
  if button.Name=="LeaveClouds" then
   assert(button.Visible)
   button.Activated.fire()
   break
  end
 end
 scene.stop()
 assert(gui.Enabled)
end
assert(notes==2 and returns==2)
now=102
local interrupted=aurora(gui,p,pet,{},instance,function()end,R,function()end)
assert(interrupted.step(100,.03))
p.Character=nil
assert(not interrupted.step(100,.03))
interrupted.stop()
assert(gui.Enabled and p.CameraMinZoomDistance==.5 and cam.FieldOfView==70 and pet.Parent)
p.Character=ch
root.Position=vector(0,63,0)
local delayed=aurora(gui,p,pet,{},instance,function()end,R,function()end)
assert(delayed.step(100,.03))
assert(not delayed.step(-1,.03))
assert(cam.CameraSubject==h and p.CameraMinZoomDistance==.5)
root.Position=vector(R.islandX,63,12)
delayed.step(-1,.03)
assert((cam.CFrame.Position-root.Position).Magnitude<15 and cam.CameraSubject==h)
for i=1,7 do
 root.Position=map["Призма "..i].Position+vector(0,3,0)
 now+=.04
 delayed.step(-1,.03)
end
local goal
for _,o in objects do if o.Name=="CloudGoal" then goal=o end end
assert(goal and string.find(goal.Text,"7/7"),"All seven prisms collected")
delayed.stop()
now=102
local stalled=aurora(gui,p,pet,{},instance,function()end,R,function()end)
assert(stalled.step(100,.03))
now=107
assert(not stalled.step(100,.03))
assert(gui.Enabled and cam.CameraSubject==h and p.CameraMinZoomDistance==.5)
stalled.stop()
print("Aurora camera, growth, beak, cleanup and seven prisms OK")
