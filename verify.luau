local r=require("@lune/roblox")
local fs=require("@lune/fs")
local game=r.deserializePlace(fs.readFile("SkyExpress.rbxl"))
local w=game:GetService("Workspace")
local R=require("./Route")
assert(w.Gravity==R.gravity and not w.StreamingEnabled)
-- Stay below the known-good v26 join footprint even with five courses.
assert(#game:GetDescendants()<=4280, "Too many instances in the join snapshot")

-- All perfect runs must fund both skills without repeat runs or fragile cargo.
local balance=0
for world,course in R.courses do
 local earned=R.finishBonus(world,0)
 for i=1,course.count do earned+=course.reward(i)+R.clean(i,world) end
 for j,item in course.items do
  earned+=item.value+R.milestone(j)
  if j%6==0 then earned+=R.combo(j) end
 end
 balance+=earned
 print(course.title,"perfect run:",earned)
 if world==1 then assert(earned<3000 and earned>620) end
 local nextCourse=R.course(world+1)
 if nextCourse then
  for level=course.level,nextCourse.level-1 do balance-=2*R.cost(level) end
  assert(balance>=0,"unfunded skill gate")
  assert(R.returnWorld(course.level,course.level,world+1)==world)
 end
end

local sources={CandyScene="CandyScene",Route="Route",Dispatch="Server",Cockpit="Client",Flight="Flight",
 Landscape="Landscape",Geometry="Geometry",scenery="scenery",aurora="aurora",biomes="biomes",Track="Track"}
local scripts,spawn,rotors,practice=0,0,0,0
local strips,barriers=0,0
local props,pads={},{}
local solids,boosts,lifts={},{},{}
for i in R.courses do boosts[i]={} lifts[i]={} end
for _,o in game:GetDescendants() do
 if o:IsA("LuaSourceContainer") then
  assert(o.Source==fs.readFile(sources[o.Name]..".luau"))
  assert(not string.find(o.Source,"x%-api%-key"))
  sources[o.Name]=nil
  scripts+=1
 end
 if o:IsA("BasePart") then
  assert(o.Anchored)
  if o:IsA("SpawnLocation") then
   assert(o.CFrame.Position.Z==-R.start and o.Neutral)
   spawn+=1
  end
  if o.Name=="Тренажёр" and o.CanCollide then practice+=1 end
  local world=math.round(o.CFrame.Position.X/R.course(2).origin)+1
  if o.Name=="Стартовая зона" then
   assert(not o.CanCollide and o.Size.X==R.padWidth and o.CFrame.Position.Z==R.padZ)
   pads[world]=true
  end
  if o.Name=="Разгон" then boosts[world][-o.CFrame.Position.Z]=o.CFrame.Position.X end
  if o.Parent.Name=="Ловушки" or o.Parent.Name=="Подъёмники" then
   assert(o.CanTouch)
   if o.Name=="Смертельная полоса" then
    assert(not o.CanCollide and o.Size.Z==R.dangerWidth)
    strips+=1
   else
    assert(o.Name=="Груз" and o.CanCollide)
    barriers+=1
   end
  end
  if o.Parent.Name=="Подъёмники" then
   assert(o.CanCollide and o.Name=="Груз")
   lifts[world][-o.CFrame.Position.Z]=assert(R.liftPeriod(o.CFrame.Position))
  end
  if o.CanCollide then table.insert(solids,o) end
 end
 if o:IsA("Model") and o.Parent.Name=="Винты" then
  assert(o.PrimaryPart)
  rotors+=1
 elseif o:IsA("Model") and o.Parent.Name=="Движение" then
  assert(o.PrimaryPart)
  props[o.Name]=(props[o.Name] or 0)+1
 end
end
local candy=game:GetService("StarterPack"):FindFirstChild(R.candy)
assert(not candy,"Радужка must be awarded by Dispatch only")
assert(next(sources)==nil)
assert(scripts==11 and spawn==1 and rotors==4 and practice==7)
assert(props["Орбита"]==3 and props["Часы"]==1 and props["Почта"]>0)
local map=w["Небесный экспресс"]
assert(map:IsA("Folder") and not w:FindFirstChild("Дальний план"))
for _,o in solids do assert(o:IsDescendantOf(map)) end
for _,name in {"Винты","Движение","Подъёмники","Отправление"} do assert(map:FindFirstChild(name)) end
assert(game:GetService("ReplicatedStorage").Courier:IsA("RemoteEvent"))

local train=game:GetService("ReplicatedStorage")["Экспресс"]
assert(train.PrimaryPart and not props["Экспресс"])
for i=1,3 do assert(map["Рекорды"].Display["Place"..i]) end
assert(map["Вокзал"].CanCollide and map["Заказ"].Parent==map)
assert(map["Полярный вокзал"].CanCollide)
local seats=0
for _,o in train:GetChildren() do
 if o.Name=="Сиденье" then seats+=1 end
end
assert(seats==#R.seats)

-- Check actual serialized collision boxes, including non-track scenery.
local function hasBox(name,x,y,d,sx,sy,sz)
 for _,o in solids do
  if o.Name==name and (o.CFrame.Position-r.Vector3.new(x,y+60,-d)).Magnitude<.001
   and (o.Size-r.Vector3.new(sx,sy,sz)).Magnitude<.001 then return true end
 end
 return false
end
for world,course in R.courses do
local origin=course.origin
assert(pads[world])
local dock=map["Посадка "..world]
local sign=map["Расписание "..world].Display
assert(sign.Departure and string.find(sign.Line.Text,R.course(world%#R.courses+1).title,1,true))
if world>1 and world<5 then assert(map["Вокзал "..world].CanCollide) end
assert((dock.CFrame.Position-r.Vector3.new(origin,62.6,125)).Magnitude<.001,tostring(dock.CFrame.Position))
assert(hasBox("Трап",origin,-.55,-123.3,16,1.1,6.6))
for _,o in solids do
 local pos=o.CFrame.Position
 if math.abs(pos.X-origin)<6+o.Size.X/2 and pos.Z>=118 then
  assert(pos.Y+o.Size.Y/2<=60.01,"blocked platform")
 end
end
for j,d in course.boosts do assert(boosts[world][d]==origin+course.boostX(j)) end
for i,stage in course.stages do
 local base=(i-1)*R.length
 local function checkDeck(deck)
  assert(hasBox("Полотно",origin+deck.x,deck.y-1,base+(deck.from+deck.to)/2,deck.width,2,deck.to-deck.from))
 end
 for _,deck in stage.decks do checkDeck(deck) end
 if stage.express then checkDeck(stage.express) end
 local section=1
 for _,b in ipairs(stage) do
  local deck=stage.decks[section]
  local d=base+b.at
  if b.gap then
   section+=1
   for _,o in solids do
    local pos=o.CFrame.Position
    if math.abs(pos.X-origin)<50 and math.abs(-pos.Z-d-R.dangerWidth/2)<(o.Size.Z+b.gap-R.dangerWidth)/2-.001 then
     local lane=stage.express
     assert(lane and o.Name=="Полотно" and pos.X==origin+lane.x and o.Size.X==lane.width,
      "unexpected bridge: "..o.Name.." at "..d)
    end
   end
  elseif b.lane then
   local x=math.sign(b.lane)*(math.abs(b.lane)-16)
   assert(hasBox("Груз",origin+x,deck.y+6.75,d,2*math.abs(b.lane),13.5,2))
  else
   assert(hasBox("Груз",origin+deck.x,deck.y+b.height/2,d,deck.width,b.height,2))
   assert(lifts[world][d]==b.period)
  end
 end
end
end
assert(strips==168+32+1 and barriers==32)
print("Place verified:",scripts,"scripts,",practice,"practice platforms,",#solids,"solid parts")
