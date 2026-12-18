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
game:GetService("Players").RespawnTime=1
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
new("ModuleScript",net,"CandyScene",{Source=fs.readFile("CandyScene.luau")})
new("RemoteEvent",net,"Courier")
new("Script",game:GetService("ServerScriptService"),"Dispatch",{Source=fs.readFile("Server.luau")})
local hud=new("ScreenGui",game:GetService("StarterGui"),"ExpressHUD",{ResetOnSpawn=false,DisplayOrder=5})
new("LocalScript",hud,"Cockpit",{Source=fs.readFile("Client.luau")})
new("LocalScript",hud,"Flight",{Source=fs.readFile("Flight.luau")})
local backdrop=new("LocalScript",hud,"Landscape",{Source=fs.readFile("Landscape.luau")})
for _,name in {"Geometry","scenery","aurora","biomes","Track"} do
 new("ModuleScript",backdrop,name,{Source=fs.readFile(name..".luau")})
end
local parent=new("Folder",w,"Небесный экспресс")
local hazards=new("Folder",parent,"Ловушки")
local lifts=new("Folder",parent,"Подъёмники")
local platform=require("./platform")
local geometry=require("./Geometry")
local mint="3FFFD3"
local red,lemon="FF5061","FFDE55"
new("SpawnLocation",parent,"Отправление",{Size=V(8,1,8),Anchored=true,Neutral=true,Duration=0,Transparency=1,CFrame=CF(0,59.5,-R.start)})
for world,course in R.courses do
local g=geometry(r,R,course,parent,new)
local part,neon,arch=g.part,g.neon,g.arch
local roadColors={
 {"38775B","467C50","48784C","43694B","306455"},
 {"506CBB","4776C8","7466B7","6656B4","436BC4"},
 {"176A88","1A6681","265D86","1E7282","27577C"},
 {"633646","743C39","563448","673446","4D2B3D"},
 {"283F80","4B3068","174765","3F296A","4D3563"},
}
local function road(base,deck,idx)
 local x,y,w=deck.x,deck.y,deck.width
 local d,l=base+(deck.from+deck.to)/2,deck.to-deck.from
 part("Полотно",x,y-1,d,w,2,l,roadColors[world][(idx-1)%5+1],true)
end
local function takeoff(deck,d)
 local strip=neon(deck.x,deck.y+.052,d-R.dangerWidth/2,deck.width,.104,R.dangerWidth,red)
 strip.Name="Смертельная полоса"
 strip.CanTouch=true
 strip.Parent=hazards
end
local function landing(deck,d)
 neon(deck.x,deck.y+.052,d+.25,deck.width,.104,.5,mint)
end
local function cargo(deck,d,b)
 local x,w,h=deck.x,deck.width,b.height
 local tall=b.lane~=nil
 if tall then
  w=2*math.abs(b.lane)
  x=math.sign(b.lane)*(w/2-16)
  h=R.gateHeight
 end
 local y=deck.y
 local load=part("Груз",x,y+h/2,d,w,h,2,"C43455",true)
 if not tall then
  takeoff(deck,d-1)
  load.CanTouch=true
  load.Parent=hazards
 end
 if b.period then
  -- The whole animated face lives on one solid part. Its top never goes
  -- above the authored height, even at the crest of the cycle.
  load.Parent=lifts
  local gui=new("SurfaceGui",load,"Сигнал",{Face=E.NormalId.Back,CanvasSize=r.Vector2.new(960,112),LightInfluence=0})
  new("TextLabel",gui,"Стрелки",{Size=r.UDim2.fromScale(1,1),Text="⌄    ⌄    ⌄    ⌄    ⌄    ⌄    ⌄    ⌄",
   FontFace=r.Font.new("rbxasset://fonts/families/GothamSSm.json",E.FontWeight.Bold,E.FontStyle.Normal),
   TextColor3=C(lemon),TextScaled=true,BackgroundTransparency=1})
 end
end
local finish=course.count*course.length
road(0,{from=-42,to=0,width=32,x=0,y=0},1)
road(finish,{from=0,to=50,width=32,x=0,y=0},course.count)
arch(0,0,mint)
for i,stage in course.stages do
 local base=(i-1)*course.length
 for _,deck in stage.decks do road(base,deck,i) end
 local section=1
 for _,b in ipairs(stage) do
  local deck=stage.decks[section]
  if b.gap then
   takeoff(deck,base+deck.to)
   section+=1
   landing(stage.decks[section],base+stage.decks[section].from)
  else
   cargo(deck,base+b.at,b)
  end
 end
 local express=stage.express
 if express then
  road(base,express,i)
  landing(express,base+express.from)
  takeoff(express,base+express.to)
 end
end
for j,d in course.boosts do
 local x=course.boostX(j)
 part("Разгон",x,.04,d,8,.08,10,"1D295B")
end
-- A walk-in start line, visible before the client builds the scenery.
part("Стартовая зона",0,.13,-R.padZ,R.padWidth,.12,10,"086F72")
for _,side in {-1,1} do
 neon(side*(R.padWidth/2-.14),.22,-R.padZ,.28,.1,10,mint)
 for j=-1,1 do
  neon(side*1.8,.22,-R.padZ+j*2.8,4.3,.1,.72,mint,A(0,-side*.56,0))
 end
end
platform(part,neon,new,parent,world)
require("./biomes")(g,world,require("./depot"),require("./scenery"),require("./aurora"))
end
-- Clients clone the carriage only for their own journey.
parent["Движение"]["Экспресс"].Parent=net
local secret=geometry(r,R,R,parent,new)
require("./island")(secret.part,secret.orb,secret.neon,new)
local bin=r.serializePlace(game)
local check=r.deserializePlace(bin)
print("Instances",#check:GetDescendants(),"bytes",#bin)
assert(check:GetService("ReplicatedStorage").Route.Source==fs.readFile("Route.luau"))
fs.writeFile("SkyExpress.rbxl",bin)
