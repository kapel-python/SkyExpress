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
local V,T=r.Vector3.new,r.CFrame.new
local root={Position=V(0,63,-R.start),Size=V(2,2,1),AssemblyLinearVelocity=V(0,0,0)}
local h={FloorMaterial=r.Enum.Material.Plastic,MoveDirection=V(0,0,0),WalkSpeed=17,Health=100,HipHeight=2}
local torso={CFrame=T(root.Position),Size=V(2,2,1)}
local ch={HumanoidRootPart=root,UpperTorso=torso,
 WaitForChild=function(self,name)return self[name] end,FindFirstChild=function(self,name)return self[name] end,
 FindFirstChildOfClass=function()return h end}
local events={}
local p={GetAttribute=function(self,k)return self[k]end,
 GetAttributeChangedSignal=function(self,key) events[key]=signal() return events[key] end,
 Loaded=true,Character=ch,CharacterAdded=signal(),Name="TestPilot",Phase="Lobby"}
local services={ReplicatedStorage=rep,RunService=run,Players={LocalPlayer=p},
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
local timetable={}
local prompt={}
local function get(self,name)return self[name] end
local map={FindFirstChild=get,WaitForChild=get,["Расписание"]={FindFirstChild=get,Display={FindFirstChild=get,Departure=timetable}},["Заказ"]={WaitForChild=get,Fragile=prompt},
 ["Винты"]={GetChildren=function()return {rotor}end},
 ["Движение"]={GetChildren=function()return {hand,parcel,planet,train}end}}
local now=100
local workspace={GetServerTimeNow=function()return now end,WaitForChild=get,["Небесный экспресс"]=map,
 CurrentCamera={CFrame=T(0,69,43)}}
local gui={Destroying=signal()}
local env={game={GetService=function(_,k)return services[k]end},task={spawn=function(f,...) f(...) end},
 script={Parent=gui},require=function(m)return m end,workspace=workspace,Instance={new=obj},
 os={clock=function()return now end},TweenInfo={new=function()return {}end}}
for _,k in {"Vector3","Color3","Enum","CFrame","NumberSequence","ColorSequence"} do env[k]=r[k] end
luau.load(fs.readFile("Flight.luau"),{environment=env})()
local function frame(dt)
 now+=dt
 torso.CFrame=T(root.Position)
 run.RenderStepped.fire(dt)
 assert(not h.Jump and h.WalkSpeed==17,"visuals must never control movement")
end
local send=remote.OnClientEvent.fire
frame(.05)
local pet,bag,gem,trail=find("Пик"),find("Почтовая сумка"),find("Кристалл"),find("Trail")
assert(pet.Parent and bag.Parent and countCoins(false)==0)
assert(prompt.Enabled and gem.Transparency==1)
local pose,clock=pet.pose,hand.pose
frame(.08)
assert(pet.pose~=pose and clock~=hand.pose and parcel.pose and not rotor.pose and not planet.pose)
local parked=train.pose
assert(timetable.Text=="Посадка  •  6 с")
now=110
frame(.05)
assert(parked~=train.pose and timetable.Text=="Прибытие через 18 с")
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
p.World=2
events.World.fire()
root.Position=V(R.aurora.origin,63,12)
frame(.05)
for _,o in objects do
 if o.Name=="Искра" and o.PrimaryPart and o.Parent then assert(o.pose.Position.X>1000) end
end
assert(countCoins(true)>0)
gui.Destroying.fire()
assert(not run.RenderStepped.fire and pet.dead and bag.dead)
print("Flight: courier R6/R15, manual jump, landing, companion, scenery, fragile cargo, pooled pickups and restart OK")
