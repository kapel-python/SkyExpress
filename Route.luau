local R = {
 dangerWidth=1.5,
 candy="Радужка", islandX=6000, swallow=4.65,
 spectrum={"FF548E","FF994D","FFDF57","59F6AA","38DEFF","867AFF","EC76FF"},
 title="Земля", start=-75, count=10, max=20, gravity=160, fragileBonus=400, resultsTime=4, padZ=51, padWidth=20,
 names={"Депо","Клевер","Ручей","Яблоневый сад","Холмы","Тростник","Лесная почта","Сосны","Дубрава","Солнечная поляна","Старая мельница"},
 colors={"79E584","71E0BA","FF9B76","CAE681","61C5AB","FFCD50","88D793","F6A569","FFDF91","FFDB58"},
 missions={"Прыгай до полос — они смертельны","Ворота слева, затем справа","Меняй полосу на островках",
  "Поднимись по ступеням","Держись середины кочек","Справа рекорд, слева искры",
  "Прыгай, когда барьер внизу","Прыгай с пня на пень","Целься в центр колец","Барьер и пять разрывов"}
}
function R.cost(n) return 20+15*n+10*n*n end
-- Keep each purchase equally valuable, including on the final route.
function R.speed(n,world) return 32+8*((world or 1)-1)+4*n end
function R.jump(n,world) return 8+((world or 1)-1)+.6*n end
R.pickupCeiling=36
R.gateHeight=28
local milestones={[5]=5,[25]=20,[50]=45}
function R.milestone(n) return milestones[n] or 0 end
function R.combo(streak) return math.min(streak/2,15) end
function R.clean(i,world) return 4*i*world end
function R.finishBonus(world,falls) return falls==0 and 60*world or 0 end

-- Recommended levels, not access checks. Use the actual speed and jump
-- formulas to size each gap, including the change in floor elevation.
local training={
 {0,1,1,2,2,3,3,4,4,5},
 {5,5,6,6,7,7,7,8,8,9},
 {9,9,10,10,10,11,11,11,12,12},
 {12,12,13,13,13,14,14,14,15,15},
 {15,15,16,16,16,16,17,17,17,18}
}
local function gapSize(world,stage,rise,weight)
 local v=R.speed(stage.level,world)
 local height=R.jump(stage.level,world)
 local flight=math.sqrt(2*height/R.gravity)+math.sqrt(2*(height-rise)/R.gravity)
 -- Reserve one stud on either side plus a diminishing takeoff window.
 local window=.105-.012*(world-1)+.012*(stage.peak-weight)
 return math.floor((v*(flight-window)-2)*10)/10
end
-- All distances within the stage are measured from its entry checkpoint.
-- Each jump describes the opening and the deck on the far side of it.
local function jump(at,gap,x,width,y)
 return {at=at,gap=gap,x=x or 0,width=width or 32,y=y or 0}
end
local function hurdle(at,height,period) return {at=at,height=height,period=period} end
-- Tall cargo stacks close one side. The sign of lane selects the open side.
local function gate(at,lane) return {at=at,lane=lane} end
R.stages={
 {jump(36,4,-7,12,1),jump(60,4.4,0,12,2),hurdle(96,2.1),
  jump(120,4.6,7,11,1),jump(144,5)},
 {gate(24,-9),gate(48,9),jump(84,4.2,7,12,2),jump(108,4.7),hurdle(144,2.6)},
 {jump(48,4.2,-7,17),jump(84,4.5,3,16),jump(120,4.8),hurdle(144,2.8)},
 {jump(36,4,0,20,1),jump(72,4.3,6,15,2),jump(108,4.5,0,12,3),jump(144,5.5)},
 {jump(36,4.6,9,10),jump(72,5,3,11),jump(96,5.2,-3,11),jump(132,5.4,-9,10),jump(156,5.4)},
 {jump(36,5,-9,11),jump(72,5,-3,11),jump(96,5.2,-8,11),jump(120,5,-2,11),jump(144,5.6),
  express={from=198,to=702+R.dangerWidth,x=10,width=7,y=1.5}},
 {gate(24,11),hurdle(48,3.75,3.6),gate(72,-11),jump(96,5.4,-8,12),jump(120,5.5),gate(144,11)},
 {jump(36,5.1,-8,11,1.5),jump(60,5.2,-2,10,3),jump(84,5.8,4,11,1),
  jump(108,5,9,9,2.5),jump(132,5.6,4,10,1.5),jump(156,6)},
 {jump(36,5.6,7,10),jump(60,5.6,2,9),jump(96,5.8,-3,10),jump(120,6,-8,9),jump(144,6),rings=true},
 {hurdle(24,3.75,2.4),jump(48,5.6,-9,9),jump(72,5.5,-4,9,1.5),jump(96,5.8,1,9,1.5),
  jump(132,5.9,6,9),jump(156,6.4)}
}

-- Each region has its own running line. Distances, launch heights and
-- barrier periods use the recommended training for each stage.
R.sky={
 title="Небеса",
 names={"Небесный вокзал","Мятный сад","Ветропарк","Персиковый мыс","Сиреневые сады","Полярная дуга",
  "Солнечная бухта","Грозовой фронт","Звёздный порт","Кольца рассвета","Маяк"},
 colors={"6CEDBA","4FE0FB","FF986F","C49AFF","65ADFF","FFCD50","99A6FF","EF97FF","FFAA82","FFDB58"},
 missions={"Прыгай перед полосами","Слева мимо груза, затем вправо","Поймай спад барьера","Заберись на верхнее облако",
  "Сменяй полосу между прыжками","Пройди под кольцами","Жди спада у обоих барьеров","Вверх по крышам",
  "Держись центра колец","Обойди груз и прыгай до полос"},
 stages={
  {jump(36,7,-7,14),jump(72,7.5,0,13),jump(108,8,7,12),jump(144,8.5)},
  {gate(24,-10),gate(48,10),jump(84,8,8,11),jump(120,8,-1,15),jump(144,8.5)},
  {hurdle(36,6.1,3.8),jump(72,8,-6,11),jump(108,8.3,1,12),jump(144,8.7)},
  {jump(36,7.5,7,12,2),jump(72,8,1,10,4),jump(108,8.5,-5,10,2),jump(144,9)},
  {jump(36,8.4,-9,10),jump(60,8.5,-4,10),jump(84,8.6,2,10),jump(120,8.7,8,10),jump(144,8.8)},
  {gate(24,11),jump(60,8.5,9,10),jump(84,8.7,4,10),jump(108,8.8,9,9),jump(144,9),rings=true},
  {hurdle(24,6.4,3.1),jump(60,8.8,-7,9),jump(96,9),gate(120,11),hurdle(144,6.5,3.6)},
  {jump(36,8,8,9,2),jump(60,8.2,3,9,4),jump(96,8.7,-2,9,2),jump(120,8.3,-7,9,3),jump(144,9)},
  {jump(36,8.9,-8,9),jump(60,8.9,-3,9),jump(84,8.9,2,9),jump(108,9,7,9),jump(144,9.1),rings=true},
  {gate(24,11),hurdle(48,6.8,2.9),gate(72,-11),jump(96,9,-9,9),jump(120,9,-4,9),jump(144,9)}
 }
}
R.tide={
 title="Прилив",
 names={"Гавань","Прибой","Кораллы","Лагуна","Отлив","Риф","Водопад","Буруны","Воронка","Цунами","Маяк глубин"},
 colors={"5EEAD4","FF917F","52CFFF","A1EEDD","F6BE78","49B9FF","A3F4FF","CDA6FF","67F1E1","FFDC75"},
 missions={"Оттолкнись перед полосами","Огибай рифы справа и слева","Перепрыгни волну на спаде",
  "Между гребнями держись колец","Обойди груз с двух сторон","Две высокие ступени","Разные волны, разный ритм",
  "Смещайся влево после колец","Жди отлива у каждой волны","Удержись на гребне до маяка"},
 stages={
  {jump(36,9.5,-8,10,1),jump(72,9.8,-3,10),jump(108,10,3,10,1),jump(144,10.5)},
  {gate(24,11),jump(60,10.4,9,9),jump(96,10.6,4,9),jump(132,10.8),gate(156,-11)},
  {hurdle(24,7.5,3.5),jump(60,10,6,9,2),jump(96,10.6,1,9,4),jump(132,11),gate(156,10)},
  {jump(36,10.8,8,9,2),jump(72,10.9,3,9,0),jump(108,10.5,-2,9,2),jump(144,11),rings=true},
  {gate(24,-11),gate(48,11),jump(84,11,8,9),jump(120,11.3),hurdle(144,7.7,3.2)},
  {jump(36,10,-8,9,3),jump(72,10.1,-3,9,6),jump(108,11.3,2,9,3),jump(144,11.5)},
  {hurdle(24,7.8,3),hurdle(48,7.6,2.6),jump(72,11,8,9),jump(108,11.3,3,9),jump(144,11.5)},
  {jump(36,11.5,7,8),jump(72,11.5,3,8),jump(108,11.6,-1,8),jump(144,11.6),rings=true},
  {gate(24,-12),hurdle(48,8,2.9),jump(84,11.6,-9,8),jump(120,11.6),hurdle(144,7.9,2.5)},
  {hurdle(24,8,2.7),jump(48,11,-7,8,1),jump(84,11.2,-3,8,2),jump(120,11.8),rings=true}
 }
}
R.volcano={
 title="Вулкан",
 names={"Кузница","Искры","Пепел","Разлом","Базальт","Жерло","Магма","Гейзер","Кальдера","Извержение","Огненный пик"},
 colors={"FFCF59","FF9E87","F57863","FFA95C","FFCB80","FF736C","FFD789","E39EFF","FF9376","FFDE57"},
 missions={"Ускоряйся только по желанию","Жди спада у дальнего барьера","Прыгай на узкие уступы",
  "Сначала справа, потом слева","Спуск в жерло и подъём","Два выброса подряд","Прыгай между гейзерами",
  "Обойди груз у выхода","Не наступай на полосы","Дождись затишья перед вершиной"},
 stages={
  {jump(36,12,8,9),jump(72,12.5,3,9,2),jump(108,13,-2,9,2),jump(144,13.3)},
  {gate(24,-11),jump(60,12,-9,8,2),jump(96,13),hurdle(132,8.5,3.1)},
  {jump(36,13,-8,8,2),jump(72,13.2,-4,8,4),jump(108,13.5,0,8,2),jump(144,13.8),rings=true},
  {gate(24,12),gate(48,-12),jump(84,13.7,-10,8),jump(120,13.8),hurdle(144,8.6,2.7)},
  {jump(36,13.4,9,8,2),jump(72,13.9,5,8,0),jump(108,13.3,1,8,2),jump(144,13.4)},
  {hurdle(24,8.8,2.8),hurdle(48,8.9,3.4),jump(84,14,-9,8),jump(120,14.2),gate(144,12)},
  {hurdle(24,8.9,2.6),jump(60,13.5,9,7,1),jump(96,14.2),hurdle(132,9,3)},
  {jump(36,13.6,-9,7,1),jump(72,14,-6,7,1),jump(108,14.2),gate(132,12),gate(156,-12)},
  {jump(36,14.2,7,7),jump(72,14.2,4,7),jump(108,14.3,1,7),jump(144,14.4),rings=true},
  {hurdle(24,9,2.8),jump(48,13.4,-7,7,2),jump(84,13.5,-4,7,4),jump(120,14.5),hurdle(144,9.1,2.5)}
 }
}
R.aurora={
 title="Аврора",
 names={"Аврора","Ледопад","Полюс","Кристаллы","Ореол","Сияние","Комета","Затмение","Зенит","Сверхновая","Обсерватория"},
 colors={"6EEBFF","FF9BCA","A0FFDC","DBABFF","FFDA72","98DFFF","F599F1","99FFF0","D4B5FF","FFDA72"},
 missions={"Разрывы до 16 м • прыгай до полос","Пройди справа и жди спада ворот",
  "Бери высоту • держись линии искр","Прыгай в кольца до полос","Дождись спада и иди по искрам",
  "Обойди груз и прыгни на хвост кометы","Три барьера с разным ритмом","Две ступени до зенита",
  "Прыгай перед полосами","Последний барьер • дождись минимума"},
 stages={
  {jump(36,14.5,-7,8),jump(72,15,-3,8),jump(108,15.5,1,8),jump(144,16)},
  {gate(24,11),jump(60,15,9,7),jump(96,15.5),hurdle(132,9.5,3.2)},
  {jump(36,15,-6,7,2),jump(72,15.5,-3,7,4),jump(108,16,0,7,2),jump(144,16.5)},
  {jump(36,16,6,7),jump(72,16.3,3,7),jump(108,16.5,0,7),jump(144,16.8),rings=true},
  {hurdle(24,9.6,2.6),jump(60,16,-6,6.5,1),jump(96,16.5,-3.5,6.5,2),jump(132,17)},
  {gate(24,-12),gate(48,12),jump(84,16.8,10,6.5),jump(120,17),hurdle(144,9.8,2.5)},
  {hurdle(24,9.8,3.1),hurdle(48,9.9,2.5),jump(84,17,-8,6),jump(120,17.1),hurdle(144,10,2.9)},
  {jump(36,15.5,8,6,3),jump(72,15.7,6,6,6),jump(108,17.1,4,6,3),jump(144,17.2),rings=true},
  {gate(24,-12),jump(60,17.1,-10,5.5),jump(96,17.3,-8.5,5.5),jump(132,17.4),gate(156,12)},
  {hurdle(24,10.1,2.5),jump(48,16.3,7,5.5,2),jump(84,16.9,5.5,5.5,3),jump(120,17.5),hurdle(144,10.2,2.4),rings=true}
 }
}
R.courses={R,R.sky,R.tide,R.volcano,R.aurora}
for world,course in R.courses do
 course.origin=(world-1)*1080
 course.count=R.count
 -- Obstacles are authored on a 15-slot grid. Scale spacing separately
 -- from jump distances so a boosted courier can land between jumps.
 course.spacing=60+10*(world-1)
 course.length=15*course.spacing
 for i,stage in course.stages do
  stage.level=training[world][i]
  stage.peak=0
  for _,b in ipairs(stage) do stage.peak=math.max(stage.peak,b.gap or 0) end
  local y=0
  for _,b in ipairs(stage) do
   b.at=b.at/12*course.spacing
   if b.gap then
    b.gap=gapSize(world,stage,b.y-y,b.gap)
    y=b.y
   elseif b.height then
    -- Moving loads clear the recommended jump near the bottom of the cycle.
    b.height=R.jump(stage.level,world)+(b.period and .8 or -1.4)
   end
  end
 end
 course.items,course.boosts={},{}
 -- Scale station pay with the cost of the next pair of upgrades.
 local scale=({1,3,6,12,15})[world]
 course.reward=function(i) return (12+10*i)*scale end
end
function R.course(world) return R.courses[world] end
function R.unlocked(cleared)
 return math.min(cleared+1,#R.courses)
end

-- Look up a moving barrier by its original position. All cycle lengths
-- live in the route, so the place needs no custom attribute on every Part.
function R.liftPeriod(position)
 local course=R.course(1+math.round(position.X/1080))
 if not course then return nil end
 local d=-position.Z
 local index=math.floor(d/course.length)
 for _,obstacle in ipairs(course.stages[index+1] or {}) do
  if obstacle.at==d-index*course.length then return obstacle.period end
 end
 return nil
end

-- A short pause lets the passenger camera settle before departure.
R.approach,R.boarding,R.travel=1.15,.75,4
R.seats={0,-4,4,-8,8}
function R.shuttle(world,now,departure,target)
 local t=math.clamp((now-departure)/R.travel,0,1)
 local u=if t<.5 then 4*t^3 else 1-4*(1-t)^3
 local start=R.course(world).origin
 return start+(R.course(target or world).origin-start)*u
end
function R.platformStatus(now,arrival)
 if arrival==0 then return false,"Подойди к перрону" end
 if now<arrival then return false,"Поезд прибывает" end
 return true,"Поезд ждёт • посадка"
end

-- The same deck boundaries drive the physical track and the trail of sparks.
-- The winged spark marks the overlap of the two decks.
local function deck(from,x,width,y)
 return {from=from,x=x,width=width,y=y}
end
for world,course in R.courses do
 local lanes={}
 function course.boostX(j) return lanes[j] end
 for i,stage in course.stages do
  local base=(i-1)*course.length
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
    -- The gap starts at the leading edge of the lethal lip.
    floor.to=at-obstacle.gap/2+R.dangerWidth
    floor=deck(at+obstacle.gap/2,obstacle.x,obstacle.width,obstacle.y)
    table.insert(stage.decks,floor)
   end
   table.insert(points,{at=at,x=x,y=y+(R.jump(stage.level,world)+2),high=not obstacle.lane})
  end
  floor.to=course.length
  table.insert(points,{at=course.length,x=0})
  local nextPoint,section=2,1
  for j=1,14 do
   local t=course.spacing*j
   while t>points[nextPoint].at do nextPoint+=1 end
   while t>stage.decks[section].to and section<#stage.decks do section+=1 end
   local a,b=points[nextPoint-1],points[nextPoint]
   local x=a.x+(b.x-a.x)*(t-a.at)/(b.at-a.at)
   local high=t==b.at and b.high or false
   local y=if high then b.y else stage.decks[section].y+2.5
   table.insert(course.items,{d=base+t,x=x,y=y,value=math.max(1,math.floor((high and 9*i or i+2)*world*.4)),high=high})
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
