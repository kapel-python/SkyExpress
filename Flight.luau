-- Local visuals only. Movement and jumping are always driven by the player.
local players=game:GetService("Players")
local run=game:GetService("RunService")
local rep=game:GetService("ReplicatedStorage")
local tween=game:GetService("TweenService")
local debris=game:GetService("Debris")
local player=players.LocalPlayer
local gui=script.Parent
local R=require(rep:WaitForChild("Route"))
local net=rep:WaitForChild("Courier")
local C,V,T,A=Color3.fromHex,Vector3.new,CFrame.new,CFrame.Angles
local folder=Instance.new("Folder")
folder.Name="Рейс • "..player.Name
folder.Parent=workspace
local white,ink,lemon,honey="FFFDF3","262357","FFDD37","FF9C21"
local function part(parent,name,shape,size,color,cf,glow)
 local o=Instance.new("Part")
 o.Name=name
 o.Anchored=true
 o.CanCollide=false
 o.CanTouch=false
 o.CanQuery=false
 o.CastShadow=false
 if shape=="Ball" then
  local mesh=Instance.new("SpecialMesh")
  mesh.MeshType=Enum.MeshType.Sphere
  mesh.Parent=o
 else
  o.Shape=Enum.PartType[shape]
 end
 o.Size=size
 o.Color=C(color)
 o.Material=if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
 o.CFrame=cf
 o.Parent=parent
 return o
end
local function model(name)
 local m=Instance.new("Model")
 m.Name=name
 return m
end
local function attr(k) return player:GetAttribute(k) or 0 end
local function getRoot()
 local ch=player.Character
 return ch and ch:FindFirstChild("HumanoidRootPart"),ch and ch:FindFirstChildOfClass("Humanoid")
end
local function burst(pos,count,color)
 for j=1,count do
  local a=j*2.4
  local p=part(folder,"Блик","Block",V(.22,.38,.16),j%2==0 and color or white,T(pos)*A(0,0,a),true)
  local dir=V(math.sin(a)*2,1.3+math.cos(a)*1.8,math.sin(a+.5))
  tween:Create(p,TweenInfo.new(.38,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
   {CFrame=T(pos+dir)*A(a,1,a+1),Size=V(.055,.055,.055),Transparency=1}):Play()
  debris:AddItem(p,.45)
 end
end

-- Пик, a small winged courier. The cap palette follows completed deliveries.
local pet=model("Пик")
local function ball(name,x,y,z,w,h,b,col)
 return part(pet,name,"Ball",V(w,h,b),col,T(x,y,z))
end
local body=ball("Пик",0,0,0,1.72,1.62,1.65,lemon)
pet.PrimaryPart=body
ball("Грудка",0,-.32,.37,1.33,.94,.98,"FFF5C9")
local visor=ball("Козырёк",0,.59,.56,1.71,.14,1.22,"007EDA")
local hat=ball("Кепка",0,.65,0,1.66,.78,1.67,"22CEFF")
ball("Пуговка",0,1.06,0,.24,.14,.24,white)
ball("Значок",0,.8,.76,.32,.32,.12,white)
ball("Клюв",0,-.11,.85,.43,.24,.35,"FF822B")
local wings,eyes,glints,feet={},{},{},{}
for _,side in {-1,1} do
 eyes[side]=ball("Глаз",side*.37,.12,.74,.195,.275,.16,ink)
 glints[side]=ball("Блик",side*.37-.02,.17,.81,.068,.07,.058,white)
 ball("Щёчка",side*.57,-.085,.6,.21,.115,.14,"FF957F")
 feet[side]=ball("Лапка",side*.31,-.74,.19,.33,.23,.47,honey)
 wings[side]=ball("Крыло",side*.96,.05,0,.87,.41,.69,white)
end
local function paint()
 local n=attr("Wins")
 hat.Color=C(if n>=5 then "FA58BE" elseif n>=3 then "A270FF" elseif n>=1 then "FF5374" else "22CEFF")
 visor.Color=C(if n>=5 then "7D56EC" elseif n>=3 then "6A37D9" elseif n>=1 then "BF2C61" else "007EDA")
end
paint()
player:GetAttributeChangedSignal("Wins"):Connect(paint)

-- The courier bag rides the animated torso, without writing to rig joints or physics.
local bag=model("Почтовая сумка")
local function panel(name,x,y,z,w,h,b,col,angle,glow)
 return part(bag,name,"Block",V(w,h,b),col,T(x,y,z)*A(0,0,angle or 0),glow)
end
local case=panel("Корпус",0,0,0,1.43,1.16,.52,"2453B5")
bag.PrimaryPart=case
local flap=panel("Клапан",0,.23,.26,1.47,.65,.1,"27CAFF")
panel("Конверт",0,0,.33,.92,.6,.08,white)
local feathers={}
for _,side in {-1,1} do
 panel("Ремешок",side*.59,0,.32,.11,1.16,.08,ink)
 panel("Застёжка",side*.59,-.18,.37,.18,.18,.06,lemon)
 panel("Сгиб",side*.22,.12,.38,.55,.06,.04,"FF586F",.55*side)
 feathers[side]={}
 for i=1,3 do
  feathers[side][i]=panel("Перо",0,0,0,1.34-.21*i,.18,.14,if i==3 then "78FFF5" else white)
 end
end
local gem=panel("Кристалл",0,0,.44,.33,.33,.28,"56F7FF",math.pi/4,true)
local precious,prompt
local function cargo()
 local intact=player:GetAttribute("Fragile")==true
 if intact==precious then return end
 precious=intact
 if prompt then prompt.Enabled=not intact end
 case.Color=C(intact and "F68E18" or "2453B5")
 flap.Color=C(intact and "FFE257" or "27CAFF")
 gem.Transparency=intact and 0 or 1
end
cargo()
player:GetAttributeChangedSignal("Fragile"):Connect(cargo)

-- Only allocate enough models for the currently visible stretch of track.
local pool={normal={},high={}}
local coins={}
local course
local function makeCoin(high)
 local m=model(if high then "Суперискра" else "Искра")
 local size=if high then 1.22 else 1
 m.PrimaryPart=part(m,"Кант","Cylinder",V(.37,2.1,2.1)*size,high and "F25B46" or "ED8410",T())
 part(m,"Золото","Cylinder",V(.42,1.85,1.85)*size,high and "FFAB26" or "FFDA27",T())
 part(m,"Искра","Block",V(.48,.88,.88)*size,high and white or "FFF596",A(.785,0,0),true)
 if high then
  for _,side in {-1,1} do
   part(m,"Крылья","Block",V(.22,.43,1.2),white,T(0,.15,side*1.52)*A(-side*.28,0,0))
   part(m,"Крылья","Block",V(.21,.32,.74),white,T(0,-.25,side*1.36)*A(-side*.28,0,0))
  end
 end
 return m
end
local function release(coin)
 if not coin.m then return end
 coin.m.Parent=nil
 table.insert(coin.pool,coin.m)
 coin.m=nil
end
local restored
local function loadCourse()
 local nextCourse=R.course(player:GetAttribute("World") or 1)
 local mask=player:GetAttribute("Restored") or ""
 if course==nextCourse and restored==mask then return end
 restored=mask
 for _,coin in coins do release(coin) end
 table.clear(coins)
 course=nextCourse
 for j,item in course.items do
  coins[j]={at=V(course.origin+item.x,60+item.y,-item.d),got=mask:sub(j,j)=="1",pool=item.high and pool.high or pool.normal}
 end
end
loadCourse()
player:GetAttributeChangedSignal("World"):Connect(loadCourse)
player:GetAttributeChangedSignal("Restored"):Connect(loadCourse)
local function pickups(pos,now,show)
 for j,coin in coins do
  if show and not coin.got and math.abs(pos.Z-coin.at.Z)<162 then
   local high=course.items[j].high
   if not coin.m then coin.m=table.remove(coin.pool) or makeCoin(high) end
   local phase=now*3+j*.58
   local y=(high and .43 or .25)*math.sin(phase)
   local roll=if high then math.sin(phase*1.7)*.23 else .09
   coin.m:PivotTo(T(coin.at+V(0,y,0))*A(0,math.pi*.5+math.sin(now*2.8+j*.42)*.74,roll))
   if not coin.m.Parent then coin.m.Parent=folder end
  elseif coin.m then release(coin) end
 end
end

local trails={}
local airborne,airTime,lastPos,petPos,broken
local excited,flip,nod,land,spread,stride=0,-1,-1,-1,0,0
-- Changes of direction and take-off should not snap the courier's wings
-- between poses. Blend the visual motion independently of input and physics.
local lean,lift,runWeight,airWeight,restWeight=0,0,0,0,0
local function resetMotion()
 lean,lift,runWeight,airWeight,restWeight=0,0,0,0,0
 airborne,airTime,lastPos,petPos=nil,0,nil,nil
 excited,flip,nod,land,spread,stride=0,-1,-1,-1,0,0
 for _,line in trails do line:Clear() end
end
-- Track individual pickups via the same reliable remote as the HUD.
net.OnClientEvent:Connect(function(kind,a)
 local root=getRoot()
 local now=os.clock()
 if kind=="pick" then
  local item=coins[a]
  if not item or item.got then return end
  item.got=true
  release(item)
  nod=now
  burst(item.at,if course.items[a].high then 9 else 4,"FFDA38")
 elseif kind=="restart" then
  for _,item in coins do item.got=false release(item) end
  resetMotion()
 elseif kind=="face" then
  resetMotion()
 elseif kind=="broken" then
  broken=true -- Display shards at the checkpoint, after the teleport.
 elseif kind=="station" or kind=="combo" or kind=="bought" or kind=="skin" or kind=="boost" or kind=="go" or kind=="fragile" then
  excited=now+.85
  if kind=="station" or kind=="go" or kind=="skin" then flip=now end
  if root then burst(root.Position+V(0,1,0),9,kind=="boost" and "5FFFE3" or lemon) end
 end
end)
local function attach(ch)
 local root=ch:WaitForChild("HumanoidRootPart",10)
 if not root or player.Character~=ch then return end
 local human=ch:WaitForChild("Humanoid",10)
 if player.Character~=ch then return end
 local camera=workspace.CurrentCamera
 if camera and human then
  camera.CameraSubject=human
  camera.CameraType=Enum.CameraType.Custom
  camera.Focus=T(root.Position+V(0,1.5,0))
  camera.CFrame=CFrame.lookAt(root.Position+V(0,5,11),camera.Focus.Position)
 end
 trails={}
 resetMotion()
 for _,side in {-1,1} do
  local a=Instance.new("Attachment")
  a.Position=V(side*.69,-1.15,.42)
  a.Parent=root
  local b=Instance.new("Attachment")
  b.Position=V(side*.42,-1.45,.42)
  b.Parent=root
  local line=Instance.new("Trail")
  line.Attachment0=a
  line.Attachment1=b
  line.Color=ColorSequence.new(C("FFFA97"),C(side==1 and "3BEEFF" or "FF7BD2"))
  line.Lifetime=.25
  line.LightEmission=.75
  line.MinLength=.07
  line.Enabled=false
  line.Transparency=NumberSequence.new(.08,1)
  line.WidthScale=NumberSequence.new(1,0)
  line.Parent=root
  table.insert(trails,line)
 end
end
player.CharacterAdded:Connect(attach)
if player.Character then task.spawn(attach,player.Character) end

-- Only hide the counter prompt for the courier already carrying this order.
task.spawn(function()
 local map=workspace:WaitForChild("Небесный экспресс",20)
 local counter=map and map:WaitForChild("Заказ",10)
 prompt=counter and counter:WaitForChild("Fragile",10)
 if prompt then prompt.Enabled=not precious end
end)

-- Hide only remote passengers, including accessories that load after boarding.
-- Restore the original local settings on arrival, respawn or HUD teardown.
local peers={}
local function restore(peer)
 local state=peers[peer]
 if not state.character then return end
 state.added:Disconnect()
 for object,entry in state.saved do
  if object.Parent then object[entry.key]=entry.value end
 end
 state.character,state.saved,state.added=nil,nil,nil
end
local function watch(peer)
 if peer==player or peers[peer] then return end
 local state={}
 peers[peer]=state
 local function hide(object)
  if not state.saved or state.saved[object] then return end
  local key,value
  if object:IsA("BasePart") then
   key,value="LocalTransparencyModifier",1
  elseif object:IsA("Decal") then
   key,value="Transparency",1
  elseif object:IsA("Humanoid") then
   key,value="DisplayDistanceType",Enum.HumanoidDisplayDistanceType.None
  elseif object:IsA("BillboardGui") or object:IsA("ParticleEmitter") or object:IsA("Trail")
   or object:IsA("Beam") or object:IsA("Highlight") or object:IsA("Light") then
   key,value="Enabled",false
  else
   return
  end
  state.saved[object]={key=key,value=object[key]}
  object[key]=value
 end
 local function sync()
  local ch=peer.Character
  if peer:GetAttribute("Phase")~="Train" or not ch then restore(peer) return end
  if ch==state.character then return end
  restore(peer)
  state.character,state.saved=ch,{}
  state.added=ch.DescendantAdded:Connect(hide)
  for _,object in ch:GetDescendants() do hide(object) end
 end
 state.phase=peer:GetAttributeChangedSignal("Phase"):Connect(sync)
 state.spawn=peer.CharacterAdded:Connect(sync)
 state.removal=peer.CharacterRemoving:Connect(function() restore(peer) end)
 sync()
end
local function forget(peer)
 local state=peers[peer]
 if not state then return end
 restore(peer)
 state.phase:Disconnect()
 state.spawn:Disconnect()
 state.removal:Disconnect()
 peers[peer]=nil
end
local joined=players.PlayerAdded:Connect(watch)
local left=players.PlayerRemoving:Connect(forget)
for _,peer in players:GetPlayers() do watch(peer) end

-- Scene objects are decorative anchored models. Rotate about their authored pivots.
local moving={}
local signs,docks={},{}
local train
task.spawn(function()
 if not game:IsLoaded() then game.Loaded:Wait() end
 local template=rep:WaitForChild("Экспресс")
 local model=template:Clone()
 train={model=model,cf=model:GetPivot()}
end)
task.spawn(function()
 local map=workspace:WaitForChild("Небесный экспресс",20)
 if not map then return end
 for world in R.courses do
  local board=map:WaitForChild("Расписание "..world,10)
  local display=board and board:WaitForChild("Display",10)
  signs[world]=display and display:WaitForChild("Departure",10)
  docks[world]=map:WaitForChild("Посадка "..world,10)
 end
 for _,name in {"Винты","Движение"} do
  local group=map:WaitForChild(name,10)
  if group then
   for _,m in group:GetChildren() do
    if m:IsA("Model") and m.PrimaryPart then
     local prop={model=m,cf=m:GetPivot(),kind=m.Name}
     table.insert(moving,prop)
    end
   end
  end
 end
end)
local function scenery(pos,now,serverTime)
 for world,sign in signs do
  local here=world==math.max(1,attr("World"))
  local docked,label=R.platformStatus(serverTime,here and attr("TrainArrival") or 0)
  if attr("Cleared")==0 then
   label="Сначала заверши рейс • "..R.course(world).title
   docked=false
  end
  if sign.Text~=label then sign.Text=label end
  local prompt=docks[world] and docks[world]:FindFirstChild("Board")
  if prompt then prompt.Enabled=docked and not player:GetAttribute("ChoosingRoute") and player:GetAttribute("Phase")=="Lobby" end
 end
 for j,m in moving do
  if math.abs(m.cf.Position.Z-pos.Z)>290 or math.abs(m.cf.Position.X-pos.X)>350 then continue end
  if m.kind=="Почта" then
   local phase=now*.8+j
   m.model:PivotTo(m.cf*T(0,1.2*math.sin(phase),0)*A(0,0,.07*math.cos(phase)))
  elseif m.kind=="Орбита" then
   m.model:PivotTo(m.cf*A(0,now*.42,0))
  elseif m.kind=="Часы" then
   m.model:PivotTo(m.cf*A(0,0,-math.pi*(serverTime%60)/30))
  elseif m.kind=="Ветряк" then
   m.model:PivotTo(m.cf*A(0,0,now*.67))
  end
 end
end

-- A quick expanding arc of paper flecks under the feet. No long-lived emitters.
local function impulse(at,landing)
 local count=landing and 8 or 5
 local radius=landing and 3.2 or 1.8
 for i=1,count do
  local a=i*math.pi*2/count
  local base=T(at)*A(0,a,0)
  local p=part(folder,landing and "Касание" or "Толчок","Block",V(.72,.12,.24),
   if i%2==0 then white else "73FFF1",base*T(0,0,.52),true)
  tween:Create(p,TweenInfo.new(.3,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
   {CFrame=base*T(0,.35,radius)*A(.8,0,.5),Transparency=1,Size=V(.25,.05,.05)}):Play()
  debris:AddItem(p,.35)
 end
end
local function courier(root,h,dt,now,boosted,close)
 local pos=root.Position
 local air=h.FloorMaterial==Enum.Material.Air
 local movingFast=h.MoveDirection.Magnitude>.1
 if lastPos and (lastPos-pos).Magnitude>10 then resetMotion() end
 lastPos=pos
 local blend=1-math.exp(-dt*12)
 lean+=(h.MoveDirection.X-lean)*blend
 local climb=if air then math.clamp(root.AssemblyLinearVelocity.Y/40,-1,1) else 0
 lift+=(climb-lift)*blend
 runWeight+=((movingFast and 1 or 0)-runWeight)*blend
 airWeight+=((air and 1 or 0)-airWeight)*blend
 if broken then
  burst(pos,12,"56F7FF")
  broken=nil
 end
 if airborne~=nil and airborne~=air and not close then
  local height=if h.HipHeight>0 then h.HipHeight+root.Size.Y*.5 else 3
  local floor=pos-V(0,height-.15,0)
  if air and root.AssemblyLinearVelocity.Y>5 then
   impulse(floor,false)
  elseif not air and airTime>.15 then
   impulse(floor,true)
   land=now
  end
 end
 airTime=if air then airTime+dt else 0
 airborne=air
 for _,line in trails do
  local on=not close and movingFast and (boosted or air or now<excited or attr("Speed")>=2)
  if line.Enabled~=on then line.Enabled=on end
 end
 local ch=player.Character
 local torso=ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso")
 if close or not torso then bag.Parent=nil return end
 stride+=dt*(3+(math.min(h.WalkSpeed,34)*.9-3)*runWeight)
 local bounce=math.sin(stride)*(.025+.045*runWeight*(1-airWeight))
 local spring=math.sin((now-land)*24)*math.exp(-10*(now-land))
 local cf=torso.CFrame*T(0,bounce-.35*spring,torso.Size.Z*.5+.22)*A(.11*spring+.09*lift,0,bounce*.65-.07*lean)
 bag:PivotTo(cf)
 if not bag.Parent then bag.Parent=folder end
 -- The feathers unfold on take-off, then overshoot slightly as the bag settles.
 local goal=if air then 1 elseif boosted then .78 else 0
 spread+=(goal-spread)*(1-math.exp(-dt*15))
 local angle=-1.38+spread*(1.68+.13*math.sin(stride))-.28*spring
 for side,fan in feathers do
  for i,feather in fan do
   local mount=cf*T(side*(.76+(i-1)*.12),.34-(i-1)*.17*spread,.12)
   feather.CFrame=mount*A(0,0,side*(angle-(i-1)*.12*spread-.22*lift)-.16*lean*spread)*T(side*feather.Size.X*.5,0,0)
  end
 end
end

local flyTime,lastBlink=0,0
local function companion(root,h,dt,now,boosted,close)
 if close then pet.Parent=nil petPos=nil return end
 local fast=boosted or now<excited
 local turn=math.clamp((now-flip)/.67,0,1)
 local hop=math.sin(turn*math.pi)
 local tilt=math.sin(math.clamp((now-nod)/.26,0,1)*math.pi)
 local drift=math.sin(now*1.85)
 local idle=player:GetAttribute("Phase")=="Lobby" and h.MoveDirection.Magnitude<.1
 restWeight+=((idle and 1 or 0)-restWeight)*(1-math.exp(-dt*7))
 local target=root.Position+V(3.35+restWeight*drift*.35,1.2+math.sin(now*3.1)*.27+
  (fast and .55 or 0)+hop*1.1-.22*tilt,.55-restWeight)
 if not petPos or (petPos-target).Magnitude>9 then petPos=target end
 petPos=petPos:Lerp(target,1-math.exp(-dt*17))
 local bank=math.sin(now*4)*.1-.28*lean
 local pitch=.08+.27*tilt-.22*airWeight-.12*lift
 local yaw=-.24+.12*drift+restWeight*(-.41+drift*.36)
 local cf=T(petPos)*A(pitch,yaw,bank+2*math.pi*turn*turn*(3-2*turn))
 pet:PivotTo(cf)
 if not pet.Parent then pet.Parent=folder end
 flyTime+=dt*(fast and 24 or 13+6*airWeight)
 local blink=math.clamp(1-math.abs(now%3.8-.12)*10,0,1)
 for side,wing in wings do
  wing.CFrame=cf*T(side*.75,0,0)*A(0,0,side*(math.sin(flyTime)*.68+.17))*T(.36*side,0,0)
  feet[side].CFrame=cf*T(.31*side,-.74+.2*airWeight,.19+side*.12*math.sin(flyTime*.45))
  if lastBlink~=blink then
   eyes[side].Size=V(.195,.275-blink*.24,.16)
   glints[side].Transparency=blink
  end
 end
 lastBlink=blink
 if attr("Wins")>=5 then
  hat.Color=Color3.fromHSV((now*.2)%1,.76,1)
  visor.Color=Color3.fromHSV((now*.2+.18)%1,.84,1)
 end
end
local accumulated=0
local phase
-- Load outside the render callback so consecutive frames cannot start overlapping scenes.
local makeScene=require(rep:WaitForChild("CandyScene"))
local function leaveIsland()
 if attr("CandyTrip")==-1 then net:FireServer("leaveClouds") end
end
local scene
local interrupted=false
local lastTrip=0
local removal=player.CharacterRemoving:Connect(function()
 interrupted=attr("CandyTrip")~=0
 if scene then scene.stop() scene=nil end
 petPos=nil
end)
local function animate(dt)
 local state=attr("CandyTrip")
 if state~=0 and lastTrip==0 then
  for _,coin in coins do release(coin) end
  for _,line in trails do line.Enabled=false line:Clear() end
 end
 -- A fast return and re-entry can replicate without an intermediate zero.
 if state>0 and state~=lastTrip then
  if scene then scene.stop() scene=nil petPos=nil end
  interrupted=false
 end
 lastTrip=state
 if state==0 then interrupted=false end
 local activeRoot,human=getRoot()
 if state~=0 and not interrupted and not scene and activeRoot and human and human.Health>0 then
  local ok,result=pcall(function()
   return makeScene(gui,player,pet,folder,part,burst,R,leaveIsland)
  end)
  if ok then scene=result else interrupted=true warn("CandyScene",result) end
 end
 if scene then
  if state==0 or not activeRoot or not human or human.Health<=0 then
   interrupted=state~=0
   scene.stop()
   scene=nil
   petPos=nil
  elseif scene.step(state,dt) then
   bag.Parent=nil
   return
  end
 end
 local root,h=getRoot()
 if not root or not h or h.Health<=0 then
  pet.Parent=nil
  bag.Parent=nil
  return
 end
 local now=os.clock()
 local serverTime=workspace:GetServerTimeNow()
 local boosted=attr("Boost")>serverTime
 local cam=workspace.CurrentCamera
 local close=cam and (cam.CFrame.Position-root.Position).Magnitude<3
 local nextPhase=player:GetAttribute("Phase")
 if train and math.abs(root.Position.Z-132)<300 then
  local world=math.max(1,attr("World"))
  local arrival,retreat=attr("TrainArrival"),attr("TrainRetreat")
  local departure=nextPhase=="Train" and attr("Departure") or 0
  local x
  if departure>0 then
   x=R.shuttle(world,serverTime,departure,player:GetAttribute("TrainTarget"))
  elseif arrival>0 or retreat>0 then
   local distance=arrival>0 and arrival-serverTime or serverTime-retreat
   local remaining=math.clamp(distance/R.approach,0,1)
   local direction=world==#R.courses and -1 or 1
   x=R.course(world).origin-direction*132*remaining^2
  end
  if x~=train.offset then
   if x then train.model:PivotTo(train.cf*T(x,0,0)) end
   train.model.Parent=x and folder or nil
   train.offset=x
  end
 end
 if nextPhase=="Finished" and phase~=nextPhase then
  excited,flip=now+.85,now
 end
 phase=nextPhase
 courier(root,h,dt,now,boosted,close or phase=="Train")
 companion(root,h,dt,now,boosted,close or phase=="Train")
 accumulated+=dt
 if accumulated<1/30 then return end
 accumulated%=1/30
 scenery(root.Position,now,serverTime)
 pickups(root.Position,now,state==0 and (phase=="Running" or phase=="Countdown"))
end
run:BindToRenderStep("ExpressFlight",Enum.RenderPriority.Camera.Value+3,animate)
gui.Destroying:Connect(function()
 if scene then scene.stop() end
 joined:Disconnect()
 left:Disconnect()
 for peer in peers do forget(peer) end
 if train then train.model:Destroy() end
 removal:Disconnect()
 run:UnbindFromRenderStep("ExpressFlight")
 pet:Destroy()
 bag:Destroy()
 folder:Destroy()
 for _,stock in pool do
  for _,item in stock do item:Destroy() end
 end
end)
