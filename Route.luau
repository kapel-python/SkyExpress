local R = {
 candy="Радужка", islandX=6000, swallow=4.65,
 spectrum={"FF548E","FF994D","FFDF57","59F6AA","38DEFF","867AFF","EC76FF"},
 origin=0, title="Небесный вокзал", start=-75, length=180, count=10, max=20, gravity=160, fragileBonus=1500,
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

-- Aurora shares the economy and stage length, but has its own record.
R.aurora={
 origin=1080,title="Аврора",level=16,count=5,items={},boosts={},
 names={"Аврора","Ледопад","Полюс","Кристаллы","Ореол","Обсерватория"},
 colors={"6EEBFF","FF9BCA","A0FFDC","DBABFF","FFDA72"},
 missions={"Разрывы до 15 м • прыгай с края","Пройди справа и жди спада ворот",
  "Бери высоту • держись линии искр","Прыгай в кольца с края платформы","Дождись спада и иди по искрам"},
 stages={
  {jump(36,12,-7,11),jump(72,13,-2,10),jump(108,14,3,10),jump(144,15)},
  {gate(24,11),jump(60,14,9,10),jump(96,15),hurdle(132,9.3,3.2)},
  {jump(36,14,-6,9,2),jump(72,14.5,-2,9,4),jump(108,15,2,9,2),jump(144,16)},
  {jump(36,15,6,9),jump(72,15.5,2,8),jump(108,16,-2,8),jump(144,16.5),rings=true},
  {hurdle(24,9.6,2.6),jump(60,15.5,-6,8,1),jump(96,16,-2,8,2),jump(132,17)},
 },
 reward=function(i) return 550+250*i end
}
function R.course(world) return world==2 and R.aurora or R end
function R.qualified(speed,jumpLevel) return math.min(speed,jumpLevel)>=R.aurora.level end

-- Look up a moving barrier by its original position. All cycle lengths
-- live in the route, so the place needs no custom attribute on every Part.
function R.liftPeriod(position)
 local course=if position.X>R.aurora.origin/2 then R.aurora else R
 local d=-position.Z
 local index=math.floor(d/R.length)
 for _,obstacle in ipairs(course.stages[index+1] or {}) do
  if obstacle.at==d-index*R.length then return obstacle.period end
 end
 return nil
end

-- One shuttle, two stops. Times are absolute so late joiners and both
-- platforms agree on the location even when a client skips frames.
R.dwell,R.travel=10,6
R.seats={0,-4,4,-8,8}
function R.shuttle(now)
 local leg=R.dwell+R.travel
 local from=math.floor(now/leg)%2+1
 local elapsed=now%leg
 local t=math.clamp((elapsed-R.dwell)/R.travel,0,1)
 local u=if t<.5 then 4*t^3 else 1-4*(1-t)^3
 local x=R.aurora.origin*(if from==1 then u else 1-u)
 return x,from,now-elapsed+R.dwell
end
function R.schedule(world,now)
 local _,from,departure=R.shuttle(now)
 local remaining=departure-now
 if from==world and remaining>0 then return true,remaining end
 return false,remaining+R.travel+(from==world and R.dwell+R.travel or 0)
end

-- The same deck boundaries drive the physical track and the trail of sparks.
-- The winged spark marks the overlap of the two decks.
local function deck(from,x,width,y)
 return {from=from,to=R.length,x=x,width=width,y=y}
end
for _,course in {R,R.aurora} do
 local lanes={}
 function course.boostX(j) return lanes[j] end
 for i,stage in course.stages do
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
   table.insert(points,{at=at,x=x,y=y+(course==R and 7.5 or 11),high=not obstacle.lane})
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
   table.insert(course.items,{d=base+t,x=x,y=y,value=(high and 9*i or i+2)*(course==R and 1 or 5),high=high})
   if j==1 or j==14 then
    -- Keep speed pads optional, outside the center of the normal run-up.
    table.insert(course.boosts,base+t)
    table.insert(lanes,if j==1 then (i%2==0 and 8 or -8) else 0)
   end
  end
 end
end
R.hats={[1]="Клубника",[3]="Ежевика",[5]="Радуга"}
return R
