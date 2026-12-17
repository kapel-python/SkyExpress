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
w.StreamingEnabled=false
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
new("Tool",game:GetService("StarterPack"),R.candy,{RequiresHandle=false,CanBeDropped=false,ToolTip="Радужка • выбери на вокзале или на трассе"})
new("ModuleScript",net,"CandyScene",{Source=fs.readFile("CandyScene.luau")})
new("RemoteEvent",net,"Courier")
new("Script",game:GetService("ServerScriptService"),"Dispatch",{Source=fs.readFile("Server.luau")})
local hud=new("ScreenGui",game:GetService("StarterGui"),"ExpressHUD",{ResetOnSpawn=false,DisplayOrder=5})
new("LocalScript",hud,"Cockpit",{Source=fs.readFile("Client.luau")})
new("LocalScript",hud,"Flight",{Source=fs.readFile("Flight.luau")})
local backdrop=new("LocalScript",hud,"Landscape",{Source=fs.readFile("Landscape.luau")})
for _,name in {"Geometry","scenery","aurora"} do
 new("ModuleScript",backdrop,name,{Source=fs.readFile(name..".luau")})
end
local parent=new("Folder",w,"Небесный экспресс")
local lifts=new("Folder",parent,"Подъёмники")
local platform=require("./platform")
local geometry=require("./Geometry")
local sides,pi={-1,1},math.pi
local ink,white,mint,gold="1D295B","FFFEF8","3FFFD3","FFB32A"
local red,lemon="FF5061","FFDE55"
new("SpawnLocation",parent,"Отправление",{Size=V(8,1,8),Anchored=true,Neutral=true,Duration=0,Transparency=1,CFrame=CF(0,59.5,-R.start)})
for world,course in {R,R.aurora} do
local g=geometry(r,R,course,parent,new)
local part,neon,sign,arch=g.part,g.neon,g.sign,g.arch
local roadColors={"506CBB","4776C8","7466B7","6656B4","436BC4","286BAE","393E84","512A8D","9D476F","465593"}
local function road(base,deck,c,idx)
 local x,y,w=deck.x,deck.y,deck.width
 local d,l=base+(deck.from+deck.to)/2,deck.to-deck.from
 part("Полотно",x,y-1,d,w,2,l,if course==R then roadColors[idx] else ({"283F80","4B3068","174765","3F296A","4D3563"})[idx],true)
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
  local gui=new("SurfaceGui",load,"Сигнал",{Face=E.NormalId.Back,CanvasSize=r.Vector2.new(960,112),LightInfluence=0})
  new("TextLabel",gui,"Стрелки",{Size=r.UDim2.fromScale(1,1),Text="⌄    ⌄    ⌄    ⌄    ⌄    ⌄    ⌄    ⌄",
   FontFace=r.Font.new("rbxasset://fonts/families/GothamSSm.json",E.FontWeight.Bold,E.FontStyle.Normal),
   TextColor3=C(lemon),TextScaled=true,BackgroundTransparency=1})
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
platform(part,neon,new,parent,world)
if world==1 then
 require("./scenery")(g,require("./depot"))
else
 require("./aurora")(g,true)
end
end
local secret=geometry(r,R,R,parent,new)
require("./island")(secret.part,secret.orb,secret.neon,new)
local bin=r.serializePlace(game)
local check=r.deserializePlace(bin)
print("Instances",#check:GetDescendants(),"bytes",#bin)
assert(check:GetService("ReplicatedStorage").Route.Source==fs.readFile("Route.luau"))
fs.writeFile("SkyExpress.rbxl",bin)
