local r=require("@lune/roblox")
local fs=require("@lune/fs")
local R=require("./Route")
local V,CF,A,C,E=r.Vector3.new,r.CFrame.new,r.CFrame.Angles,r.Color3.fromHex,r.Enum
local function new(kind,parent,name,props)
 local o=r.Instance.new(kind)
 o.Name=name
 for k,v in props or {} do o[k]=v end
 o.Parent=parent
 return o
end
local game=r.Instance.new("DataModel")
local w=game:GetService("Workspace")
w.Gravity=R.gravity
w.FallenPartsDestroyHeight=-42
w.StreamingEnabled=true
w.StreamingMinRadius=128
w.StreamingTargetRadius=384
local light=game:GetService("Lighting")
light.Brightness=2.3
light.ClockTime=13.7
light.GlobalShadows=true
light.Ambient=C("9B9BC7")
light.OutdoorAmbient=C("BDD2F5")
light.EnvironmentDiffuseScale=.4
new("Atmosphere",light,"Высота",{Density=.326,Offset=.14,Color=C("C5EFFF"),Decay=C("98A9F6"),Haze=1.48,Glare=.08})
new("BloomEffect",light,"Огни",{Intensity=.22,Size=20,Threshold=1.34})
new("ColorCorrectionEffect",light,"Лето",{Saturation=.105,Contrast=.04})
local net=game:GetService("ReplicatedStorage")
new("ModuleScript",net,"Route",{Source=fs.readFile("Route.luau")})
new("RemoteEvent",net,"Courier")
new("Script",game:GetService("ServerScriptService"),"Dispatch",{Source=fs.readFile("Server.luau")})
local hud=new("ScreenGui",game:GetService("StarterGui"),"ExpressHUD",{ResetOnSpawn=false,DisplayOrder=5})
new("LocalScript",hud,"Cockpit",{Source=fs.readFile("Client.luau")})
new("LocalScript",hud,"Flight",{Source=fs.readFile("Flight.luau")})
local parent=new("Model",w,"Небесный экспресс",{ModelStreamingMode=E.ModelStreamingMode.Persistent})
local ink,white,mint,gold="1D295B","FFFEF8","3FFFD3","FFB32A"
local course=R
local function part(n,x,y,d,sx,sy,sz,c,solid,rot,shape,mat)
 return new("Part",parent,n,{Anchored=true,CanCollide=solid or false,CanTouch=false,CanQuery=solid or false,
 Size=V(sx,sy,sz),CFrame=CF(course.origin+x,y+60,-d)*(rot or CF()),Color=C(c),Shape=E.PartType[shape or "Block"],
 Material=E.Material[mat or "SmoothPlastic"],CastShadow=mat~="Neon",TopSurface=E.SurfaceType.Smooth,BottomSurface=E.SurfaceType.Smooth})
end
local function neon(x,y,d,sx,sy,sz,c,rot)
 return part("Свет",x,y,d,sx,sy,sz,c,false,rot,nil,"Neon")
end
local function orb(x,y,d,a,b,z,c)
 if a==b and a==z then return part("Сфера",x,y,d,a,b,z,c,false,nil,"Ball") end
 -- Roblox's built-in sphere mesh follows all three dimensions of its block.
 local o=part("Овал",x,y,d,a,b,z,c)
 new("SpecialMesh",o,"Сфера",{MeshType=E.MeshType.Sphere,Scale=V(1,1,1)})
 return o
end
local function sign(x,y,d,sx,sy,txt,col)
 local o=part("Табло",x,y,d,sx,sy,.55,ink)
 local gui=new("SurfaceGui",o,"Надпись",{Face=E.NormalId.Back,CanvasSize=r.Vector2.new(sx*36,sy*36),LightInfluence=0})
 new("TextLabel",gui,"Текст",{Size=r.UDim2.fromScale(1,1),Text=txt,FontFace=r.Font.new("rbxasset://fonts/families/GothamSSm.json",E.FontWeight.Bold,E.FontStyle.Normal),TextColor3=C(col),TextScaled=true,BackgroundTransparency=1})
end
local pi=math.pi
local sides={-1,1}
local red,lemon,teal="FF5061","FFDE55","04B7AC"
-- Roundels face the runner along +Z. Pillars stand upright along +Y.
local function disk(x,y,d,radius,thick,c)
 return part("Медальон",x,y,d,thick,radius*2,radius*2,c,false,A(0,pi/2,0),"Cylinder")
end
local function pillar(x,y,d,radius,thick,c)
 return part("Колонна",x,y,d,thick,radius*2,radius*2,c,false,A(0,0,pi/2),"Cylinder")
end
local function wings(x,y,d,s)
 for _,k in sides do
  for j=0,2 do
   local span=5-j*1.1
   part("Крыло",x+k*(span*.5+1.6)*s,y+(1.45-1.08*j)*s,d,span*s,.95*s,.56*s,white,false,A(0,0,k*.19))
  end
 end
 disk(x,y,d,2.95*s,.8*s,ink)
 disk(x,y,d-.3*s,2.5*s,.65*s,gold)
 disk(x,y,d-.57*s,2.08*s,.58*s,lemon)
 part("Письмо",x,y,d-.94*s,2.88*s,1.96*s,.24*s,white)
 for _,k in sides do
  part("Печать",x+.67*k*s,y+.43*s,d-1.09*s,1.76*s,.24*s,.1*s,red,false,A(0,0,k*.55))
 end
end
local function arch(d,i,c)
 local coat=({teal,"02B980","129FEC","FF5F4F","9A53ED","465DF9","FF8235","5941CC","B43DCA","F55C81","F28B19"})[i+1]
 if course==R.aurora then coat=({"5745BD","1878AE","AF366A","148E90","7840B8","D46049"})[i+1] end
 local height=if i==0 then 16 else 19
 for _,k in sides do
  local x=k*17
  part("Стойка",x,height*.5,d,2.5,height,3.8,ink)
  part("Опора",x,2,d,3.4,5,4.35,coat)
  part("Накладка",x,5,d,3.1,1,4.15,c)
  part("Обтекатель",x,10.25,d,3,9.5,4,white)
  part("Вставка",x,10.25,d-2.05,1.35,7,.25,coat)
  neon(x,10.25,d-2.26,.62,5.8,.22,c)
  part("Свод",k*15.25,height-1.3,d,3.35,6.8,4.1,white,false,A(0,0,k*.78))
  disk(x,height-.48,d-1.95,2.28,1.05,coat)
  disk(x,height-.48,d-2.55,1.58,.4,white)
  disk(x,height-.48,d-2.85,1.1,.35,lemon)
  for j=0,2 do
   local dx,dd=k*(21+j*1.6),d+3+j*7.5
   part("Флагшток",dx,3.3,dd,.24,16,.24,ink)
   orb(dx,11.4,dd,.84,.84,.84,gold)
   part("Флаг",dx+k*2,9.1,dd,4,3.45,.24,if j==1 then lemon else coat)
   part("Эмблема",dx+k*2,9.1,dd-.16,1.25,1.25,.1,white,false,A(0,0,.785))
  end
  part("Ферма",k*20,-1.7,d+10,9,1.35,17,coat,false,A(0,0,-.18*k))
 end
 part("Арка",0,height,d,31,4.75,4.6,coat)
 part("Рамка",0,height,d-1.95,29.3,4.5,1.2,white)
 local txt=if i==0 then "СТАРТ" elseif i==course.count then "ФИНИШ   •   "..(course==R and "МАЯК" or "АВРОРА") else string.format("%02d",i).."   •   "..course.names[i+1]
 sign(0,height,d-2.45,28.2,3.72,txt,white)
 neon(0,height-2.4,d,27,.3,2.6,c)
 wings(0,height+4.43,d-1.82,.94)
 -- The alternating squares sit flush, outside the jump hazards.
 for j=0,15 do
  for row=0,1 do
   part("Клетка",-14.0625+j*1.875,.035,d-.9375+row*1.875,1.875,.07,1.875,if (j+row)%2==0 then white else ink)
  end
 end
 for _,k in sides do neon(0,.045,d+k*2.15,30,.09,.55,c) end
end
local roadColors={"506CBB","4776C8","7466B7","6656B4","436BC4","286BAE","393E84","512A8D","9D476F","465593"}
local function road(base,deck,c,idx)
 local x,y,w=deck.x,deck.y,deck.width
 local d,l=base+(deck.from+deck.to)/2,deck.to-deck.from
 local wide=w==32
 local edge=wide and 1 or .42
 part("Полотно",x,y-1,d,w,2,l,if course==R then roadColors[idx] else ({"283F80","4B3068","174765","3F296A","4D3563"})[idx],true)
 part("Шасси",x,y-2.85,d,w*.84,1.7,l-.4,ink)
 for _,k in sides do
  local rim=x+k*(w/2-edge)
  part("Кромка",rim,y-.15,d,edge*2,.34,l,white)
  neon(x+k*w/2,y-.08,d,.23,.19,l,c)
  part("Борт",rim,y-1.6,d,edge*2,2.4,l,ink)
  part("Рельс",rim,y-1,d,edge*2+.1,.38,l,c)
  if wide then
   part("Обочина",k*13.47,y+.014,d,1,.028,l,c)
   part("Разметка",k*12.32,y+.014,d,.23,.028,l,white)
  end
  for j=1,math.floor(l/12) do
   local dd=base+deck.from+j*12-6
   if wide then part("Штрих",k*5,y+.017,dd,.29,.034,4.5,"B3D9FF") end
   part("Бордюр",rim,y+.037,dd,1.7*edge,.034,6,c)
  end
 end
end
local function takeoff(deck,d)
 local y=deck.y
 neon(deck.x,y+.052,d-.32,deck.width,.104,.64,red)
 local n=math.floor(deck.width/4)
 for j=-n+1,n-1 do
  part("Опасность",deck.x+2*j,y+.052,d-1.66,1.06,.104,1.7,lemon,false,A(0,-.4,0))
 end
end
local function landing(deck,d)
 neon(deck.x,deck.y+.052,d+.25,deck.width,.104,.5,mint)
 for _,k in sides do
  part("Стрелка",deck.x+k*.85,deck.y+.06,d+2,2.3,.12,.74,mint,false,A(0,-k*.56,0))
 end
end
local lifts=new("Folder",parent,"Подъёмники")
local function cargo(deck,d,b)
 local x,w,h=deck.x,deck.width,b.height
 local tall=b.lane~=nil
 if tall then
  w=2*math.abs(b.lane)
  x=math.sign(b.lane)*(w/2-16)
  h=13.5
 end
 local y=deck.y
 local load=part("Груз",x,y+h/2,d,w,h,2,"C43455",true)
 if b.period then
  -- The whole animated face lives on one solid part. Its top never goes
  -- above the authored height, even at the crest of the cycle.
  load.Parent=lifts
  load:SetAttribute("Period",b.period)
  local gui=new("SurfaceGui",load,"Сигнал",{Face=E.NormalId.Back,CanvasSize=r.Vector2.new(960,112),LightInfluence=0})
  for j=0,11 do
   for _,k in sides do
    new("Frame",gui,"Стрелка",{Size=r.UDim2.fromOffset(36,12),Position=r.UDim2.fromOffset(22+j*80+14*k,24),
     BackgroundColor3=C(white),BorderSizePixel=0,Rotation=k*32})
   end
  end
  new("Frame",gui,"Лента",{Size=r.UDim2.fromOffset(960,7),BackgroundColor3=C(lemon),BorderSizePixel=0})
  for _,k in sides do
   part("Привод",k*16.5,y+2,d,1,6,2.4,ink)
   for i=1,4 do neon(k*16.5,y+i,d-1.22,.64,.48,.12,if i==4 then red else lemon) end
  end
  takeoff(deck,d-2.4)
  return
 end
 part("Бампер",x,y+h*.5,d-1.04,w-.4,h*.82,.2,red)
 part("Крышка",x,y+h-.05,d,w+.18,.27,2.3,"FF8868")
 if tall then
  -- Point to the open side from a distance, even when the floor is hidden.
  part("Панель",x,y+7,d-1.22,w-3,8.5,.4,ink)
  for _,side in sides do
   neon(x,y+7+4.4*side,d-1.43,w-3,.32,.16,gold)
   for j=-1,1 do
    neon(x+4*j,y+7+1.23*side,d-1.49,3.8,1,.16,mint,A(0,0,-side*math.sign(b.lane)*.78))
   end
  end
 else
  local n=math.floor(w/4)-1
  for j=-n,n do
   part("Шеврон",x+2*j,y+h*.5,d-1.17,.92,h*.675,.09,white,false,A(0,0,-.36))
  end
 end
 for _,k in sides do
  local rim=x+(w*.5-.14)*k
  part("Уголок",rim,y+h/2,d,.52,h,2.45,ink)
  neon(rim,y+h+.03,d,.62,.34,2.52,lemon)
  if tall then
   local side=math.sign(b.lane)
   for j=-1,1 do
    part("Стрелка",b.lane-.5*side,y+.06,d+j*2-4+k*.68,2,.12,.66,mint,false,A(0,k*side*.8,0))
   end
  end
 end
 if not tall then takeoff(deck,d-2.4) end
end
local function halo(x,y,d)
 -- Open at the bottom to keep the takeoff stripes and landing edge visible.
 for j=-6,6 do
  local a=j*pi/9
  local px,py=x+math.sin(a)*6.8,y+math.cos(a)*6.8
  local rot=A(0,0,-a)
  part("Сегмент кольца",px,py,d,2.46,.86,.92,gold,false,rot)
  neon(px,py,d-.51,2.18,.38,.16,j%3==0 and white or lemon,rot)
 end
end
new("SpawnLocation",parent,"Отправление",{Size=V(8,1,8),Anchored=true,Neutral=true,Duration=0,Transparency=1,CFrame=CF(0,59.5,-R.start)})
local function track()
local finish=course.count*R.length
road(0,{from=-42,to=0,width=32,x=0,y=0},mint,1)
road(finish,{from=0,to=50,width=32,x=0,y=0},gold,course.count)
arch(0,0,mint)
for i,stage in course.stages do
 local base,c=(i-1)*R.length,course.colors[i]
 for _,deck in stage.decks do road(base,deck,c,i) end
 local section=1
 for _,b in ipairs(stage) do
  local deck=stage.decks[section]
  if b.gap then
   takeoff(deck,base+deck.to)
   section+=1
   landing(stage.decks[section],base+stage.decks[section].from)
   if stage.rings then
    local spark=course.items[(i-1)*14+b.at/12]
    halo(spark.x,spark.y,base+b.at)
   end
  else
   cargo(deck,base+b.at,b)
  end
 end
 local express=stage.express
 if express then
  road(base,express,gold,i)
  landing(express,base+express.from)
  takeoff(express,base+express.to)
  for _,at in {express.from+6,express.to-6} do
   for _,k in sides do
    neon(express.x+.9*k,express.y+.07,base+at,2.6,.14,.8,lemon,A(0,-k*.55,0))
   end
  end
  sign(10,14,base+36,12,2.35,"ЭКСПРЕСС   •   14 м",lemon)
 end
 arch(base+R.length,i,c)
end
for j,d in course.boosts do
 local x=course.boostX(j)
 part("Разгон",x,.04,d,8,.08,10,ink)
 part("Турбина",x,.09,d,7.4,.08,9.4,"058BA8")
 for _,k in sides do
  neon(x+k*3.86,.13,d,.28,.1,9.8,mint)
  for h=-1,1 do neon(x+k*1.35,.17,d+h*2.74,3.68,.1,1.08,mint,A(0,-k*.53,0)) end
 end
end
end
track()
require("./scenery")(part,orb,pillar,disk,neon,wings,new,parent)
local platform=require("./platform")
platform(part,neon,new,parent,1)
course=R.aurora
track()
platform(part,neon,new,parent,2)
require("./aurora")(part,orb,pillar,disk,neon,wings,sign)
-- Keep the spawn area, all collision surfaces, interaction points and
-- animation pivots resident, even during long checkpoint teleports.
-- Only distant non-interactive scenery is eligible for spatial streaming.
local scenery=new("Folder",w,"Дальний план")
for _,obj in parent:GetChildren() do
 if obj:IsA("BasePart") and not obj.CanCollide and (obj.CFrame.Position.Z < -60 or obj.Name=="Облачный вал") then
  obj.Parent=scenery
 end
end
local bin=r.serializePlace(game)
local check=r.deserializePlace(bin)
print("Instances",#check:GetDescendants(),"bytes",#bin)
assert(check:GetService("ReplicatedStorage").Route.Source==fs.readFile("Route.luau"))
fs.writeFile("SkyExpress.rbxl",bin)
