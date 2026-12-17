-- A polar observatory above a sea of ice. All coordinates are local to Aurora.
return function(g,core)
local R,A,pi=g.R,g.A,math.pi
local part,orb,pillar,disk,neon,wings,sign=g.part,g.orb,g.pillar,g.disk,g.neon,g.wings,g.sign
local sides={-1,1}
local ink,white,ice,mint,pink,gold="201C53","F3FAFF","71CEFF","58FFD9","FF92D6","FFCE56"
 local function star(x,y,d,s,c)
  for j=0,3 do
   neon(x,y,d,.42*s,(j%2==0 and 5 or 3)*s,.42*s,c,A(0,0,j*pi/4))
  end
  orb(x,y,d,1.5*s,1.5*s,1.5*s,white)
 end
 local function floe(x,y,d,s,c)
  pillar(x,y-5*s,d,9*s,7*s,ink)
  pillar(x,y-2*s,d,11*s,2.4*s,c)
  pillar(x,y-.5*s,d,12*s,1.3*s,white)
  pillar(x,y-9*s,d,6*s,1.3*s,ice)
  star(x,y-12*s,d,s,c)
 end
 local function crystal(x,y,d,s,c)
  for k=-1,1 do
   local h=(k==0 and 18 or 11)*s
   local a=-k*.34
   local rot=A(0,0,a)*A(0,.785,0)
   local px=x+k*4*s
   part("Призма",px,y+h*.42,d,4*s,h,4*s,c,false,rot)
   part("Грань",px-math.sin(a)*h*.5,y+h*(.42+.5*math.cos(a)),d,4*s,4*s,4*s,white,false,rot*A(.785,0,0))
   neon(px,y+h*.42,d-2.85*s,.28*s,h*.87,.24*s,mint,A(0,0,a))
  end
 end
 local function dome(x,y,d,s,c)
  pillar(x,y+5*s,d,9*s,10*s,ink)
  for j=1,3 do pillar(x,y+(j*4-2)*s,d,9.6*s,.55*s,c) end
  orb(x,y+10*s,d,19*s,17*s,19*s,white)
  orb(x,y+10*s,d,6*s,18*s,20*s,ink)
  for k=0,2 do
   local l=(12+3*k)*s
   part("Телескоп",x+l*.75,y+10*s+l*.66,d,6*s,5*s,5*s,
    if k==1 then ink else c,false,A(0,0,.72),"Cylinder")
  end
  for k=-2,2 do
   disk(x+k*3.35*s,y+6*s,d-(9-.65*k*k)*s,1.22*s,.6*s,gold)
  end
 end
 if core then
 -- Separate cloud banks intersect the railway between the two stations.
 for j=1,9 do
  for k=-2,2 do
   local x=-R.aurora.origin*j/10+17*math.sin(k*2+j)
   local size=56+7*math.cos(j+k)
   local y=if j>=3 and j<=7 then 5+7*math.sin(j) else -33
   orb(x,y,-132+k*33,size,size,size,k%2==0 and white or "DFF4FF").Name="Облачный вал"
  end
 end
 part("Полярный вокзал",0,-1,-81,60,2,78,"748AC9",true)
 part("Основание",0,-4,-81,56,4,74,ink)
 part("Ковёр",0,0,-81,16,.06,78,"39367D")
 for _,k in sides do
  part("Борт",k*29.5,1,-81,1,2,78,ink,true)
  neon(k*29.5,2,-81,1,.22,78,ice)
  neon(k*7.85,.04,-81,.28,.09,78,gold)
  for j=1,4 do
   local d=-48-j*15
   pillar(k*22,.9,d,4.6,1.8,ink)
   pillar(k*22,1.83,d,4.75,.25,pink)
   crystal(k*22,2,d,.55,j%2==0 and ice or pink)
  end
  part("Пилон",k*14,7,-43,2,14,2,ink,true)
  neon(k*14,7,-44.1,.38,12,.28,mint)
  star(k*14,15,-43,1.6,gold)
 end
 part("Шлагбаум",0,1.6,-41,32,3.2,1,ink,true)
 sign(0,1.8,-42,24,2.7,"СКОРОСТЬ И ПРЫЖОК   •   "..R.aurora.level.."+",gold)
 sign(0,13,-43,27,4,"АВРОРА   •   900 м",white)
 wings(0,17,-43,1)
 for j=1,8 do
  part("Роза ветров",0,.08,-75,1.4,.08,14,j%2==0 and ice or white,false,A(0,j*pi/8,0))
 end
 pillar(0,.15,-75,3.8,.18,ink)
 pillar(0,.26,-75,2,.14,gold)
  return
 end
 for i,c in R.aurora.colors do
  local base=(i-1)*R.length
  orb(0,-62,base+70,520,48,310,"8EABED").CastShadow=false
  for _,k in sides do
   -- Translucent ribbons follow a wave behind the islands.
   for j=0,11 do
    local d=base+j*15
    local a=d*.029+k
    local x=k*(112+14*math.cos(a))
    local y=38+13*math.sin(a)
    local curtain=neon(x,y,d,1,29,18,j%3==0 and mint or c,A(0,k*.4*math.sin(a),0))
    curtain.Transparency=.72
    star(k*(58+j%3*13),y+9,d,.46+j%3*.22,j%2==0 and white or c)
   end
   for j=0,1 do
    local x=k*(42+((i+j)%3)*8)
    local d=base+25+j*88+k*21
    local y=-8+4*((j+i)%3)
    local s=1.08+.24*((i+j)%3)
    floe(x,y,d,s,c)
    if i==2 or i==5 and j==1 then
     dome(x,y,d,s,c)
    elseif i==4 then
     for n=1,24 do
      local a=n*pi/12
      neon(x+16*math.cos(a),y+18+16*math.sin(a),d,4.45,1.55,1.55,c,A(0,0,a+pi/2))
     end
     star(x,y+18,d,3.3,gold)
    else
     crystal(x,y,d,s,c)
    end
    orb(k*72,-33,d,95,34,72,white)
    orb(k*94,-31,d+27,62,47,63,white)
   end
  end
 end
 local finish=R.length*R.aurora.count
 dome(0,0,finish+37,1.45,gold)
 star(0,40,finish+37,4.5,gold)
 for j=1,24 do
  local a=j*pi/12
  local x,y=math.cos(a)*32,math.sin(a)*32
  neon(x,y+32,finish+47,8.6,1,2,j%2==0 and mint or gold,A(0,0,a+pi/2))
 end
end
