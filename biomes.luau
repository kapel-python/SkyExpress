-- The builder passes depot only when creating shared geometry. Distant
-- silhouettes, foliage, surf and lava all belong to the local renderer.
return function(g,world,depot,sky,aurora)
 local R,course,A=g.R,g.course,g.A
 local part,orb,pillar,disk,neon=g.part,g.orb,g.pillar,g.disk,g.neon
 local sides,pi={-1,1},math.pi
 local white,gold,ink="FFF9DF","FFCA4C","1B254D"
 local finish=course.count*course.length
 if depot then
  if world<=2 then sky(g,depot) end
  if world==1 then return end
  -- Soft cloud tunnels mark the midpoint of each train ride.
  local span=course.origin-R.courses[world-1].origin
  for j=3,7 do
   for k=-1,1 do
    local x=-span*j/10+17*math.sin(k*2+j)
    local size=56+7*math.cos(j+k)
    orb(x,5+7*math.sin(j),-132+k*37,size,size,size,k==0 and white or "DFF4FF").Name="Облачный вал"
   end
  end
  if world==5 then return aurora(g,true) end
  local tint=course.colors[1]
  local base=({"","5C87DB","168591","6F3750"})[world]
  part("Вокзал "..world,0,-1,-81,60,2,78,base,true)
  part("Киль",0,-4,-81,56,4,74,ink)
  part("Ковёр",0,0,-81,16,.06,78,ink)
  for _,k in sides do
   part("Борт",k*29.5,1,-81,1,2,78,ink,true)
   neon(k*29.5,2,-81,1,.22,78,tint)
   neon(k*7.85,.04,-81,.28,.09,78,gold)
   part("Пилон",k*14,7,-43,2,14,2,ink,true)
   neon(k*14,7,-44.1,.38,12,.28,tint)
   for j=1,3 do
    local d=-48-j*19
    pillar(k*22,.6,d,4,1.2,ink)
    pillar(k*22,1.2,d,4.2,.35,tint)
    if world==2 then
     for n=-1,1 do
      part("Перо",k*(22+n*1.35),5+n,d,1.2,6+n*2,1.2,white,false,A(0,0,-k*.24))
     end
    elseif world==3 then
     -- Striped navigation lights.
     for n=1,4 do pillar(k*22,.45+n*1.8,d,1.9-n*.14,1.8,n%2==0 and white or "FF635E") end
     neon(k*22,8.7,d,2,2,2,gold,A(0,pi/4,0))
     pillar(k*22,10,d,1.8,.7,ink)
    else
     for n=-1,1 do
      local h=n==0 and 8 or 4
      part("Обсидиан",k*22+n*1.9,1.4+h/2,d,1.8,h,1.8,ink,false,A(0,.52,0))
      neon(k*22+n*1.9,1.4+h,d,1.82,.5,1.82,"FF7E37",A(0,.52,0))
     end
    end
   end
  end
  part("Шлагбаум",0,1.6,-41,32,3.2,1,ink,true)
  g.sign(0,1.8,-42,24,2.7,"СТАРТ  •  ИДИ ПО СТРЕЛКАМ",gold)
  g.sign(0,13,-43,27,4,course.title.."   •   "..finish.." м",white)
  g.wings(0,17,-43,1)
  pillar(0,.08,-75,6,.1,tint)
  pillar(0,.15,-75,5.6,.1,base)
  for _,k in sides do neon(k*1.6,.25,-75,4,.12,1,white,A(0,-k*.56,0)) end
  return
 end
 if world==2 then return sky(g) end
 if world==5 then return aurora(g) end

 -- Different silhouettes on each side, aligned to the same station grid.
 local function tree(x,y,d,s,c)
  pillar(x,y+6*s,d,1.65*s,13*s,"885241")
  for _,k in sides do
   part("Ветка",x+k*2.7*s,y+9*s,d,1.85*s,8*s,2*s,"885241",false,A(0,0,-k*.76))
   orb(x+k*5*s,y+(13+k)*s,d,11*s,10*s,11*s,c)
  end
  orb(x,y+18*s,d,14*s,13*s,14*s,c)
  orb(x-1*s,y+21*s,d-2*s,11*s,8*s,10*s,"B9E958")
 end
 local function sunflower(x,y,d,s)
  pillar(x,y+4*s,d,.29*s,8*s,"2A9566")
  for _,k in sides do orb(x+k*1.3*s,y+(4+k)*s,d,3.8*s,1.2*s,2*s,"7BD634") end
  for j=1,9 do
   local a=2*pi*j/9
   part("Лепесток",x-2.5*s*math.sin(a),y+(8+2.5*math.cos(a))*s,d,1.65*s,3.4*s,1*s,gold,false,A(0,0,a))
  end
  disk(x,y+8*s,d-.4*s,2*s,1.5*s,"86412C")
 end
 local function mushroom(x,y,d,s)
  pillar(x,y+3*s,d,1.4*s,6*s,white)
  orb(x,y+6*s,d,11*s,6*s,11*s,"FF6052")
  for j=-1,1 do orb(x+3*s*j,y+(7.4-j*j)*s,d-(4.5-j*j)*s,1.9*s,1.9*s,1.9*s,white) end
 end
 local function forest(x,d,i,j)
  local s=.96+.2*((i+j)%3)
  local c=({"16955E","70C442","F9A246","41BC76","FF868D"})[i%5+1]
  orb(x,-25,d,52,48,76,"449E59")
  orb(x,-17,d,48,36,64,"92CC49")
  if i==7 then
   pillar(x,6,d,2,12,"885241")
   for n=1,4 do
    part("Хвоя",x,4+n*6,d,27-5*n,9,27-5*n,n%2==0 and "228663" or "1B6946",false,A(0,n*.5,0))
   end
  else
   tree(x,0,d+5,s,c)
  end
  if i==3 then
   for n=-1,1 do
    orb(x+n*6,14*s+n*2,d-1,4,4,4,"FB4A36")
    part("Черенок",x+n*6,14*s+n*2+2,d-1,.6,1.8,.6,"78422B",false,A(0,0,.4))
   end
  elseif i==5 then
   for n=-3,3 do
    local h=5+math.cos(n)*2
    pillar(x+n*2,h/2-3,d-14,.32,h,"397A2B")
    pillar(x+n*2,h-2,d-14,.68,3,"874E35")
   end
  elseif i%2==0 then
   mushroom(x-8,-2,d-11,s)
   mushroom(x+4,-2,d-12,s*.63)
  else
   sunflower(x+5,-1,d-8,1.2*s)
  end
 end

 local function boat(x,d,s,c)
  orb(x,-8,d,26*s,9*s,11*s,"9F423A")
  part("Палуба",x,-8+3*s,d,22*s,2*s,9*s,white)
  pillar(x,-8+15*s,d,.44*s,26*s,ink)
  for j=0,5 do
   local w=14-j*2
   part("Парус",x+(w/2+.5)*s,-8+(7.5+j*3)*s,d,w*s,3.04*s,.8*s,j%2==0 and white or c)
  end
  part("Вымпел",x-3*s,-8+27*s,d,6*s,3*s,.8*s,gold)
  for j=-2,2 do disk(x+4*j*s,-8,d-5*s,1*s,1.4*s,gold) end
 end
 local function reef(x,d,i,j)
  local tint=({"FF867B","FFCB56","BB89FF","F87DB8"})[i%4+1]
  if i==6 or i==9 and j~=1 then
   local h=i==6 and 42 or 25
   part("Утёс",x,-10+h/2,d,33,h,51,"256193")
   local px=x-math.sign(x)*17
   for n=-2,2 do
    part("Каскад",px,-10+h/2,d+n*7,3,h+1,7,n%2==0 and "5BDFF2" or "2EB7F4")
    orb(px,-9,d+n*7,12,6+n%3,11,white)
   end
   return
  end
  if j==1 then boat(x,d,1+.18*(i%3),tint) return end
  orb(x,-13,d,42,16,45,"77F9D7")
  orb(x,-10,d,37,15,37,"FFDA88")
  for n=-1,1 do
   local h=12+5*math.cos(i+n)
   local px=x+n*8
   pillar(px,h/2-3,d,1.65,h,tint)
   for _,k in sides do
    part("Коралл",px+2.4*k,h*.53-3,d,2,7,2,tint,false,A(0,0,-k*.86))
    orb(px+4.9*k,h*.53-.6,d,3,3,3,"FFF7A2")
   end
   orb(px,h-3,d,4,4,4,white)
  end
 end
 local function volcano(x,d,s)
  for n=1,6 do
   local radius=(32-3*n)*s
   pillar(x,-20+(n-.5)*8*s,d,radius,8*s,n%2==0 and "4B2948" or "612C45")
   if n>2 then pillar(x,-20+(n*8-.4)*s,d,radius+.2,1*s,"EB5039") end
   if n<6 then neon(x,-20+(n-.5)*8*s,d-radius,4*s,9*s,2*s,"FF982D") end
  end
  neon(x,-20+48*s,d,19*s,2*s,19*s,"FFBC35",A(0,.785,0)).Name="Жерло"
  for j=1,4 do
   local b=(8+j*4)*s
   orb(x+j*2*s,-20+(51+j*7)*s,d,b,b,b,j==1 and "FF6838" or "694060").Transparency=.14*j
  end
 end
 local function basalt(x,d,i,j)
  if i==7 or i==9 and j~=1 then
   pillar(x,-17,d,12,5,"402641")
   for n=-2,2 do
    local h=42-8*math.abs(n)
    neon(x+n*3,-15+h/2,d,2,h,2,n%2==0 and "FF852A" or gold,A(0,0,-n*.12))
    orb(x+n*5,h-10,d,3,3,3,"FF812B")
   end
   return
  end
  if j==1 then volcano(x*1.52,d,1+.2*(i%3)) return end
  for n=-2,2 do
   local h=25+12*math.sin(i*3+n*5)
   local px=x+6*n
   part("Базальт",px,-18+h/2,d,7,h,7,"402641",false,A(0,.6,0))
   neon(px,-18+h,d,7,.6,7,"FF6A29",A(0,.6,0))
   neon(px,-11+h+4*n%3,d,1,1,1,gold,A(0,.6,.7))
  end
 end
 local draw=({[1]=forest,[3]=reef,[4]=basalt})[world]
 local floor=({[1]="38845B",[3]="119FCB",[4]="FB5433"})[world]
 for i=0,course.count do
  local base=(i-1)*course.length
  part("Горизонт",0,world==3 and -11 or -20,base+course.length/2,640,2,course.length,floor).CastShadow=false
  if i==course.count then
   part("Горизонт",0,world==3 and -11 or -20,finish+120,640,2,240,floor).CastShadow=false
  end
  for _,k in sides do
   for j=0,2 do
    local d=base+course.length*(j+.5)/3+k*11
    if d< -103 then continue end
    local x=k*((i==0 and 76 or 54)+7*((i+j+k)%3))
    draw(x,d,i,j)
    if world==3 then
     for n=1,4 do
      part("Пена",k*(21+n*19),-9.86,d+n*9,8+n*2,.24,1.5,n%2==0 and "56E8ED" or white,false,A(0,.13*k,0))
     end
    end
    local h=35+20*math.sin(i+j+k)
    orb(x*2.8,h-48,d,110,96,118,world==1 and "409055" or world==3 and "358CA8" or "66304A")
   end
  end
 end
 if world==1 then
  local d=finish+85
  orb(0,-21,d,185,43,122,"63B438")
  pillar(0,22,d,16,44,white).Name="Мельница"
  for j=0,5 do pillar(0,45+j*3,d,19-3*j,3,"C85138") end
  for j=0,3 do
   local a=pi*j/2+.42
   part("Крыло мельницы",-20*math.sin(a),34+20*math.cos(a),d-19,2,40,2,"8A4532",false,A(0,0,a))
   part("Парусина",-25*math.sin(a),34+25*math.cos(a),d-20,7,24,1,gold,false,A(0,0,a))
  end
  disk(0,34,d-21,4,3,"A84428")
  g.wings(0,12,d-16,1.4)
  for _,k in sides do
   tree(k*41,0,d,2.1,"31AC61")
   sunflower(k*22,-4,d-20,3)
  end
 elseif world==3 then
  local d=finish+82
  orb(0,-12,d,117,18,98,"FFDA88")
  for j=0,6 do pillar(0,j*9,d,17-j,9,j%2==0 and white or "0C8EC4").Name="Маяк глубин" end
  pillar(0,60,d,15,3,ink)
  neon(0,67,d,14,12,14,gold,A(0,.785,0))
  pillar(0,74,d,15,2,ink)
  orb(0,75,d,25,12,25,"FF6558")
  boat(-50,finish+42,2.2,"FF685D")
  g.wings(0,18,d-16,2)
 else
  volcano(0,finish+109,2.67)
  g.wings(0,31,finish+54,2.5)
 end
end
