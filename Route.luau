local R = {
 start=-75, length=180, count=10, max=20, gravity=160, fragileBonus=1500,
 names={"Депо","Мятный сад","Ветропарк","Персиковый мыс","Сиреневые сады","Полярная дуга",
  "Солнечная бухта","Грозовой фронт","Звёздный порт","Кольца рассвета","Маяк"},
 colors={"6CEDBA","4FE0FB","FF986F","C49AFF","65ADFF","FFCD50","99A6FF","EF97FF","FFAA82","FFDB58"},
 missions={"Прыгай у жёлтых меток","Ворота слева, затем справа","Меняй полосу на островках",
  "Поднимись по ступеням","Держись середины льдин","Справа рекорд, слева искры",
  "Прыгай, когда барьер внизу","Прыгай с крыши на крышу","Целься в центр колец","Барьер и пять разрывов"},
 items={}, boosts={}
}
function R.cost(n) return 20+15*n+10*n*n end
function R.speed(n) return 17+.75*n end
function R.jump(n) return 5.5+.225*n end
function R.reward(i) return 35*i+5*i*i end

-- All distances within the stage are measured from its entry checkpoint.
-- Each jump describes the opening and the deck on the far side of it.
local function jump(at,gap,x,width,y)
 return {at=at,gap=gap,x=x or 0,width=width or 32,y=y or 0}
end
local function hurdle(at,height,period) return {at=at,height=height,period=period} end
-- Tall cargo stacks close one side. The sign of lane selects the open side.
local function gate(at,lane) return {at=at,lane=lane} end
R.stages={
 {hurdle(72,2.1),jump(120,4)},
 {gate(36,-9),gate(72,9),jump(108,4.2),hurdle(144,2.6)},
 {jump(48,4.2,-7,17),jump(84,4.5,3,16),jump(120,4.8),hurdle(144,2.8)},
 {jump(36,4,0,20,1),jump(72,4.3,6,15,2),jump(108,4.5,0,12,3),jump(144,5.5)},
 {jump(36,4.6,9,10),jump(72,5,3,11),jump(96,5.2,-3,11),jump(132,5.4,-9,10),jump(156,5.4)},
 {jump(36,5,-9,11),jump(72,5,-3,11),jump(96,5.2,-8,11),jump(120,5,-2,11),jump(144,5.6),
  express={from=47,to=133,x=10,width=7,y=1.5}},
 {gate(24,11),hurdle(48,3.75,3.6),gate(72,-11),jump(96,5.4,-8,12),jump(120,5.5),gate(144,11)},
 {jump(36,5.1,-8,11,1.5),jump(60,5.2,-2,10,3),jump(84,5.8,4,11,1),
  jump(108,5,9,9,2.5),jump(132,5.6,4,10,1.5),jump(156,6)},
 {jump(36,5.6,7,10),jump(60,5.6,2,9),jump(96,5.8,-3,10),jump(120,6,-8,9),jump(144,6),rings=true},
 {hurdle(24,3.75,2.4),jump(48,5.6,-9,9),jump(72,5.5,-4,9,1.5),jump(96,5.8,1,9,1.5),
  jump(132,5.9,6,9),jump(156,6.4)}
}

-- The same deck boundaries drive the physical track and the trail of sparks.
-- Put a winged spark over the overlap so even the starting loadout can cross.
local function deck(from,x,width,y)
 return {from=from,to=R.length,x=x,width=width,y=y}
end
local lanes={}
function R.boostX(j) return lanes[j] end
for i,stage in R.stages do
 local base=(i-1)*R.length
 local floor=deck(0,0,32,0)
 stage.decks={floor}
 local points={{at=0,x=0}}
 for _,obstacle in ipairs(stage) do
  local x,y=obstacle.lane or floor.x,floor.y
  local at=obstacle.at
  if obstacle.gap then
   local left=math.max(floor.x-floor.width/2,obstacle.x-obstacle.width/2)
   local right=math.min(floor.x+floor.width/2,obstacle.x+obstacle.width/2)
   x=(left+right)/2
   floor.to=at-obstacle.gap/2
   floor=deck(at+obstacle.gap/2,obstacle.x,obstacle.width,obstacle.y)
   table.insert(stage.decks,floor)
  end
  table.insert(points,{at=at,x=x,y=y+7.5,high=not obstacle.lane})
 end
 table.insert(points,{at=R.length,x=0})
 local nextPoint,section=2,1
 for j=1,14 do
  local t=12*j
  while t>points[nextPoint].at do nextPoint+=1 end
  while t>stage.decks[section].to and section<#stage.decks do section+=1 end
  local a,b=points[nextPoint-1],points[nextPoint]
  local x=a.x+(b.x-a.x)*(t-a.at)/(b.at-a.at)
  local high=t==b.at and b.high or false
  local y=if high then b.y else stage.decks[section].y+2.5
  table.insert(R.items,{d=base+t,x=x,y=y,value=high and 9*i or i+2,high=high})
  if j==1 or j==14 then
   -- Keep speed pads optional, outside the center of the normal run-up.
   table.insert(R.boosts,base+t)
   table.insert(lanes,if j==1 then (i%2==0 and 8 or -8) else 0)
  end
 end
end
R.hats={[1]="Клубника",[3]="Ежевика",[5]="Радуга"}
return R
