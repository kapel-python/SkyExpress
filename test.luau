local fs=require("@lune/fs")
local luau=require("@lune/luau")
local r=require("@lune/roblox")
local V=r.Vector3.new
local function signal()
 local s={}
 function s:Connect(cb) self.fire=cb end
 return s
end
local R=require("./Route")
local events={}
local remote={OnServerEvent=signal(),FireClient=function(_,p,kind,...)
 events[kind]=(events[kind] or 0)+1
end}
local rep={WaitForChild=function(_,name) return if name=="Route" then R else remote end}
local players={PlayerAdded=signal(),PlayerRemoving=signal(),GetPlayers=function()return {}end}
local run={Heartbeat=signal()}
local data={}
local db={GetAsync=function(_,k)return data[k] end,UpdateAsync=function(_,k,cb)data[k]=cb(data[k]) return data[k] end}
local services={Players=players,RunService=run,ReplicatedStorage=rep,DataStoreService={GetDataStore=function(_,name)
 assert(name=="Express_v1")
 return db
end},HttpService={GenerateGUID=function() return "id" end}}
local now=100
local counter={Position=V(23,62.7,61)}
local stops={}
for i,c in R.courses do stops[i]={Position=V(c.origin,62.6,125)} end
local cycles=0
local stripe,barrier,lift=signal(),signal(),signal()
local hazards={GetChildren=function() return {{Touched=stripe},{Touched=barrier}} end}
local lifts={GetChildren=function()
 local blocks={}
 for _,course in R.courses do
  for i,stage in course.stages do
   for _,b in ipairs(stage) do
    if b.period then
     table.insert(blocks,{Touched=lift,CFrame=r.CFrame.new(course.origin,0,-((i-1)*course.length+b.at))})
    end
   end
  end
 end
 return blocks
end}
services.TweenService={Create=function(_,_,info,goal)
 assert(info.duration>1 and info.repeatCount==-1 and info.reverse)
 assert(math.abs(goal.CFrame.Position.Y+2.1)<.01 and goal.Color.G>goal.Color.R)
 return {Play=function() cycles+=1 end}
end}
local board={FindFirstChild=function(self,k) return self[k] end,Place1={},Place2={},Place3={}}
local map={FindFirstChild=function(_,name)
 if name=="Рекорды" then return {FindFirstChild=function(_,k) assert(k=="Display") return board end} end
 if name=="Ловушки" then return hazards end
 if name=="Подъёмники" then return lifts end
 local idx=name:match("^Посадка (%d+)$")
 if idx then return stops[tonumber(idx)] end
 assert(name=="Заказ")
 return counter
end}
local workspace={GetServerTimeNow=function()return now end,FindFirstChild=function(_,name)
 assert(name=="Небесный экспресс")
 return map
end}
local game={GetService=function(_,k)return services[k]end,BindToClose=function()end}
local mt={__newindex=function(t,k,v)rawset(t,k,v) if k=="Parent" then v[t.Name]=t end end}
local timeout
local t={delay=function(seconds,callback) assert(seconds==10) timeout=callback end,spawn=function(fn,...) if select("#",...)>0 then fn(...) end end,wait=function()return false end}
local source=fs.readFile("Server.luau")
local function tweenInfo(duration,_,_,repeatCount,reverse)
 return {duration=duration,repeatCount=repeatCount,reverse=reverse}
end
local env={TweenInfo={new=tweenInfo},game=game,workspace=workspace,require=function(m)return m end,DateTime={now=function()return {UnixTimestampMillis=42}end},
 task=t,Instance={new=function(kind)return setmetatable({Triggered=signal(),IsA=function(_,k)return k==kind end},mt)end},Vector3=r.Vector3,
 CFrame=r.CFrame,Color3=r.Color3,Enum=r.Enum,os={clock=function()return now end}}
luau.load(source,{environment=env})()
assert(cycles>=4 and cycles==#lifts:GetChildren())
local h={Health=100}
local root={}
local ch={HumanoidRootPart=root,FindFirstChild=function(self,k)return self[k] end,FindFirstChildOfClass=function()return h end,
 WaitForChild=function(_,key)return if key=="Humanoid" then h else root end,PivotTo=function(_,cf)root.Position=cf.Position end}
local p={ChildAdded=signal(),Backpack={},FindFirstChildOfClass=function(self,k)return self[k]end,Name="Courier",UserId=1,CharacterAdded=signal(),Character=ch,SetAttribute=function(self,k,v)self[k]=v end}
function players:GetPlayerFromCharacter(model) return model==ch and p or nil end
local foot={Parent=ch}
local function action(key)
 now+=.25
 remote.OnServerEvent.fire(p,key)
end
local function tick(dt)
 now+=dt
 run.Heartbeat.fire(dt)
end
local function step(x,y,d)
 root.Position=V(x,y+60,-d)
 tick(if p.Phase=="Running" then 2 else .25)
end
local function collect(j)
 local item=R.items[j]
 step(item.x,item.y,item.d)
end
local function takeOrder()
 step(23,3,-61)
 counter.Fragile.Triggered.fire(p)
 assert(p.Fragile)
end
local function start(walk)
 if walk then
  local x=R.course(p.World).origin
  step(x+12,3,-R.padZ)
  assert(p.Phase=="Lobby")
  step(x,3,-R.padZ)
 else
  action("start")
 end
 assert(p.Phase=="Countdown" and p.Start==now+3 and root.Anchored and h.WalkSpeed==0)
 assert(root.Position.Z==12)
 local deadline=p.Start
 action("start")
 action("return")
 tick(2.4)
 assert(p.Phase=="Countdown" and p.Sparks==0 and p.Start==deadline)
 tick(.15)
 assert(p.Phase=="Running" and not root.Anchored and h.WalkSpeed==R.speed(p.Speed,p.World) and h.JumpHeight==R.jump(p.Jump,p.World))
 step(R.course(p.World).origin,3,0)
end

players.PlayerAdded.fire(p)
stripe.fire(foot)
assert(h.Health==100)
assert(p.Cleared==0 and not p.Backpack[R.candy])
assert(p.Loaded and p.Phase=="Lobby" and p.Start==0 and root.Position.Z==-R.start)
assert(h.WalkSpeed==20 and h.JumpHeight==R.jump(0) and not h.AutoJumpEnabled)
action("Speed")
assert(p.Speed==0 and events.need==1)
counter.Fragile.Triggered.fire(p)
assert(not p.Fragile)
step(-34,13,-61)
step(0,-12,-81)
assert(p.Falls==0 and root.Position.Z==-R.start)
collect(1)
assert(p.Sparks==0 and p.Start==0 and p.Coins==0 and events.depot==1)
takeOrder()
start(true)
local deadline=p.Start
for i=1,R.count do
 for j=1,14 do
  local index=(i-1)*14+j
  collect(index)
  local balance=p.Coins
  collect(index)
  assert(p.Coins==balance and p.Sparks==index)
 end
 step(0,3,i*R.length)
 assert(p.Station==i and p.Perfect==i and p.SectionSparks==0)
 if i==1 then
  step(0,-10,R.length+2)
  assert(root.Position.Z==-R.length-3 and p.Falls==1 and p.Boost==0 and not p.Fragile and events.broken==1)
  counter.Fragile.Triggered.fire(p)
  assert(not p.Fragile)
 end
 if i<R.count then
  local balance=p.Coins
  local before=p.Speed
  local cost=R.cost(before)
  if balance>=cost*2 then
   action("Speed")
   remote.OnServerEvent.fire(p,"Speed")
   action("Jump")
   assert(p.Speed==before+1 and p.Jump==before+1 and p.Coins==balance-2*cost)
  end
 end
end
assert(p.Speed>=5 and p.Jump>=5)
assert(board.Place1.Text:find("Courier") and board.Place2.Text=="")
local visitor={ChildAdded=signal(),Name="Express",UserId=2,CharacterAdded=signal(),SetAttribute=p.SetAttribute}
data.pilot_2={Best9000=56.14}
players.PlayerAdded.fire(visitor)
assert(board.Place1.Text:find("Express") and board.Place1.Text:find("00:56.14",1,true))
assert(board.Place2.Text:find("Courier"))
players.PlayerRemoving.fire(visitor)
assert(board.Place1.Text:find("Courier") and board.Place2.Text=="")
assert(p.Sparks==#R.items and p.Wins==1 and p.Best==now-deadline and p.Start==deadline)
assert(p.Bonus==R.reward(R.count) and p.PB and p.Phase=="Finished" and root.Anchored and h.WalkSpeed==0)
local money,best,level=p.Coins,p.Best,p.Speed
action("start")
action("Jump")
tick(2)
assert(p.Phase=="Finished" and p.Coins==money and p.Wins==1)
assert(p.AdvanceAt)
tick(p.AdvanceAt-now+.05)
assert(p.World==1 and p.Best==best and not p.AdvanceAt and root.Position.Z==119)
assert(p.Station==0 and p.Sparks==0 and p.EndTime==0 and h.WalkSpeed==20)
assert(p.Phase=="Lobby" and not root.Anchored and p.Falls==0)
players.PlayerRemoving.fire(p)
assert(data.pilot_1.Best9000==best)
players.PlayerAdded.fire(p)
assert(p.Cleared==1 and p.World==1 and root.Position.X==0 and not p.Backpack[R.candy])
action("home")
assert(p.Coins==money and p.Wins==1 and p.Speed==level and p.Best==best and not p.NoSave)

start()
for i=1,6 do collect(i) end
assert(p.Streak==6 and p.SectionSparks==6 and events.combo>0)
step(12,3,R.items[7].d)
step(12,3,R.items[7].d+5)
assert(p.Streak==0)
collect(8)
assert(p.Streak==1)
local once=p.Earned
action("return")
assert(p.Streak==0 and p.Earned==once and root.Position.Z==12 and p.Falls==1)
step(0,3,0)
for i=1,6 do collect(i) end
assert(p.Earned==once and p.SectionSparks==7)
for i=7,14 do collect(i) end
step(0,3,R.length)
assert(p.Perfect==1 and p.SectionSparks==0 and p.Earned+money==p.Coins)
local checkpoint=p.Coins
for _,hazard in {stripe,barrier,lift} do
 hazard.fire({Parent={Parent=ch}})
 assert(h.Health==100)
 hazard.fire(foot)
 assert(h.Health==0)
 h.Health=100
 p.CharacterAdded.fire(ch)
 assert(p.Station==1 and root.Position.Z==-R.length-3 and p.Coins==checkpoint)
end
step(0,3,R.length+700)
assert(p.Station==1 and p.Coins==checkpoint and root.Position.Z==-R.length-3)
action("lobby")
assert(p.Phase=="Lobby" and p.Earned==0 and p.Coins==checkpoint and p.Start==0 and p.Wins==1)
takeOrder()
start()
step(R.boostX(1),3,R.boosts[1])
assert(p.Boost>now and h.WalkSpeed==R.speed(level)+6)
tick(2)
assert(p.Boost==0 and h.WalkSpeed==R.speed(level))
p.CharacterAdded.fire(ch)
assert(not p.Fragile and p.Falls==1 and events.broken==2)
action("lobby")
takeOrder()
start()
-- Another run with a different pickup pattern and no falls.
for d=R.spacing,R.count*R.length,R.spacing do step(12,3,d) end
assert(p.Phase=="Finished" and p.Fragile and p.Falls==0 and p.Wins==2)
assert(p.Bonus==R.reward(R.count)+60+R.fragileBonus and p.Best<best)
assert(events.go==4 and events.fragile==3)
action("again")
assert(not p.Fragile and p.Phase=="Lobby" and p.World==1)
players.PlayerRemoving.fire(p)

-- A saved time on the short course must survive loading and saving.
data.pilot_1={Coins=100000,Wins=5,Best=32,Speed=10,Jump=10}
players.PlayerAdded.fire(p)
assert(p.Speed==10 and p.Jump==10 and p.Wins==5 and p.Coins==100000 and p.Best==0)
for _,key in {"Speed","Jump"} do
 for i=11,R.max do action(key) assert(p[key]==i) end
 local coins=p.Coins
 action(key)
 assert(p[key]==R.max and p.Coins==coins)
end
players.PlayerRemoving.fire(p)
assert(data.pilot_1.Best==32 and data.pilot_1.Best1800==0)
print("Depot, countdown, orders, purchases, boosts, combo, checkpoints, replay and profiles OK")

-- Keep the side rails, but admit only dockside riders on the correct leg.
local tool={IsA=function(_,kind)return kind=="Tool" end}
function h:UnequipTools() ch[R.candy]=nil end
local function candyTrip(world,fall)
 local coins=p.Coins
 ch[R.candy]=tool
 tick(.1)
 assert(p.CandyTrip==now and root.Anchored and not ch[R.candy])
 action("start")
 action("Jump")
 assert(p.Phase=="Lobby" and root.Anchored)
 tick(R.swallow)
 assert(root.Position.X==R.islandX and not root.Anchored and p.CandyTrip==-1)
 step(R.islandX,3,0)
 assert(p.Coins==coins and p.World==world and p.CandyTrip==-1)
 if fall then
  step(R.islandX+54,3,68)
  assert(root.Position.X==R.islandX+54 and p.CandyTrip==-1)
  step(R.islandX,-9,0)
  assert(root.Position.X==R.islandX and root.Position.Z==12 and p.CandyTrip==-1)
 end
 step(R.islandX,3,15)
 assert(p.CandyTrip==0 and root.Position.X==R.course(world).origin and root.Position.Z==-R.start)
 -- Use it on the very next heartbeat, then return using the item itself.
 ch[R.candy]=tool
 tick(.06)
 assert(root.Anchored and p.CandyTrip==now and not ch[R.candy],"First tap after return was lost")
 local started=p.CandyTrip
 ch[R.candy]=tool
 tick(.06)
 assert(p.CandyTrip==started and not ch[R.candy])
 tick(R.swallow)
 ch[R.candy]=tool
 tick(.06)
 assert(p.CandyTrip==0 and not root.Anchored and not ch[R.candy])
end

local function train(world,dest)
 dest=dest or world%#R.courses+1
 step(R.course(world).origin,3,-75)
 local origin=R.course(world).origin
 tick(R.travel+R.approach)
 local board=stops[world].Board.Triggered.fire
 board(p)
 assert(p.Phase=="Lobby")
 step(origin+12,3,-123)
 assert(root.Position.Z==-R.start)
 step(origin,3,-125)
 assert(root.Position.Z==125 and p.TrainArrival>now)
 tick(R.approach+.1)
 local arrival=p.TrainArrival
 tick(60)
 assert(p.TrainArrival==arrival)
 stops[dest].Board.Triggered.fire(p)
 assert(p.Phase=="Lobby")
 board(p)
 assert(p.ChoosingRoute and p.Phase=="Lobby")
 for _,invalid in {world,0,1.5,"3",R.unlocked(p.Cleared)+1} do
  remote.OnServerEvent.fire(p,"travel",invalid)
  assert(p.Phase=="Lobby" and not p.TrainTarget)
 end
 root.Position=V(origin,63,75)
 remote.OnServerEvent.fire(p,"travel",dest)
 assert(not p.ChoosingRoute and p.Phase=="Lobby")
 root.Position=V(origin,63,125)
 board(p)
 remote.OnServerEvent.fire(p,"cancelRoute")
 assert(not p.ChoosingRoute and p.Phase=="Lobby")
 board(p)
 remote.OnServerEvent.fire(p,"travel",dest)
 assert(p.TrainTarget==dest and not p.ChoosingRoute)
 assert(p.Phase=="Train" and h.Sit and root.Anchored)
 ch[R.candy]=tool
 tick(.1)
 assert(not ch[R.candy] and (p.CandyTrip or 0)==0 and p.Phase=="Train")
 action("start")
 action("Jump")
 assert(p.Phase=="Train" and h.WalkSpeed==0)
 tick(p.Departure-now+R.travel/2)
 assert(root.Position.X==origin and root.Position.Z==125,"server exposed passenger motion")
 tick(R.travel/2)
 assert(p.Phase=="Lobby" and p.World==dest and not h.Sit and not root.Anchored)
 assert(root.Position.X==R.course(p.World).origin and root.Position.Z==103)
end
-- Even a maxed legacy profile has to complete this campaign.
data.pilot_1={Coins=50000,Speed=20,Jump=20,Best=32,Best9000=77,Best1800=52,BestAurora=38,Wins=100}
players.PlayerAdded.fire(p)
stripe.fire(foot)
assert(h.Health==100)
assert(p.Cleared==0 and not p.Backpack[R.candy])
tick(R.approach+R.travel)
step(0,3,-125)
stops[1].Board.Triggered.fire(p)
assert(events.locked and p.Phase=="Lobby")
ch[R.candy]=tool
tick(.1)
assert(not ch[R.candy] and not root.Anchored and (p.CandyTrip or 0)==0)
players.PlayerRemoving.fire(p)
tick(.1)
data.pilot_1.Cleared=1
data.pilot_1.Jump=0
data.pilot_1.Speed=0
data.pilot_1.LastWorld=nil
players.PlayerAdded.fire(p)
action("home")
tick(R.approach+R.travel)
step(0,3,-125)
stops[1].Board.Triggered.fire(p)
assert(p.TrainArrival>now and p.Phase=="Lobby")
tick(R.approach)
step(0,3,-101)
assert(p.TrainArrival)
step(0,3,-92)
assert(not p.TrainArrival and p.TrainRetreat==now)
step(0,3,-115)
assert(not p.TrainRetreat and p.TrainArrival==now+.25)
step(0,3,-92)
assert(not p.TrainArrival and p.TrainRetreat)
tick(R.travel+.1)
assert(not p.TrainArrival and not p.TrainRetreat)
step(0,3,-75)
train(1)
assert(p.Speed==0 and p.Jump==0 and players.RespawnTime==1)
for world=2,#R.courses do
 local course=R.course(world)
 assert(p.World==world and p.Best==0 and p.Cleared==world-1 and not p.Backpack[R.candy])
 start(true)
 action("home")
 assert(p.World==world and p.Phase=="Running")
 for i=1,course.count do
  for j=1,14 do
   local item=course.items[(i-1)*14+j]
   step(course.origin+item.x,item.y,item.d)
   local balance=p.Coins
   if i==2 and j==2 then
    local elapsed=now-p.Start
    players.PlayerRemoving.fire(p)
    now+=45
    if world==2 then p.Character=nil end
    players.PlayerAdded.fire(p)
    if not p.Character then p.Character=ch p.CharacterAdded.fire(ch) end
    assert(p.Phase=="Running" and p.World==world and p.Station==1 and root.Position.Z==-course.length-3)
    assert(p.Falls==1 and p.Sparks==16 and p.Perfect==1 and p.SectionSparks==2)
    assert(math.abs(now-p.Start-elapsed)<.001 and p.Restored:sub(1,16)==string.rep("1",16))
    assert(p.Speed==0 and p.Jump==0 and h.WalkSpeed==R.speed(0,world))
    step(course.origin+course.items[15].x,course.items[15].y,course.items[15].d)
   end
   step(course.origin+item.x,item.y,item.d)
   assert(p.Coins==balance)
  end
  step(course.origin,3,i*course.length)
  assert(p.Station==i and p.Perfect==i,world.." "..i.." "..p.Station.." "..p.Sparks.." "..p.Falls)
  if i==1 then
   step(0,3,200)
   assert(root.Position.X==course.origin and root.Position.Z==-course.length-3 and p.Falls==1)
  end
 end
 assert(p.Sparks==140 and p.Phase=="Finished" and p.Best>0 and p.Wins==99+world)
 assert(p.Cleared==world and data.pilot_1.Cleared==world)
 assert(not data.pilot_1.Run and data.pilot_1.LastWorld==world)
 assert((p.Backpack[R.candy]~=nil)==(world==#R.courses))
 tick(R.resultsTime+.1)
 if world==#R.courses then
  assert(p.Phase=="Finished" and not p.AdvanceAt)
  action("again")
 end
 assert(p.World==world and p.Phase=="Lobby" and p.Sparks==0)
 if world<#R.courses then train(world,world+1) end
end
local auroraBest=p.Best
players.PlayerRemoving.fire(p)
p.Backpack={}
players.PlayerAdded.fire(p)
assert(p.Cleared==5 and p.Backpack[R.candy] and p.Backpack[R.candy].CanBeDropped==false)
assert(p.World==5 and p.Best==auroraBest and root.Position.X==R.aurora.origin)
train(5)
-- Exercise all 20 directed routes, including non-adjacent stops.
for origin=1,#R.courses do
 if p.World~=origin then train(p.World,origin) end
 for dest=1,#R.courses do
  if dest==origin then continue end
  train(origin,dest)
  train(dest,origin)
 end
end
train(5,1)
assert(p.Best==77)
-- An unrelated tool with the same name must not trigger the reward.
ch[R.candy]=tool
tick(.1)
assert(not root.Anchored and (p.CandyTrip or 0)==0)
tool=p.Backpack[R.candy]
candyTrip(1,false)
ch[R.candy]=tool
tick(.1)
action("leaveClouds")
assert(root.Anchored and p.CandyTrip>0)
h.Health=0
tick(.1)
assert(not root.Anchored and p.CandyTrip==0)
h.Health=100
p.Backpack={IsA=function(_,k)return k=="Backpack"end}
p.ChildAdded.fire(p.Backpack)
local replacement=p.Backpack[R.candy]
assert(replacement and replacement~=tool)
p.CharacterAdded.fire(ch)
assert(p.Backpack[R.candy]==replacement)
tool=replacement
tick(3)
ch[R.candy]=tool
tick(.1)
tick(R.swallow)
action("leaveClouds")
assert(not root.Anchored and p.CandyTrip==0 and root.Position.Z==-R.start and h.WalkSpeed>0)
ch[R.candy]=tool
tick(.06)
assert(p.CandyTrip==now and root.Anchored)
tick(R.swallow)
action("leaveClouds")
assert(p.CandyTrip==0 and not root.Anchored)
print("Candy reset, re-entry and island return button OK")
train(1)
candyTrip(2,true)
print("Candy, locked actions, island exit, fall, immediate reuse and both terminals OK")
assert(p.Best>0)
start()
ch[R.candy]=tool
tick(.1)
assert(root.Anchored and p.CandyTrip==now)
tick(R.swallow)
ch[R.candy]=tool
tick(.1)
assert(not root.Anchored and not ch[R.candy])
assert(p.CandyTrip==0 and p.Phase=="Running" and p.World==2 and root.Position.X==R.course(2).origin and root.Position.Z==12)
action("lobby")
action("home")
assert(p.Best==77 and p.Cleared==5)
tick(R.approach+R.travel)
-- Two passengers on the same platform have independent calls and departures.
local otherRoot,otherHumanoid={},{Health=100}
local otherCh=setmetatable({HumanoidRootPart=otherRoot,PivotTo=function(_,cf) otherRoot.Position=cf.Position end,
 FindFirstChildOfClass=function() return otherHumanoid end,
 WaitForChild=function(_,k) return k=="Humanoid" and otherHumanoid or otherRoot end},{__index=ch})
local other={ChildAdded=signal(),Name="Peer",FindFirstChildOfClass=p.FindFirstChildOfClass,UserId=62,CharacterAdded=signal(),SetAttribute=p.SetAttribute,Character=otherCh}
data.pilot_62={Cleared=2}
players.PlayerAdded.fire(other)
remote.OnServerEvent.fire(other,"home")
step(0,3,-125)
assert(p.TrainArrival and not other.TrainArrival)
otherRoot.Position=stops[1].Position
tick(.15)
local theirs=other.TrainArrival
assert(theirs>p.TrainArrival)
step(0,3,-75)
assert(p.TrainRetreat and not p.TrainArrival and other.TrainArrival==theirs)
tick(R.approach+.1)
step(0,3,-125)
stops[1].Board.Triggered.fire(p)
assert(p.Phase=="Lobby","cannot board a peer's train")
tick(R.approach+.1)
stops[1].Board.Triggered.fire(other)
remote.OnServerEvent.fire(other,"travel",2)
tick(.2)
assert(other.Phase=="Train" and p.Phase=="Lobby" and p.TrainArrival)
stops[1].Board.Triggered.fire(p)
remote.OnServerEvent.fire(p,"travel",4)
assert(p.TrainTarget==4 and other.TrainTarget==2)
assert(p.Phase=="Train" and p.Departure>other.Departure)
tick(other.Departure+R.travel-now+.05)
assert(other.World==2 and other.Phase=="Lobby" and not otherRoot.Anchored)
assert(p.World==1 and p.Phase=="Train" and root.Anchored)
p.CharacterAdded.fire(ch)
assert(p.Phase=="Lobby" and not root.Anchored and not h.Sit)
assert(other.World==2 and other.Phase=="Lobby")
players.PlayerRemoving.fire(other)
players.PlayerRemoving.fire(p)
assert(data.pilot_1.Best==32 and data.pilot_1.Best9000==77 and data.pilot_1.Best1800==52 and data.pilot_1.BestAurora==38 and data.pilot_1.Best15000==auroraBest)
print("On-demand trains, round trips, world access independent of upgrades, checkpoint rejoin, Aurora course, reset and records OK")

-- Revisiting an earlier world must not erase unlocks or force a later spawn.
players.PlayerAdded.fire(p)
assert(p.World==1 and p.Cleared==5 and p.Phase=="Lobby" and not p.Restored)
players.PlayerRemoving.fire(p)
local previous=data.pilot_1
p.Backpack={}
data.pilot_1={Cleared=1,LastWorld=5,Run={World=5,Station=7}}
players.PlayerAdded.fire(p)
assert(p.World==2 and p.Phase=="Lobby" and p.Station==0 and not p.Backpack[R.candy])
players.PlayerRemoving.fire(p)
data.pilot_1=previous
-- Start without station props and simulate a read taking longer than the deadline.
workspace.FindFirstChild=function() return nil end
luau.load(source,{environment=env})()
local original=data.pilot_1
db.GetAsync=function()
 timeout()
 return original
end
p.Loaded=false
players.PlayerAdded.fire(p)
assert(p.Loaded and p.NoSave and p.Phase=="Lobby" and p.Coins==0)
start()
players.PlayerRemoving.fire(p)
assert(data.pilot_1==original)
print("Startup without decoration and delayed profile read OK")

-- Roblox cannot replicate a table in an attribute. Bad data must never
-- leave the session "ready" while the client is waiting for Loaded.
local malformed={Coins=3200,Best1800={seconds=67}}
db.GetAsync=function() return malformed end
local function strictSet(self,key,value)
 assert(type(value)~="table","invalid attribute "..key)
 self[key]=value
end
p.Loaded=false
p.SetAttribute=strictSet
players.PlayerAdded.fire(p)
timeout()
assert(p.Loaded and p.NoSave and p.Phase=="Lobby" and h.WalkSpeed>0)
players.PlayerRemoving.fire(p)
assert(data.pilot_1==original)
print("Malformed profile enters temporary session without writes OK")
