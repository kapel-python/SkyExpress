-- Only finish work lives here. Edges and speed pads remain visible even
-- during a slow join, before Landscape creates the local details.
return function(g,world)
local R,A=g.R,g.A
local course=R.course(world)
local part,neon,sign=g.part,g.neon,g.sign
local sides,pi={-1,1},math.pi
local ink,white,mint,gold="1D295B","FFFEF8","3FFFD3","FFB32A"
local red,lemon="FF5061","FFDE55"
local frame=({"77502F","37508C","075577","3D293D","41348D"})[world]
local rimColor=({"E5B14D","D0EDFF","52F9E2","FF8235","F38FFF"})[world]
local function takeoff(deck,d)
 local y=deck.y
 local n=math.floor(deck.width/4)
 for j=-n+1,n-1 do
  part("Опасность",deck.x+2*j,y+.052,d-R.dangerWidth/2,.94,.14,1.15,lemon,false,A(0,-.4,0))
 end
end
local function landing(deck,d)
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
  h=R.gateHeight
 end
 local y=deck.y
 if b.period then
  for _,k in sides do
   part("Привод",k*16.5,y+2,d,1,6,2.4,ink)
   for i=1,4 do neon(k*16.5,y+i,d-1.22,.64,.48,.12,if i==4 then red else lemon) end
  end
  takeoff(deck,d-1)
  return
 end
 part("Бампер",x,y+h*.5,d-1.04,w-.4,h*.82,.2,red)
 part("Крышка",x,y+h-.05,d,w+.18,.27,2.3,"FF8868")
 if tall then
  -- Point to the open side from a distance, even when the floor is hidden.
  part("Панель",x,y+7,d-1.22,w-3,8.5,.4,frame)
  for _,side in sides do
   neon(x,y+7+4.4*side,d-1.43,w-3,.32,.16,rimColor)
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
  part("Уголок",rim,y+h/2,d,.52,h,2.45,frame)
  neon(rim,y+h+.03,d,.62,.34,2.52,lemon)
  if tall then
   local side=math.sign(b.lane)
   for j=-1,1 do
    part("Стрелка",b.lane-.5*side,y+.06,d+j*2-4+k*.68,2,.12,.66,mint,false,A(0,k*side*.8,0))
   end
  end
 end
 if not tall then takeoff(deck,d-1) end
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
for i,stage in course.stages do
 local base=(i-1)*course.length
 local section=1
 for _,b in ipairs(stage) do
  local deck=stage.decks[section]
  if b.gap then
   takeoff(deck,base+deck.to)
   section+=1
   landing(stage.decks[section],base+stage.decks[section].from)
   if stage.rings then
    local spark=course.items[(i-1)*14+b.at/course.spacing]
    halo(spark.x,spark.y,base+b.at)
   end
  else
   cargo(deck,base+b.at,b)
  end
 end
 local express=stage.express
 if express then
  landing(express,base+express.from)
  takeoff(express,base+express.to)
  for _,at in {express.from+6,express.to-6} do
   for _,k in sides do
    neon(express.x+.9*k,express.y+.07,base+at,2.6,.14,.8,lemon,A(0,-k*.55,0))
   end
  end
  local distance=math.max(express.from-stage.decks[1].to,stage.decks[#stage.decks].from-express.to)+R.dangerWidth
  sign(10,14,base+3*course.spacing,12,2.35,"ЭКСПРЕСС   •   "..math.ceil(distance).." м",lemon)
 end
end
for j,d in course.boosts do
 local x=course.boostX(j)
 part("Турбина",x,.09,d,7.4,.08,9.4,"058BA8")
 for _,k in sides do
  neon(x+k*3.86,.13,d,.28,.1,9.8,mint)
  for h=-1,1 do neon(x+k*1.35,.17,d+h*2.74,3.68,.1,1.08,mint,A(0,-k*.53,0)) end
 end
end
end

