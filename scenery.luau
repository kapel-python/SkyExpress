-- Decoration is generated in Studio coordinates relative to the deck.
-- The local d axis points towards the lighthouse, along world -Z.
return function(g,depot)
local R=g.R
local part,orb,pillar,disk,neon,wings,new,parent=g.part,g.orb,g.pillar,g.disk,g.neon,g.wings,g.new,g.parent
local finish=R.count*g.course.length
local function routeDepth(d) return d*g.course.length/180 end
local A,pi=g.A,math.pi
local sides={-1,1}
local ink,white,steel,mint,gold="1D295B","FFFEF8","4B59A3","3FFFD3","FFB32A"
local red,lemon,blue,teal,pink="FF5061","FFDE55","417DF8","04B7AC","FF82AD"
local palette={red,"FF9743",lemon,"4AE49F","51D5FF","A778FF"}
local motion=depot and (parent:FindFirstChild("Движение") or new("Folder",parent,"Движение"))
-- Keep each moving prop as a single model. The first primitive is its pivot.
local current
local function group(make)
 return function(...)
  local obj=make(...)
  if current then
   obj.Parent=current
   if not current.PrimaryPart then current.PrimaryPart=obj end
  end
  return obj
 end
end
part,orb,disk,neon=group(part),group(orb),group(disk),group(neon)
local function animate(name,draw,...)
 current=new("Model",motion,name)
 draw(...)
 current=nil
end
local function ball(x,y,d,b,c)
 return orb(x,y,d,b,b,b,c)
end
local function cloud(x,y,d,s)
 local c="FAFCFF"
 for j=-2,2 do
  local h=math.abs(j)
  local r=(19-h*3.1)*s
  orb(x+7.5*j*s,y+(4-h*2)*s,d-j*1.2*s,r,r,r,c).CastShadow=false
 end
 orb(x,y-s,d,40*s,8*s,17*s,"E4F0FF").CastShadow=false
end
local function rainbow(d,radius,y)
 local segments=18
 local step=pi/segments
 for row,c in palette do
  local r=radius-2.55*(row-1)
  for j=1,segments do
   local angle=(j-.5)*step-pi/2
   part("Радуга",-r*math.sin(angle),y+r*math.cos(angle),d,2*r*math.tan(step*.5)+.52,2.7,2.75,c,false,A(0,0,angle)).CastShadow=false
  end
 end
 for _,k in sides do cloud(k*(radius-6),y,d,1.43) end
end
-- Smiling postal mascots on airships, fruit and milled wooden parcels.
local function face(x,y,d,s)
 for _,k in sides do
  disk(x+k*1.86*s,y,d,.49*s,.52*s,ink)
  disk(x+(k*1.86-.12)*s,y+.16*s,d-.27*s,.14*s,.1*s,white)
  orb(x+k*2.35*s,y-.7*s,d+.16*s,.96*s,.5*s,.42*s,"FF7A95")
  part("Улыбка",x+k*.47*s,y-.71*s,d-.08*s,1.12*s,.29*s,.26*s,ink,false,A(0,0,k*.46))
 end
end
local function parcel(x,y,d,s,c,winged)
 local function box(n,h,depth,sx,sy,sz,col)
  return part(n,x,y+h*s,d+depth*s,sx*s,sy*s,sz*s,col)
 end
 box("Посылка",0,0,8,6,6,"FEA24D")
 box("Крышка",2.5,0,8.52,1.4,6.53,lemon)
 box("Лента",.12,0,1.4,6.32,6.6,c)
 box("Лента",.15,0,8.62,6.36,1.4,c)
 box("Марка",-.06,-3.39,6.62,3.8,.26,white)
 face(x,y+.12*s,d-3.55*s,s)
 for _,k in sides do
  local a=k*.45
  part("Бант",x+k*1.06*s,y+3.93*s,d,2.94*s,1.07*s,1.45*s,c,false,A(0,0,a))
  if winged then
   for j=0,2 do
    local len=5.1-1.28*j
    part("Крыло",x+k*(len*.5+3.77)*s,y+(2.18-1.52*j)*s,d,len*s,1.24*s,1.74*s,white,false,A(0,0,k*.39))
   end
  end
 end
end
local function blimp(x,y,d,s,c)
 -- Ringed envelope, side fins and a slung courier cabin.
 orb(x,y,d,24*s,24*s,42*s,white)
 orb(x,y,d+1.23*s,25*s,25*s,32*s,c)
 orb(x,y,d+3*s,25.5*s,25.5*s,17*s,lemon)
 for _,k in sides do
  part("Стабилизатор",x+k*11*s,y-1.3*s,d+13.3*s,11.3*s,1.6*s,7.8*s,c,false,A(0,k*.33,0))
  part("Киль",x,y+k*8*s,d+15*s,2.3*s,10*s,9*s,c,false,A(-k*.48,0,0))
 end
 disk(x,y,d-20.7*s,6.8*s,2*s,c)
 disk(x,y,d-21.6*s,5.9*s,1.4*s,white)
 face(x,y+.35*s,d-22.41*s,s*1.66)
 part("Гондола",x,y-12*s,d,10*s,5.5*s,16*s,ink)
 for j=-1,1 do
  part("Иллюминатор",x,y-12*s,d+j*4.9*s,10.26*s,2*s,3.6*s,mint)
 end
 part("Палуба",x,y-15*s,d,10*s,1*s,16*s,c)
end
local function balloon(x,y,d,s,c)
 for j=1,8 do
  local a=2*pi*j/8
  orb(x+math.cos(a)*5.45*s,y,d+math.sin(a)*5.45*s,9.3*s,19.5*s,9.3*s,if j%2==0 then c else white)
 end
 pillar(x,y-8.2*s,d,4.35*s,3.2*s,c)
 for _,k in sides do
  part("Трос",x+k*2.6*s,y-11*s,d,.46*s,7*s,.46*s,ink,false,A(0,0,-.18*k))
 end
 parcel(x,y-16*s,d,.76*s,c,false)
end
local function tree(x,y,d,s,c,top)
 pillar(x,y+3*s,d,.84*s,6*s,"965463")
 ball(x,y+6.6*s,d,7*s,c)
 ball(x+1.05*s,y+8.68*s,d+.43*s,5*s,top)
 ball(x-2.36*s,y+6*s,d-1.3*s,4.1*s,top)
end
local function flower(x,y,d,s,c)
 pillar(x,y+1.44*s,d,.15*s,2.98*s,"0A9D78")
 for j=1,5 do
  local a=j*2*pi/5
  ball(x+math.sin(a)*s,y+(3.27+math.cos(a))*s,d,1.61*s,c)
 end
 disk(x,y+3.27*s,d-.68*s,.83*s,.46*s,lemon)
end
local function island(x,y,d,s,meadow,trim)
 pillar(x,y-2.75*s,d,13.4*s,5.2*s,"7863BD")
 pillar(x,y-.88*s,d,14.4*s,1.75*s,meadow)
 pillar(x,y-2.45*s,d,13.91*s,1.35*s,trim)
 pillar(x,y-6.64*s,d,10.4*s,3.3*s,steel)
 pillar(x,y-9.16*s,d,6.85*s,2*s,ink)
 pillar(x,y-10.74*s,d,4.1*s,1.4*s,mint)
end
local function garden(x,y,d,s,style)
 local c=({"0ECC93","16BFC0","FF7B66","EF70C2","63A5F9","FA9F3F"})[style]
 local top=({"82E84B","7BF5BF","FFB879","FFABE9","F1F6FF","FFDF47"})[style]
 local grass=({"89E648","4DE88E","A6E454","AF82F5","E7FAFF","97DE3C"})[style]
 island(x,y,d,s,grass,c)
 tree(x-6*s,y,d+3*s,1.18*s,c,top)
 tree(x+6*s,y,d+5*s,.89*s,c,top)
 for _,k in sides do
  ball(x+k*7*s,y+.58*s,d-4.2*s,4.25*s,c)
  ball(x+k*9.42*s,y+.6*s,d-5*s,2.74*s,top)
 end
end
-- Only pivots animated by Flight, the counter and the solid piers are
-- serialized. The rest of the islands have no effect on a run.
if depot then
 if g.course==R then
  depot(part,orb,pillar,disk,neon,wings,new,parent,motion,parcel,tree)
  return
 end
 for _,d in {0,finish+16} do
  for _,k in sides do part("Причал",k*25,-2,d,18,4,65,white,true) end
 end
-- Wind farm. Each rotor pivots independently about the centre of its hub.
local rotors=new("Folder",parent,"Винты")
local function turbine(x,y,d,s,angle,c)
 island(x,y,d,s,"75F1A2",teal)
 pillar(x,y+12*s,d,1.56*s,24*s,white)
 pillar(x,y+3*s,d,2.22*s,6*s,c)
 pillar(x,y+7*s,d,1.66*s,1*s,ink)
 ball(x,y+24*s,d,6.24*s,ink)
 local yy,dd=y+24*s,d-3.5*s
 local model=new("Model",rotors,"Ветряк")
 local hub=ball(x,yy,dd,4.3*s,c)
 hub.Parent=model
 model.PrimaryPart=hub
 for j=1,3 do
  local a=2*j*pi/3+angle
  for _,blade in {{7.93,13.76,white},{15.72,2.05,c}} do
   local z=blade[1]*s
   local p=part("Лопасть",x-math.sin(a)*z,yy+math.cos(a)*z,dd,2.81*s,blade[2]*s,1.03*s,blade[3],false,A(0,0,a))
   p.Parent=model
  end
 end
 for _,k in sides do
  tree(x+k*7*s,y,d+3*s,.76*s,teal,"36D5AE")
 end
end
turbine(-49,-6,routeDepth(232),1.28,.6,blue)
turbine(46,-8.5,routeDepth(261),1.44,.14,red)
turbine(-66,-5,routeDepth(311),1.72,.88,gold)
turbine(36,-6,routeDepth(336),.96,-.41,blue)
-- Star port. The moons share the planet's pivot, outside its tilted ring.
local function planet(x,y,d,s,c,rim)
 ball(x,y,d,18*s,c)
 orb(x,y-1*s,d,18.3*s,7.2*s,18.3*s,rim)
 local tilt=.36
 for j=1,20 do
  local a=j*pi/10
  local u=14*s*math.cos(a)
  part("Кольцо планеты",x+u*math.cos(tilt),y+u*math.sin(tilt),d+14*s*math.sin(a),
   3.2*s,.64*s,4.87*s,j%5==1 and rim or white,false,A(0,0,tilt)*A(0,a,0))
 end
 ball(x+16*s,y+8*s,d+4*s,4.5*s,lemon)
 ball(x-11*s,y-9*s,d-5*s,2.7*s,white)
end

animate("Почта",blimp,-63,28,-9,1.12,blue)
animate("Почта",parcel,54,14,-24,1.55,red,true)
animate("Почта",parcel,-34,6.1,56,1.41,red,true)
animate("Почта",blimp,39,23,99,1.02,red)
animate("Почта",parcel,-30,7.5,routeDepth(279),1.24,teal,true)
animate("Почта",blimp,-84,33,routeDepth(507),1.17,teal)
animate("Почта",parcel,30,8,routeDepth(493),1.33,blue,true)
animate("Почта",parcel,-34,10,routeDepth(676),1.46,"A441E6",true)
animate("Почта",blimp,81,34,routeDepth(849),1.2,blue)
animate("Орбита",planet,57,14,routeDepth(1294),1.46,"B369ED","F8A9FF")
animate("Орбита",planet,-54,9,routeDepth(1342),1.56,blue,"3CF7FF")
animate("Орбита",planet,69,26,routeDepth(1410),2.1,red,"FFCD5F")
animate("Почта",blimp,-71,24,routeDepth(1423),1.15,"7339D8")
animate("Почта",blimp,-86,36,finish+48,1.36,"FF783F")
 return
end
math.randomseed(7367)
-- A quiet blue horizon behind a bank of distinct, fluffy silhouettes.
for i=-1,R.count do
 local d=(i+.5)*g.course.length
 orb(0,-62,d,520,35,g.course.length,"A4CAFC").CastShadow=false
 for _,k in sides do
  for j=1,3 do
   local dd=d+(j-2)*g.course.length/3
   cloud(k*math.random(139,192),math.random(-20,17),dd,math.random(21,34)*.1)
   cloud(k*math.random(48,76),math.random(-49,-39),dd+23,2.4)
  end
 end
end
cloud(0,-16,finish+145,5)
rainbow(142,54,-7)
rainbow(finish+115,106,-3)

cloud(0,-15,-187,3.8)
-- First view from the departure platform.
garden(-42,-3,58,1.39,1)
garden(40,-5.5,39,1.2,1)
garden(64,2,108,1.32,1)
garden(-66,1,145,1.05,1)
flower(36,-5.5,31,2.42,white)
flower(42,-5.5,31,1.51,pink)
flower(56,2,98,2.62,white)
flower(-60,1,138,1.97,lemon)
balloon(-57,29,116,1.02,blue)
balloon(94,36,174,1.23,pink)

balloon(89,38,routeDepth(302),1.22,gold)

-- Peach orchard.
local function peach(x,y,d,s)
 ball(x-2*s,y,d,12.2*s,"FF8868")
 ball(x+2*s,y,d,12.2*s,"FF996D")
 part("Черенок",x,y+6.74*s,d,1.1*s,4.44*s,1.1*s,"914F5C",false,A(0,0,.24))
 orb(x+2.68*s,y+7.77*s,d,7*s,3.31*s,3.81*s,"27BC72")
 face(x,y-.2*s,d-6.02*s,1.45*s)
end
garden(-49,-6,routeDepth(415),1.48,3)
garden(45,-2,routeDepth(454),1.28,3)
garden(-59,-6,routeDepth(501),1.18,3)
garden(60,4,routeDepth(522),1.21,3)
peach(-48,3.85,routeDepth(405),1.49)
peach(46,4,routeDepth(445),1)
peach(-54,2.55,routeDepth(494),1.24)
balloon(68,31,routeDepth(426),.94,red)

-- Giant blossoms and bowed flower stems in the lilac gardens.
for j=0,4 do
 local x,y,d,s=(j%2==0 and 1 or -1)*(j%3*12+37),-7+j%3*4,routeDepth(579+30*j),1.17+j%2*.29
 garden(x,y,d,s,4)
 flower(x-1*s,y,d-5*s,3.72*s,j%2==1 and "FAB1FF" or "FF66A5")
 flower(x+5*s,y,d-8*s,1.78*s,white)
end
balloon(-48,35,routeDepth(632),1.12,pink)
balloon(72,40,698,1.42,"855DFF")

-- Polar arc. Faceted ice spires, snowy firs and little penguins.
local function penguin(x,y,d,s)
 orb(x,y+3.9*s,d,6*s,7.84*s,5.9*s,ink)
 orb(x,y+3.25*s,d-1*s,5.1*s,6.43*s,4.67*s,white)
 for _,k in sides do
  disk(x+1.1*k*s,y+4.52*s,d-3.06*s,.37*s,.52*s,ink)
  orb(x+k*1.47*s,y+.29*s,d-1.4*s,2.5*s,1.3*s,3.84*s,gold)
  part("Ласт",x+k*3*s,y+3.9*s,d,1.03*s,3.74*s,1.7*s,ink,false,A(0,0,k*.59))
 end
 orb(x,y+3.65*s,d-3.45*s,1.65*s,.96*s,1.6*s,gold)
 pillar(x,y+6.7*s,d,2.83*s,1.26*s,red)
 orb(x,y+7.32*s,d,4.9*s,3.11*s,4.9*s,red)
 ball(x,y+8.88*s,d,1.76*s,white)
end
for j=0,3 do
 local x,y,d,s=(j%2==0 and -1 or 1)*(j%3*7+41),-5+j%3*3,routeDepth(757+37*j),1.16+j%2*.31
 island(x,y,d,s,white,"5CE6FF")
 for h=-1,1 do
  local a=-h*.31
  local height=(h==0 and 24 or 15)*s
  local cx,cy=x+7*h*s,y+height*.42
  local c=h==0 and "6BE8FF" or "6399FF"
  part("Кристалл",cx,cy,d+4*s,5*s,height,5*s,c,false,A(0,0,a)*A(0,.64,0))
  part("Лёд",cx-math.sin(a)*height*.5,cy+math.cos(a)*height*.5,d+4*s,5*s,5*s,5*s,"AFEFFF",false,A(0,0,a)*A(0,.64,0)*A(.79,0,0))
 end
 penguin(x-2*s,y,d-6*s,1.2*s)
 penguin(x+4*s,y,d-7*s,.65*s)
end
balloon(-61,29,routeDepth(899),1.13,teal)

-- Sunlit bay. Striped parasols on sandbanks beside the express line.
local function beach(x,y,d,s,color)
 island(x,y,d,s,"FFDB90","28D5D5")
 pillar(x,y+5*s,d,.29*s,10*s,ink)
 for j=1,10 do
  local a=j*pi/5
  orb(x+4*math.cos(a)*s,y+9.4*s,d+4*math.sin(a)*s,6.35*s,2.38*s,6.35*s,j%2==0 and color or white)
 end
 orb(x,y+10*s,d,7*s,3*s,7*s,color)
 ball(x,y+11.41*s,d,1.42*s,lemon)
 for _,k in sides do
  part("Шезлонг",x+k*4*s,y+.65*s,d-5*s,4*s,.83*s,7*s,white)
  part("Спинка",x+k*4*s,y+2.35*s,d-1.6*s,4*s,5*s,.83*s,color,false,A(-.48,0,0))
 end
 ball(x-7*s,y+2*s,d-7*s,4*s,red)
end
for j=0,3 do
 local k=j%2==0 and 1 or -1
 beach(k*(43+j),-5+j,routeDepth(932+37*j),1.17+.12*j,k==1 and red or teal)
end
balloon(62,33,routeDepth(1022),1.34,gold)

-- Storm front. Keep the flashes well off the course so they cannot
-- be mistaken for the lightning-shaped takeoff markers.
for j=0,4 do
 local k=j%2==0 and -1 or 1
 local x,y,d=k*(52+j*3),24+j%3*5,routeDepth(1104+j*31)
 for i=-2,2 do
  local b=24-5*math.abs(i)
  ball(x+i*9,y,d+i*2,b,i%2==0 and "595CB2" or "818AE1")
 end
 for i=-2,2 do
  if i~=0 then
   neon(x+i*8,y-14,d,.54,9,.54,"92CFFF",A(0,0,-.17))
  end
 end
 neon(x-1,y-11,d-11,4,13,3,lemon,A(0,0,-.52))
 neon(x,y-16,d-11,11,3.8,3,lemon)
 neon(x+1,y-21,d-11,4,13,3,lemon,A(0,0,-.52))
end

-- Dawn. Sunburst medallions echo the smaller jump rings.
for j=0,3 do
 local x,d,y=(j%2==0 and -1 or 1)*(48+j*4),routeDepth(1467+j*38),4+4*j
 disk(x,y,d,11,2,"FF8656")
 disk(x,y,d-1,9.3,.86,lemon)
 for i=1,12 do
  local a=i*pi/6
  neon(x-math.sin(a)*15,y+math.cos(a)*15,d,2,6,2,gold,A(0,0,a))
 end
 cloud(x,y-12,d-3,1.01)
end

-- Final approach to the post lighthouse.
for j=0,3 do
 local x,d,s=(j%2==0 and 1 or -1)*(j%3*9+41),finish-142+33*j,1.15+j%2*.17
 garden(x,-4,d,s,6)
 parcel(x,.2,d-7,1.32,j%2==0 and red or blue,false)
end
balloon(-45,29,finish-80,1.22,gold)
balloon(59,31,finish-37,1.08,red)
for _,d in {0,finish+16} do
 for _,k in sides do
  local x=k*25
  local c=if k==1 then red else blue
  part("Карниз",x,-2.61,d,18.3,1.85,65.6,c)
  part("Газон",k*29,.08,d,9,.16,64,"95E855")
  for _,j in sides do
   tree(k*31,.1,d+24*j,1.28,teal,"6DE25B")
   flower(k*25,.1,d+20*j,.87,pink)
  end
  parcel(k*28,2.77,d-7,.93,c,false)
  parcel(k*23,1.85,d-11,.61,gold,false)
 end
end
local beacon=finish+38
for j=0,6 do
 pillar(0,4+j*8,beacon,14-j,8,j%2==0 and white or red)
 if j%2==1 then
  disk(0,4+j*8,beacon-14+j,2.72,.88,ink)
  disk(0,4+j*8,beacon-.45-14+j,2.04,.62,mint)
 end
end
pillar(0,1,beacon,16,2,ink)
part("Дверь",0,5.6,beacon-14,8.5,11,1.24,ink)
disk(0,10.4,beacon-14,4.25,1.24,ink)
wings(0,11,beacon-15.6,.82)
pillar(0,55,beacon,11.34,3,ink)
pillar(0,57,beacon,10.6,1.25,gold)
for j=1,8 do
 local a=j*pi/4
 pillar(8*math.cos(a),63,beacon+8*math.sin(a),.77,12,ink)
end
neon(0,63,beacon,8,12,8,lemon,A(0,.74,0))
pillar(0,69,beacon,10.64,1.8,ink)
pillar(0,70.67,beacon,9.3,2,red)
orb(0,71,beacon,17,9.62,17,red)
ball(0,77,beacon,4.83,lemon)
neon(0,132,beacon,1.88,110,1.88,lemon)
end
