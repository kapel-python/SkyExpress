-- Local cutscene driven by the server clock. All geometry is disposable.
local V,T,A,C=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromHex
local function ease(t,a,b)
 local u=math.clamp((t-a)/(b-a),0,1)
 return u*u*(3-2*u)
end
-- Local collectibles are cosmetic. Their positions come from the server-built islands.
local function clouds(overlay,folder,part,burst,R)
 local map=workspace:FindFirstChild("Небесный экспресс")
 local group=Instance.new("Folder")
 group.Name="Созвездие Пика"
 group.Parent=folder
 local label=Instance.new("TextLabel")
 label.Name="CloudGoal"
 label.BackgroundTransparency=1
 label.TextScaled=true
 label.Font=Enum.Font.GothamBold
 label.TextColor3=C("FFFFFF")
 label.TextStrokeTransparency=.2
 label.Size=UDim2.new(.88,0,0,24)
 label.Position=UDim2.new(.06,0,0,119)
 label.Parent=overlay
 local collected,complete=0,nil
 local center=V(R.islandX,60,0)
 local jewels,stars={},{}
 for i,c in R.spectrum do
  local plate=map and map:FindFirstChild("Призма "..i)
  if plate then
   local origin=plate.Position+V(0,1,0)
   local gem=part(group,"Грань","Block",V(1.7,1.7,1.7),c,T(origin),true)
   local core=part(group,"Иней","Block",V(1.76,1.76,1.76),"FFFFFF",T(origin),false)
   core.Transparency=.77
   jewels[i]={gem=gem,core=core,pos=origin}
  end
  for j=0,3 do
   local a=(j*7+i)*math.pi/14
   local pos=center+V(math.sin(a)*(67+i),6+(i*17+j*4)%30,math.cos(a)*(67+i))
   local ray=part(group,"Луч","Block",V(.22,2.5,.22),c,T(pos),true)
   local cross=part(group,"Луч","Block",V(1.8,.22,.22),c,T(pos),true)
   table.insert(stars,{pos=pos,ray=ray,cross=cross})
  end
 end
 local function animate(p,t)
  for i,s in stars do
   local a=t*1.3+i*2.4
   local cf=T(s.pos+V(0,2*math.sin(a),0))*A(0,i*math.pi/14,math.sin(a)*.5)
   s.ray.CFrame=cf
   s.cross.CFrame=cf
  end
  for i,j in jewels do
   local delta=p-j.pos
   if not j.at and delta.Y>0 and delta.Y<5.4 and delta.X^2+delta.Z^2<36 then
    j.at=t
    collected+=1
    burst(j.pos+V(0,4,0),12,R.spectrum[i])
    if collected==7 then complete=t end
   end
   local idle=j.pos+V(0,3.5+.55*math.sin(t*2.7+i),0)
   local pos,scale=idle,1
   if j.at then
    -- Collected shards orbit the player, then unfold into a rainbow crown.
    local u=ease(t-j.at,0,.7)
    local a=i*math.pi*2/7+t*1.4
    local offset=V(math.cos(a)*2.8,1.8+.45*math.sin(a*2),math.sin(a)*2.8)
    if complete then
     local v=ease(t-complete,0,1.15)
     offset=offset:Lerp(V(math.cos(a)*1.5,4.1+.2*math.sin(a*3),math.sin(a)*1.5),v)
     if not j.lit and t-complete>=i*.19 then
      j.lit=true
      burst(p+V(6*math.cos(a),6+i%3,6*math.sin(a)),16,R.spectrum[i])
     end
    end
    pos=idle:Lerp(p+offset,u)+V(0,4*math.sin(u*math.pi),0)
    scale=1-.74*u
   end
   local cf=T(pos)*A(0,t*2+i,0)*A(.62,0,math.pi/4)
   j.gem.CFrame=cf
   j.core.CFrame=cf
   j.gem.Size=V(1.7,1.7,1.7)*scale
   j.core.Size=V(1.76,1.76,1.76)*scale
  end
  label.Visible=t>=3.6 or collected>0
  label.Text=if complete then "7/7  •  Радужная корона!" else "Собери призмы на облаках  •  "..collected.."/7"
  return collected
 end
 return group,animate
end
return function(gui,player,pet,folder,part,burst,R,leaveIsland)
 local camera=workspace.CurrentCamera
 local oldFov=camera.FieldOfView
 local oldZoom=player.CameraMinZoomDistance
 local ch=player.Character
 local root=ch:FindFirstChild("HumanoidRootPart")
 local head=ch:FindFirstChild("Head")
 local hand=ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm")
 local shoulder=ch:FindFirstChild("RightShoulder",true) or ch:FindFirstChild("Right Shoulder",true)
 if shoulder and not shoulder:IsA("Motor6D") then shoulder=nil end
 local rest=shoulder and shoulder.C0
 local base=root and root.CFrame
 local fx=Instance.new("Folder")
 fx.Parent=folder
 local pink=Instance.new("ColorCorrectionEffect")
 pink.Parent=camera
 local overlay=Instance.new("ScreenGui")
 overlay.IgnoreGuiInset=true
 overlay.DisplayOrder=20
 overlay.ResetOnSpawn=false
 overlay.Parent=gui.Parent
 local veil=Instance.new("Frame")
 veil.BackgroundColor3=C("270F40")
 veil.BackgroundTransparency=1
 veil.Size=UDim2.fromScale(1,1)
 veil.Parent=overlay
 local title=Instance.new("TextLabel")
 title.Size=UDim2.fromScale(.88,.09)
 title.BackgroundTransparency=1
 title.TextColor3=C("FFF3CA")
 title.TextStrokeTransparency=.3
 title.TextScaled=true
 title.Font=Enum.Font.GothamBold
 title.Text="Станция 0  •  Поющие облака"
 title.Visible=false
 title.Parent=veil
 local hint=Instance.new("TextButton")
 hint.Name="LeaveClouds"
 hint.Text="Вернуться"
 hint.Font=Enum.Font.GothamBold
 hint.TextSize=17
 hint.TextColor3=C("251C50")
 hint.BackgroundColor3=C("81FFE0")
 hint.Position=UDim2.new(.5,-76,0,66)
 hint.Size=UDim2.fromOffset(152,44)
 hint.Visible=false
 hint.Parent=veil
 Instance.new("UICorner").Parent=hint
 hint.Activated:Connect(leaveIsland)
 title.Position=UDim2.new(.06,0,0,119)
 local function ping(rate)
  local s=Instance.new("Sound")
  s.SoundId="rbxasset://sounds/electronicpingshort.wav"
  s.PlaybackSpeed=rate
  s.Volume=.26
  s.Parent=overlay
  s:Play()
  game:GetService("Debris"):AddItem(s,3)
 end
 local function sphere(color)
  return part(fx,"Призма","Ball",V(1,1,1),color,T(),false)
 end
 local candy,band,shine=sphere("FF459B"),sphere("71FFED"),sphere("FFFFFF")
 local giant=pet:Clone()
 giant.Parent=fx
 local pieces={}
 for _,o in giant:GetChildren() do
  -- Never freeze a frame from the companion's idle blink.
  if o.Name=="Глаз" then o.Size=V(.195,.275,.16) end
  if o.Name=="Блик" then o.Transparency=0 end
  local rel=giant.PrimaryPart.CFrame:ToObjectSpace(o.CFrame)
  table.insert(pieces,{o=o,v=rel.Position,size=o.Size})
 end
 local mouth,tongue,jaw=sphere("351034"),sphere("FF5A97"),sphere("FF9E23")
 local ribbons={}
 for i=1,56 do
  ribbons[i]=part(fx,"Спектр","Block",V(.1,.1,.1),R.spectrum[(i-1)%7+1],T(),true)
 end
 -- The default first-person controller can leave the head and accessories locally hidden.
 local visible={}
 for _,item in ch:GetDescendants() do
  if item:IsA("BasePart") or item:IsA("Decal") then table.insert(visible,item) end
 end
 local function reveal()
  for _,item in visible do
   if item.Parent and item.LocalTransparencyModifier~=0 then item.LocalTransparencyModifier=0 end
  end
 end
 local function follow(current)
  local avatar=player.Character
  local human=avatar and avatar:FindFirstChildOfClass("Humanoid")
  local anchor=avatar and avatar:FindFirstChild("HumanoidRootPart")
  if not current or not human or not anchor then return end
  current.CameraSubject=human
  current.CameraType=Enum.CameraType.Custom
  current.FieldOfView=oldFov
  current.Focus=T(anchor.Position+V(0,1.5,0))
  current.CFrame=CFrame.lookAt(anchor.Position+V(0,5,11),current.Focus.Position)
 end
 local restored=false
 local function release()
  if restored then return end
  restored=true
  player.CameraMinZoomDistance=oldZoom
  camera.FieldOfView=oldFov
  follow(workspace.CurrentCamera)
  reveal()
  pet.Parent=folder
  if rest and shoulder.Parent then shoulder.C0=rest end
  fx:Destroy()
  gui.Enabled=true
 end
 local scenery,animateClouds
 local stopped=false
 local function stop()
  if stopped then return end
  stopped=true
  release()
  follow(workspace.CurrentCamera)
  gui.Enabled=true
  if scenery then scenery:Destroy() end
  pink:Destroy()
  overlay:Destroy()
 end
 local arrived,lastNote,previous=nil,nil,-1
 local function step(state,dt)
  if not root or not root.Parent or player.Character~=ch or not head or not head.Parent then
   release()
   gui.Enabled=true
   hint.Visible=false
   title.Visible=false
   veil.BackgroundTransparency=1
   pink.Enabled=false
   return false
  end
  if state==-1 then
   if not arrived then
    release()
    veil.BackgroundTransparency=1
    if math.abs(root.Position.X-R.islandX)>30 then return false end
    arrived=os.clock()
    scenery,animateClouds=clouds(overlay,folder,part,burst,R)
    hint.Visible=true
    follow(workspace.CurrentCamera)
    ping(1.75)
   end
   gui.Enabled=false
   local age=os.clock()-arrived
   veil.BackgroundTransparency=ease(age,0,.65)
   local found=animateClouds(root.Position,age)
   title.Visible=age<3.6 and found==0
   title.TextTransparency=ease(age,2.7,3.6)
   title.TextStrokeTransparency=.3+.7*title.TextTransparency
   pink.TintColor=C("FFA3EE"):Lerp(C("FFFFFF"),ease(age,0,1.4))
   pink.Saturation=.12
   local p=root.Position
   local key=math.floor((p.X-R.islandX+14)/4)+1
   if math.abs(p.Z)>3 or p.Y>65 or not R.spectrum[key] then key=nil end
   if key and key~=lastNote then
    ping(.8*2^(({0,2,4,5,7,9,11})[key]/12))
    burst(p+V(0,2,0),12,R.spectrum[key])
   end
   lastNote=key
   return false
  end
  if restored then return false end
  gui.Enabled=false
  pet.Parent=nil
  -- Keep Roblox following the avatar even if a frame fails.
  player.CameraMinZoomDistance=math.max(oldZoom,5)
  reveal()
  local t=math.max(0,workspace:GetServerTimeNow()-state)
  local lift=ease(t,.06,.75)
  local bite=ease(t,.68,.94)
  local fly=ease(t,1.25,2.36)
  local grow=ease(t,2.12,3.42)
  local open=ease(t,3.18,3.88)
  local rush=ease(t,3.92,4.52)
  local snap=ease(t,4.39,4.58)
  for i,beat in {.04,.86,1.25,1.49,1.73,2.38,3.4,4.15} do
   if previous<beat and t>=beat then ping(({1,1.8,1,1.25,1.5,.85,.67,.5})[i]) end
  end
  previous=t
  pink.TintColor=C("FFFFFF"):Lerp(C("FF79C6"),ease(t,.78,1.4))
  pink.Saturation=.4*bite
  pink.Brightness=.19*math.sin(bite*math.pi)
  veil.BackgroundTransparency=1-ease(t,4.31,4.54)
  local raise=lift*(1-ease(t,.9,1.38))
  if rest then
   shoulder.C0=T(rest.Position)*A(1.85*raise,0,-.52*raise)*rest.Rotation
  end
  local lips=head.CFrame*T(0,-.17,-.6)
  local start=hand and hand.CFrame or base*T(1.4,0,0)
  local sweet=start:Lerp(lips,ease(t,.34,.86))*A(t*3,0,.58)
  local size=math.max(.02,1-bite)
  candy.CFrame=sweet
  candy.Size=V(.51,.68,.51)*size
  band.CFrame=sweet
  band.Size=V(.54,.19,.54)*size
  shine.CFrame=sweet*T(.11*size,.19*size,-.18*size)
  shine.Size=V(.11,.12,.1)*size
  for _,o in {candy,band,shine} do o.Transparency=bite end
  local scale=1+9.6*grow+1.25*math.sin(grow*math.pi*1.6)+1.2*open
  local arc=math.sin(fly*math.pi)
  local cf=base*T(1.68*(1-fly)+1.1*arc,1.4+2.6*arc+2.1*grow+.16*math.sin(t*6),
   .25-5*fly-10*grow-1.6*open+9*rush)*A(-.16*arc,-.46*(1-fly),-.38*arc+.045*math.sin(t*5))
  local gap=open*(1-snap)
  for _,piece in pieces do
   local o,v=piece.o,piece.v
   local rot=T()
   local dims=piece.size
   if o.Name=="Крыло" then
    local side=math.sign(v.X)
    rot=A(0,0,side*(.35+.78*math.sin(t*16)))
    v=V(side*.76,0,0)+rot:VectorToWorldSpace(V(side*.37,0,0))
   elseif o.Name=="Клюв" then
    v=V(0,-.11+.23*gap,.85+.14*gap)
    dims=V(.43+.61*gap,.24,.35+.13*gap)
   end
   o.Size=dims*scale
   o.CFrame=cf*T(v*scale)*rot
  end
  local function bill(o,y,z,w,h,b)
   o.Transparency=1-math.min(1,gap*8)
   o.Size=V(w*scale,math.max(.01,h*scale*gap),b*scale)
   o.CFrame=cf*T(0,y*scale,z*scale)
  end
  bill(mouth,-.21,.915,1.03,.79,.22)
  bill(tongue,-.43,1.016,.61,.22,.07)
  bill(jaw,-.13-.47*gap,.93,.91,.2,.4)
  for i,o in ribbons do
   local u=(i-1)/56
   local a=u*math.pi*4+t*3
   local radius=1.1+u*3.2+grow*3
   o.CFrame=base*T(math.cos(a)*radius,1+math.sin(a)*radius,-u*9+1)*A(0,0,a)
   o.Size=V(.12,.25+radius*.17,.12)
   o.Transparency=1-.85*bite*(1-rush)
  end
  local orbit=ease(t,.95,3.75)
  local angle=-1.05+2.35*orbit
  local zoom=math.max(1,1.17*camera.ViewportSize.Y/math.max(1,camera.ViewportSize.X))
  local distance=(6+7*grow)*zoom
  local eye=V(math.cos(angle)*distance,2.4+grow*2,math.sin(angle)*distance)
  eye=eye:Lerp(V(0,2.1,4),rush)
  local aim=V(0,1.2+grow,-.4-10*orbit)
  camera.Focus=T(base:PointToWorldSpace(aim))
  camera.CFrame=CFrame.lookAt(base:PointToWorldSpace(eye),camera.Focus.Position)*A(0,0,.065*math.sin(t*4)*bite)
  camera.FieldOfView=59+12*math.sin(grow*math.pi)+22*rush
  return true
 end
 local failed=false
 local function guardedStep(state,dt)
  if failed or stopped then return false end
  if state>0 and workspace:GetServerTimeNow()-state>R.swallow+.5 then
   stop()
   return false
  end
  local ok,result=pcall(step,state,dt)
  if not ok then
   failed=true
   stop()
   warn("CandyScene",result)
   return false
  end
  return result
 end
 return {step=guardedStep,stop=stop}
end
