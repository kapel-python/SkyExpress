-- Shared scene primitives. The publisher builds playable surfaces, while
-- each client draws the non-interactive trim after the player has joined.
return function(r,R,course,parent,new)
local V,CF,A,C,E=r.Vector3.new,r.CFrame.new,r.CFrame.Angles,r.Color3.fromHex,r.Enum
local ink,white,mint,gold="1D295B","FFFEF8","3FFFD3","FFB32A"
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
 if course==R.aurora then coat=({"5745BD","1878AE","AF366A","148E90","7840B8","D46049"})[i%6+1]
 elseif course==R then coat=i%2==0 and "16895C" or "508235"
 elseif course==R.courses[3] then coat=i%2==0 and "0B77BE" or "00989C"
 elseif course==R.courses[4] then coat=i%2==0 and "B83A3C" or "84336A" end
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
 local txt=if i==0 then "СТАРТ" elseif i==course.count then "ФИНИШ   •   "..course.names[i+1] else string.format("%02d",i).."   •   "..course.names[i+1]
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
local function trim(base,deck,c)
 local x,y,w=deck.x,deck.y,deck.width
 local d,l=base+(deck.from+deck.to)/2,deck.to-deck.from
 local wide=w==32
 local edge=wide and 1 or .42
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
  for j=1,math.floor(l/course.spacing) do
   local dd=base+deck.from+(j-.5)*course.spacing
   if wide then part("Штрих",k*5,y+.017,dd,.29,.034,course.spacing*.36,"B3D9FF") end
   part("Бордюр",rim,y+.037,dd,1.7*edge,.034,course.spacing*.5,c)
  end
 end
end
local function details()
 trim(0,{from=-42,to=0,width=32,x=0,y=0},mint)
 for i,stage in course.stages do
  local base,c=(i-1)*course.length,course.colors[i]
  for _,deck in stage.decks do trim(base,deck,c) end
  if stage.express then trim(base,stage.express,gold) end
  arch(base+course.length,i,c)
 end
 trim(course.count*course.length,{from=0,to=50,width=32,x=0,y=0},gold)
end
return {part=part,orb=orb,pillar=pillar,disk=disk,neon=neon,wings=wings,sign=sign,arch=arch,details=details,
 parent=parent,new=new,R=R,A=A,course=course}
end
