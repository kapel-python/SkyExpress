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
w.Gravity=160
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
new("Tool",game:GetService("StarterPack"),R.candy,{RequiresHandle=false,CanBeDropped=false,ToolTip="Конфета Пика"})
new("ModuleScript",net,"Aurora",{Source=fs.readFile("Aurora.luau")})
new("RemoteEvent",net,"Courier")
new("Script",game:GetService("ServerScriptService"),"Dispatch",{Source=fs.readFile("Server.luau")})
local hud=new("ScreenGui",game:GetService("StarterGui"),"ExpressHUD",{ResetOnSpawn=false,DisplayOrder=5})
new("LocalScript",hud,"Cockpit",{Source=fs.readFile("Client.luau")})
new("LocalScript",hud,"Flight",{Source=fs.readFile("Flight.luau")})
local parent=new("Folder",w,"Небесный экспресс")
local ink,white,mint,gold="1D295B","FFFEF8","3FFFD3","FFB32A"
local function part(n,x,y,d,sx,sy,sz,c,solid,rot,shape,mat)
 return new("Part",parent,n,{Anchored=true,CanCollide=solid or false,CanTouch=false,CanQuery=solid or false,
 Size=V(sx,sy,sz),CFrame=CF(x,y+60,-d)*(rot or CF()),Color=C(c),Shape=E.PartType[shape or "Block"],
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
 local coat=({teal,"02B980","129FEC","FF5F4F","9A53ED","465DF9","FF8235"})[i+1]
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
 local txt=if i==0 then "СТАРТ" elseif i==6 then "ФИНИШ   •   МАЯК" else string.format("%02d",i).."   •   "..R.names[i+1]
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
local roadColors={"506CBB","4776C8","7466B7","6656B4","436BC4","5662AD"}
local function road(a,b,c,idx)
 local d,l=(a+b)/2,b-a
 part("Полотно",0,-1,d,32,2,l,roadColors[idx],true)
 part("Шасси",0,-3,d,26,2,l,ink)
 for _,k in sides do
  part("Кромка",k*15,-.15,d,2,.34,l,white,true)
  neon(k*16,.04,d,.38,.16,l,c)
  part("Борт",k*15,-1.7,d,2,2.4,l,ink)
  part("Рельс",k*15,-1,d,2.1,.38,l,c)
  part("Обочина",k*13.47,.014,d,1,.028,l,c)
  part("Разметка",k*12.32,.014,d,.23,.028,l,white)
  for j=1,math.floor(l/12) do
   local dd=a+j*12-6
   part("Штрих",k*5,.017,dd,.29,.034,4.5,"B3D9FF")
   part("Бордюр",k*15,.037,dd,1.7,.034,6,c)
  end
 end
end
road(-42,0,mint,1)
road(1080,1130,gold,6)
new("SpawnLocation",parent,"Отправление",{Size=V(8,1,8),Anchored=true,Neutral=true,Duration=0,Transparency=1,CFrame=CF(0,59.5,-R.start)})
arch(0,0,mint)
for i=1,6 do
 local a,c=(i-1)*180,R.colors[i]
 if i<3 then road(a,a+180,c,i) else
  local gap=(i-2)*3+2
  road(a,a+96-gap/2,c,i)
  road(a+96+gap/2,a+180,c,i)
  for _,k in sides do
   part("Обход",k*12,-.5,a+96,8,1,gap,white,true)
   part("Мостик",k*12,.02,a+96,7.2,.04,gap,teal)
   neon(k*8.15,.048,a+96,.45,.096,gap,mint)
   for _,j in sides do
    part("Стрелка",k*12+j*.89,.065,a+96,2.45,.07,.84,white,false,A(0,-j*.6,0))
   end
   neon(0,.046,a+96+k*(gap/2+.5),16,.092,1,red)
  end
  for j=-3,3 do
   part("Опасность",2*j,.041,a+94-gap/2,1.2,.08,1.81,lemon,false,A(0,-.4,0))
  end
 end
 if i>=2 then
  for _,d in {a+60,a+132} do
   local h=.8*i+.6
   part("Груз",0,h/2,d,14,h,2,"C43455",true)
   part("Бампер",0,h*.5,d-1.04,13.8,h*.82,.2,red)
   part("Крышка",0,h-.05,d,14.18,.27,2.3,"FF8868")
   for j=-3,3 do
    part("Шеврон",1.94*j,h/2,d-1.17,.92,h*.675,.09,white,false,A(0,0,-.36))
   end
   for _,k in sides do
    part("Уголок",6.86*k,h/2,d,.52,h,2.45,ink)
    neon(6.86*k,h+.03,d,.62,.34,2.52,lemon)
    for _,j in sides do
     part("Стрелка",9.86*k+j*.9,.05,d-2,2.55,.1,.84,mint,false,A(0,-j*.6,0))
    end
   end
  end
 end
 for j=1,5 do
  local d=a+j*34-10
  for _,k in sides do
   part("Метка",k*15.5,1,d,.75,2,.75,ink)
   neon(k*15.5,2,d,.84,.53,.84,c)
  end
 end
 arch(a+180,i,c)
end
for j,d in R.boosts do
 local x= j%2==0 and 0 or (j==1 and 0 or (math.ceil(j/2)%2==0 and 6 or -6))
 part("Разгон",x,.04,d,8,.08,10,ink)
 part("Турбина",x,.09,d,7.4,.08,9.4,"058BA8")
 for _,k in sides do
  neon(x+k*3.86,.13,d,.28,.1,9.8,mint)
  for h=-1,1 do neon(x+k*1.35,.17,d+h*2.74,3.68,.1,1.08,mint,A(0,-k*.53,0)) end
 end
end
require("./scenery")(part,orb,pillar,disk,neon,wings,new,parent)
require("./island")(part,orb,neon,new)
local bin=r.serializePlace(game)
local check=r.deserializePlace(bin)
print("Instances",#check:GetDescendants(),"bytes",#bin)
assert(check:GetService("ReplicatedStorage").Route.Source==fs.readFile("Route.luau"))
fs.writeFile("SkyExpress.rbxl",bin)
