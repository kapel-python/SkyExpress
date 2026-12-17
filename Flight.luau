-- Local-only motion, companion, collectibles and optional running assistance.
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
 m.Parent=folder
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
local wings={}
for _,side in {-1,1} do
 ball("Глаз",side*.37,.12,.74,.195,.275,.16,ink)
 ball("Блик",side*.37-.02,.17,.81,.068,.07,.058,white)
 ball("Щёчка",side*.57,-.085,.6,.21,.115,.14,"FF957F")
 ball("Лапка",side*.31,-.74,.19,.33,.23,.47,honey)
 wings[side]=ball("Крыло",side*.96,.05,0,.87,.41,.69,white)
end
local function paint()
 local n=attr("Wins")
 hat.Color=C(if n>=5 then "FA58BE" elseif n>=3 then "A270FF" elseif n>=1 then "FF5374" else "22CEFF")
 visor.Color=C(if n>=5 then "7D56EC" elseif n>=3 then "6A37D9" elseif n>=1 then "BF2C61" else "007EDA")
end
paint()
player:GetAttributeChangedSignal("Wins"):Connect(paint)
local coins={}
for j,item in R.items do
 local pos=V(item.x,60+item.y,-item.d)
 local m=model(if item.high then "Суперискра" else "Искра")
 local size=if item.high then 1.22 else 1
 local rim=part(m,"Кант","Cylinder",V(.37,2.1,2.1)*size,item.high and "F25B46" or "ED8410",T(pos))
 m.PrimaryPart=rim
 part(m,"Золото","Cylinder",V(.42,1.85,1.85)*size,item.high and "FFAB26" or "FFDA27",T(pos))
 part(m,"Искра","Block",V(.48,.88,.88)*size,item.high and white or "FFF596",T(pos)*A(.785,0,0),true)
 if item.high then
  for _,side in {-1,1} do
   part(m,"Крылья","Block",V(.22,.43,1.2),white,T(pos+V(0,.15,side*1.52))*A(-side*.28,0,0))
   part(m,"Крылья","Block",V(.21,.32,.74),white,T(pos+V(0,-.25,side*1.36))*A(-side*.28,0,0))
  end
 end
 m.Parent=nil
 coins[j]={m=m,at=pos,got=false}
end
-- Track individual pickups via the same reliable remote as the HUD.
local excited=0
net.OnClientEvent:Connect(function(kind,a)
 local root=getRoot()
 if kind=="pick" then
  local item=coins[a]
  if not item then return end
  item.got=true
  item.m.Parent=nil
  burst(item.at,if R.items[a].high then 9 else 4,"FFDA38")
 elseif kind=="restart" then
  for _,item in coins do item.got=false end
 elseif kind=="station" or kind=="combo" or kind=="bought" or kind=="skin" or kind=="boost" then
  excited=os.clock()+.85
  if root then burst(root.Position+V(0,1,0),9,kind=="boost" and "5FFFE3" or lemon) end
 end
end)
local trails={}
local function attach(ch)
 local root=ch:WaitForChild("HumanoidRootPart",10)
 if not root or player.Character~=ch then return end
 trails={}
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
local blades={}
task.spawn(function()
 local map=workspace:WaitForChild("Небесный экспресс",20)
 local mill=map and map:WaitForChild("Винты",10)
 if mill then
  for _,m in mill:GetChildren() do
   if m:IsA("Model") then table.insert(blades,{model=m,cf=m:GetPivot()}) end
  end
 end
end)
local lastSteer,petPos,flyTime,accumulated=0,nil,0,0
local function guide(dt)
 local root,h=getRoot()
 if not root or not h then return end
 local steer=0
 if attr("Aurora")==0 and gui:GetAttribute("AutoRun") and attr("EndTime")==0 and player:GetAttribute("Loaded") then
  local jump
  local pos=root.Position
  steer,jump=R.guide(-pos.Z,pos.X,R.speed(attr("Speed")),R.jump(attr("Jump")),workspace.Gravity,attr("Boost")-workspace:GetServerTimeNow())
  if jump and h.FloorMaterial~=Enum.Material.Air then h.Jump=true end
 end
 if steer~=lastSteer then
  gui:SetAttribute("AssistX",steer)
  lastSteer=steer
 end
end
run:BindToRenderStep("ExpressGuide",Enum.RenderPriority.Input.Value+1,guide)
local scene
local function animate(dt)
 local state=attr("Aurora")
 if state~=0 and not scene then
  scene=require(rep:WaitForChild("Aurora"))(gui,player,pet,folder,part,burst,R)
 end
 if scene then
  if state==0 or not player.Character then
   scene.stop()
   scene=nil
   petPos=nil
  elseif scene.step(state,dt) then
   return
  end
 end
 local root,h=getRoot()
 if not root or not h then return end
 local now=os.clock()
 local pos=root.Position
 local boosted=attr("Boost")>workspace:GetServerTimeNow()
 local fast=boosted or now<excited
 local cam=workspace.CurrentCamera
 local close=cam and (cam.CFrame.Position-pos).Magnitude<3
 local target=pos+V(3.35,1.28+math.sin(now*3.1)*.27+(fast and .6 or 0),.55)
 if not petPos or (petPos-target).Magnitude>9 then petPos=target end
 petPos=petPos:Lerp(target,1-math.exp(-dt*17))
 local cf=T(petPos)*A(.08,-.24+.12*math.sin(now*2),math.sin(now*4)*.1)
 if close then
  pet.Parent=nil
 else
  if not pet.Parent then pet.Parent=folder end
  pet:PivotTo(cf)
  flyTime+=dt*(fast and 24 or 13)
  for side,wing in wings do
   wing.CFrame=cf*T(side*.75,0,0)*A(0,0,side*(math.sin(flyTime)*.68+.17))*T(.36*side,0,0)
  end
  if attr("Wins")>=5 then
   hat.Color=Color3.fromHSV((now*.2)%1,.76,1)
   visor.Color=Color3.fromHSV((now*.2+.18)%1,.84,1)
  end
 end
 for _,line in trails do
  local on=not close and h.MoveDirection.Magnitude>.1 and (fast or attr("Speed")>=2)
  if line.Enabled~=on then line.Enabled=on end
 end
 accumulated+=dt
 if accumulated<1/36 then return end
 accumulated=0
 for _,m in blades do
  if math.abs(m.cf.Position.Z-pos.Z)<290 then m.model:PivotTo(m.cf*A(0,0,now*.67)) end
 end
 for j,coin in coins do
  if not coin.got and math.abs(pos.Z-coin.at.Z)<162 then
   if not coin.m.Parent then coin.m.Parent=folder end
   local y=.25*math.sin(now*3+j*.58)
   coin.m:PivotTo(T(coin.at+V(0,y,0))*A(0,math.pi*.5+math.sin(now*2.8+j*.42)*.74,.09))
  elseif coin.m.Parent then coin.m.Parent=nil end
 end
end
local anim=run.RenderStepped:Connect(animate)
gui.Destroying:Connect(function()
 if scene then scene.stop() end
 anim:Disconnect()
 run:UnbindFromRenderStep("ExpressGuide")
 folder:Destroy()
 for _,item in coins do item.m:Destroy() end
end)
