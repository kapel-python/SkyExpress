-- Manual course regression. Never steer the character to test a route.
local fs=require("@lune/fs")
local R=require("./Route")
assert(R.guide==nil)
for _,script in {"Client","Flight"} do
 local source=fs.readFile(script..".luau")
 for _,pattern in {"AutoRun","AssistX",":Move%s*%(","%.Jump%s*=%s*true"} do
  assert(not source:find(pattern),script.." still contains running assistance")
 end
end

assert(#R.courses==5 and R.course(1)==R and R.course(5)==R.aurora)
local longest=0
for world,course in R.courses do
assert(R.course(world)==course and course.origin==1080*(world-1))
assert(R.unlocked(world-1)==world)
for n=1,R.max do
 assert(R.speed(n,world)-R.speed(n-1,world)==4)
 assert(math.abs(R.jump(n,world)-R.jump(n-1,world)-.6)<.001)
end
assert(course.length>180 and R.speed(R.max,world)>=100)
local maxGap=0
assert(#course.stages==course.count and #course.names==course.count+1 and #course.missions==course.count)
assert(#course.items==14*course.count and #course.boosts==2*course.count)
assert(R.max>=20 and course.count==10 and #course.colors==course.count)
local trials,gaps,hurdles,gates=0,0,0,0
local function range(v,h,rise)
 local vy=math.sqrt(2*R.gravity*h)
 return v*(vy+math.sqrt(vy*vy-2*R.gravity*rise))/R.gravity
end
-- At maximum speed a level jump centered on a spark should land
-- before the next ground spark, even with the temporary boost.
assert(range(R.speed(R.max,world)+6,R.jump(R.max,world),0)<2*course.spacing)
for i,stage in course.stages do
 local level=stage.level
 assert(level>=0 and level<=R.max and (i==1 or level>=course.stages[i-1].level))
 local base=(i-1)*course.length
 local decks=stage.decks
 assert(#decks>=2 and decks[1].from==0 and decks[#decks].to==course.length)
 for _,deck in decks do
  assert(deck.y>=0 and deck.y+R.jump(R.max)+3<=R.pickupCeiling,"outside server pickup zone")
  assert(deck.to-deck.from>=(level==0 and 16 or 15) and math.abs(deck.x)+deck.width/2<=16,course.title.." stage "..i.." deck length "..(deck.to-deck.from))
 end
 local section=1
 local previous=0
 for _,b in ipairs(stage) do
  assert(b.at-previous>=2*course.spacing and b.at<=course.length-2*course.spacing and b.at%course.spacing==0)
  previous=b.at
  local spark=course.items[(i-1)*14+b.at/course.spacing]
  local from=decks[section]
  assert(spark.high==(b.lane==nil))
  if b.gap then
   gaps+=1
   maxGap=math.max(maxGap,b.gap)
   section+=1
   local to=decks[section]
   assert(math.abs(to.from-from.to+R.dangerWidth-b.gap)<.001)
   -- The line through the pickup must leave room for a two-stud avatar
   -- on both decks. No diagonal long jump is required on the main path.
   for _,deck in {from,to} do assert(math.abs(spark.x-deck.x)+1.9<=deck.width/2) end
  elseif b.lane then
   gates+=1
   assert(spark.x==b.lane and math.abs(b.lane)<=12)
   continue
  else
   hurdles+=1
   if b.period then
    assert(R.liftPeriod({X=course.origin+from.x,Z=-base-b.at})==b.period)
   end
  end
  -- Ballistic clearance for each obstacle, not a timed playthrough.
  -- Faster couriers can release forward input in midair to land sooner.
  for speed=level,R.max do
   for jump=level,R.max do
    for _,extra in {0,6} do
     local v,h=R.speed(speed,world)+extra,R.jump(jump,world)
     if b.gap then
      local reach=range(v,h,decks[section].y-from.y)
      -- Leave room for both feet and at least 55 ms of takeoff timing.
      assert(reach>=b.gap+2+.055*v)
      assert(reach>=decks[section].from-from.to+R.dangerWidth+2,"gap "..b.gap.." in stage "..i)
      if world>=3 then assert(b.gap>range(R.speed(0),R.jump(0),0)) end
     else
      -- Half-depth of the load, avatar radius and half a frame at 20 fps.
      local dt=2/v+.025
      local low=b.height-(b.period and 2.1 or 0)
      assert(h-.5*R.gravity*dt*dt>low)
     end
     trials+=1
    end
   end
  end
 end
 if stage.express then
  local lane=stage.express
  local first=lane.from-decks[1].to
  local last=decks[#decks].from-lane.to
  assert(math.min(first,last)+R.dangerWidth>range(R.speed(0)+6,R.jump(0),0))
  assert(range(R.speed(R.max),R.jump(R.max),lane.y)>=math.max(first,last)+R.dangerWidth+2)
 end
 for j=1,14 do
  local spark=course.items[(i-1)*14+j]
  assert(spark.d==base+j*course.spacing and spark.value>0)
  if spark.high then continue end
  local safe=false
  for _,deck in decks do
   if spark.d>=base+deck.from and spark.d<=base+deck.to then
    safe=math.abs(spark.x-deck.x)+1<=deck.width/2 and spark.y==deck.y+2.5
   end
  end
  assert(safe,"spark outside the lane in stage "..i)
 end
 for j=2*i-1,2*i do
  local deck=if j%2==1 then decks[1] else decks[#decks]
  local at=course.boosts[j]-base
  assert(at-5>=deck.from and at+5<=deck.to and deck.y==0 and math.abs(course.boostX(j))+4<=deck.width/2)
 end
end
assert(gaps>=30 and gates>=4 and hurdles>=4)
assert(maxGap>longest)
-- The longest jump in every world must defeat a starter even with a pad.
assert(maxGap>range(R.speed(0,world)+6,R.jump(0,world),0))
if world==1 then
 assert(#course.stages[1].decks>=5 and course.stages[1].level==0)
end
if world==5 then
 assert(maxGap>range(R.speed(R.max,world)+6,R.jump(0,world),0))
 assert(maxGap>range(R.speed(0,world)+6,R.jump(R.max,world),0))
end
longest=maxGap
print("Manual course:",course.title,gaps,"gaps,",hurdles,"hurdles,",gates,"gates,",trials,"clearance checks")
end
