local Players=game:GetService("Players")
local Rep=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local R=require(Rep:WaitForChild("Route"))
local event=Rep:WaitForChild("Courier")
local sessions={}
-- Decorative displays and optional jobs must never gate player admission.
local map=workspace:FindFirstChild("Небесный экспресс")
local sign=map and map:FindFirstChild("Рекорды")
local board=sign and sign:FindFirstChild("Display")
local function showRecords()
 if not board then return end
 local runners={}
 for p,s in sessions do
  if s.ready and s.Best1800>0 then table.insert(runners,{name=p.Name,time=s.Best1800}) end
 end
 table.sort(runners,function(a,b)
  if a.time==b.time then return a.name<b.name end
  return a.time<b.time
 end)
 for i=1,3 do
  local runner=runners[i]
  local text=""
  if runner then
   local cs=math.round(100*runner.time)
   text=string.format("%d   %s   •   %02d:%02d.%02d",i,runner.name,math.floor(cs/6000),math.floor(cs/100)%60,cs%100)
  elseif i==1 then
   text="Кто первым зажжёт маяк?"
  end
  local row=board:FindFirstChild("Place"..i)
  if row then row.Text=text end
 end
end
local launch=-12
local function immobilized(s)
 return s.Phase=="Train" or s.Phase=="Countdown" or s.Phase=="Finished"
end
local physics=game:GetService("PhysicsService")
if physics then
 if not physics:IsCollisionGroupRegistered("SkyCouriers") then physics:RegisterCollisionGroup("SkyCouriers") end
 physics:CollisionGroupSetCollidable("SkyCouriers","SkyCouriers",false)
end
local function courierPart(part)
 if part:IsA("BasePart") then part.CollisionGroup="SkyCouriers" end
end
local db
pcall(function() db=game:GetService("DataStoreService"):GetDataStore("Express_v1") end)
local function send(p,kind,...)
 event:FireClient(p,kind,...)
end
local function update(p,s)
 for _,key in {"World","Cleared","Departure","SeatX","Phase","Fragile","Falls","Coins","Speed","Jump","Wins","Best","Station","Sparks","Start","Boost","EndTime","Bonus","Earned","Streak","Perfect","PB","SectionSparks"} do
  p:SetAttribute(key,s[key])
 end
 p.leaderstats["Доставки"].Value=s.Wins
 p.leaderstats["Монеты"].Value=s.Coins
end
local function apply(p,s)
 local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
 if not h then return end
 h.UseJumpPower=false
 h.AutoJumpEnabled=false
 h.JumpHeight=s.Phase=="Train" and 0 or R.jump(s.Jump)
 local root=p.Character:FindFirstChild("HumanoidRootPart")
 if root then root.Anchored=immobilized(s) end
 h.WalkSpeed=immobilized(s) and 0 or R.speed(s.Speed)+(s.Boost>workspace:GetServerTimeNow() and 6 or 0)
end
local function reset(s)
 s.Phase="Lobby"
 s.Fragile=false
 s.Falls=0
 s.Station=0
 s.Sparks=0
 s.Bonus=0
 s.Start=0
 s.Boost=0
 s.EndTime=0
 s.Earned=0
 s.Streak=0
 s.Perfect=0
 s.SectionSparks=0
 s.PB=false
 s.previous=0
 s.got={}
 s.pads={}
end
local function clearTrip(p,s)
 if s.trip then
  s.trip=nil
  p:SetAttribute("CandyTrip",0)
 end
end
local function move(p,s,depth)
 clearTrip(p,s)
 local ch=p.Character
 if not ch or not ch:FindFirstChild("HumanoidRootPart") then return end
 local checkpoint=if s.Station==0 then launch else s.Station*R.length+3
 local z=-(depth or (s.Phase=="Lobby" and R.start or checkpoint))
 ch:PivotTo(CFrame.new(R.course(s.World).origin,64,z))
 ch.HumanoidRootPart.AssemblyLinearVelocity=Vector3.zero
 ch.HumanoidRootPart.AssemblyAngularVelocity=Vector3.zero
 s.last=-z
 s.lastX=0
 s.lastY=4
 s.Streak=0
 s.previous=0
 s.Boost=0
 apply(p,s)
 update(p,s)
 send(p,"face")
end
-- The legacy Aurora record belongs to a 900 m layout. Preserve it separately.
local records={"Best1800","BestSky","BestTide","BestVolcano","BestAurora1800"}
local function disembark(p,s,arrived)
 if arrived then s.World=s.World%#R.courses+1 end
 s.Best=s[records[s.World]]
 s.SeatX,s.Departure=nil,nil
 s.Phase="Lobby"
 local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
 if h then h.Sit=false end
 move(p,s,arrived and -103 or R.start)
 send(p,"restart")
end
local function ride(p,s,now)
 if now>=s.Departure+R.travel then disembark(p,s,true) return end
 local x=R.shuttle(s.World,now,s.Departure)
 local ch=p.Character
 local h=ch:FindFirstChildOfClass("Humanoid")
 h.Sit=true
 ch:PivotTo(CFrame.new(x+s.SeatX,63.65,132))
end

local function recover(p,s)
 if s.Phase=="Train" then disembark(p,s,false) return end
 if s.Phase=="Running" then
  s.Falls+=1
  if s.Fragile then
   s.Fragile=false
   send(p,"broken")
  end
 end
 move(p,s)
 if s.Phase=="Running" then send(p,"back") end
end
local function pay(s,amount)
 s.Coins+=amount
 s.Earned+=amount
end
local pending=0
local function save(p,s)
 if not s.persist then return end
 pending+=1
 while s.saving do task.wait(.1) end
 s.saving=true
 local record={Coins=s.Coins,Speed=s.Speed,Jump=s.Jump,Best=s.legacyBest,BestAurora=s.BestAurora,
  Cleared=s.Cleared,Wins=s.Wins,Stamp=DateTime.now().UnixTimestampMillis}
 for _,key in records do record[key]=s[key] end
 local ok=false
 for i=1,3 do
  local committed
  ok,committed=pcall(function()
   return db:UpdateAsync("pilot_"..p.UserId,function(old)
    if old and (old.Stamp or 0)>s.joined and old.Session~=s.id then return nil end
    record.Session=s.id
    return record
   end)
  end)
  if ok then ok=committed~=nil break end
  task.wait(i)
 end
 if p.Parent then p:SetAttribute("NoSave",not ok) end
 s.saving=false
 pending-=1
end
-- Check the whole record before mutating session state. SetAttribute
-- rejects tables, and a partial load must not be written back on leave.
local function validProfile(data)
 if data==nil then return true end
 if type(data)~="table" then return false end
 for _,key in {"Coins","Wins","Speed","Jump","Best","BestAurora","Cleared",table.unpack(records)} do
  local value=data[key]
  if value~=nil then
   if type(value)~="number" or not (value>=0 and value<math.huge) then return false end
   if key=="Cleared" and (value%1~=0 or value>#R.courses) then return false end
   if (key=="Speed" or key=="Jump") and value%1~=0 then return false end
  end
 end
 return true
end
-- Roblox replaces Backpack on respawn. Grant only the server-created tool,
-- whether the profile or the backpack becomes available first.
local function grantCandy(p,s)
 if s.Cleared<#R.courses then return end
 local bag=p:FindFirstChildOfClass("Backpack")
 if not bag or (s.tool and (s.tool.Parent==bag or (p.Character and s.tool.Parent==p.Character))) then return end
 local tool=Instance.new("Tool")
 tool.Name=R.candy
 tool.RequiresHandle=false
 tool.CanBeDropped=false
 tool.ToolTip="Радужка • путешествие на секретный остров и обратно"
 s.tool=tool
 tool.Parent=bag
end
local function join(p)
 if sessions[p] then return end
 local s={World=1,Cleared=0,BestAurora=0,Coins=0,Speed=0,Jump=0,Wins=0,Best=0,legacyBest=0,last=R.start,joined=DateTime.now().UnixTimestampMillis,id=game:GetService("HttpService"):GenerateGUID(false)}
 for _,key in records do s[key]=0 end
 sessions[p]=s
 reset(s)
 p.ChildAdded:Connect(function(child)
  if child:IsA("Backpack") and sessions[p]==s then grantCandy(p,s) end
 end)
 local stats=Instance.new("Folder")
 stats.Name="leaderstats"
 for _,n in {"Монеты","Доставки"} do
  local value=Instance.new("IntValue")
  value.Name=n
  value.Parent=stats
 end
 stats.Parent=p
 local function spawn(ch)
  if physics then
   ch.DescendantAdded:Connect(courierPart)
   for _,part in ch:GetDescendants() do courierPart(part) end
  end
  local root=ch:WaitForChild("HumanoidRootPart",10)
  local h=ch:WaitForChild("Humanoid",10)
  if root and h and ch==p.Character and sessions[p]==s then
   if s.ready then recover(p,s) grantCandy(p,s) else h.WalkSpeed=0 end
  end
 end
 p.CharacterAdded:Connect(spawn)
 if p.Character then task.spawn(spawn,p.Character) end
 local function finish(ok,data)
  if sessions[p]~=s or s.ready then return end
  ok=ok and validProfile(data)
  if ok and data then
   s.Coins=data.Coins or 0
   s.Wins=data.Wins or 0
   s.Speed=math.clamp(data.Speed or 0,0,R.max)
   s.Jump=math.clamp(data.Jump or 0,0,R.max)
   s.legacyBest=data.Best or 0
   s.Cleared=data.Cleared or 0
   for _,key in records do s[key]=data[key] or 0 end
   s.BestAurora=data.BestAurora or 0
   s.World=math.min(s.Cleared+1,#R.courses)
   s.Best=s[records[s.World]]
  end
  s.persist=ok
  p:SetAttribute("NoSave",not ok)
  s.ready=true
  update(p,s)
  move(p,s)
  grantCandy(p,s)
  p:SetAttribute("Loaded",true)
  showRecords()
 end
 -- Ignore late responses. A temporary session must never overwrite a profile.
 task.delay(10,function() finish(false,nil) end)
 for attempt=1,3 do
  local ok,data=pcall(function() return db:GetAsync("pilot_"..p.UserId) end)
  if sessions[p]~=s or s.ready then return end
  if ok or not db or Run:IsStudio() or attempt==3 then
   finish(ok,data)
   return
  end
  task.wait(attempt*.45)
 end
end
Players.PlayerAdded:Connect(join)
for _,p in Players:GetPlayers() do task.spawn(join,p) end
Players.PlayerRemoving:Connect(function(p)
 local s=sessions[p]
 sessions[p]=nil
 showRecords()
 if s and s.ready then save(p,s) end
end)
game:BindToClose(function()
 for p,s in sessions do
  sessions[p]=nil
  if s.ready then task.spawn(save,p,s) end
 end
 while pending>0 do task.wait(.1) end
end)
task.spawn(function()
 while task.wait(60) do
  for p,s in sessions do if s.ready and not s.saving then task.spawn(save,p,s) end end
 end
end)
event.OnServerEvent:Connect(function(p,action)
 local s=sessions[p]
 if not s or not s.ready then return end
 if s.trip then
  if s.trip==-1 and action=="leaveClouds" then move(p,s) end
  return
 end
 if os.clock()<(s.next or 0) then return end
 s.next=os.clock()+.18
 if action=="start" and s.Phase=="Lobby" then
  local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
  if not h or h.Health<=0 or not p.Character:FindFirstChild("HumanoidRootPart") then return end
  if s.World>s.Cleared+1 then send(p,"locked") return end
  if not R.qualified(s.Speed,s.Jump,s.World) then send(p,"level") return end
  s.Phase="Countdown"
  s.Start=workspace:GetServerTimeNow()+3
  move(p,s)
 elseif action=="home" and s.World>1 and s.Phase=="Lobby" then
  s.World=1
  disembark(p,s,false)
 elseif action=="Speed" or action=="Jump" then
  if immobilized(s) then return end
  local cost=R.cost(s[action])
  if s[action]>=R.max then return end
  if cost>s.Coins then send(p,"need",cost-s.Coins) return end
  s.Coins-=cost
  s[action]+=1
  apply(p,s)
  update(p,s)
  send(p,"bought",action,s[action])
 elseif (action=="again" and s.Phase=="Finished") or (action=="lobby" and s.Phase=="Running") then
  reset(s)
  move(p,s)
  update(p,s)
  send(p,"restart")
 elseif action=="return" and s.Phase=="Running" then recover(p,s) end
end)
local function landOnIsland(ch,root)
 ch:PivotTo(CFrame.new(R.islandX,64,12))
 root.AssemblyLinearVelocity=Vector3.zero
 root.AssemblyAngularVelocity=Vector3.zero
end
local function tickPlayer(p,s,now,dt)
 local ch=p.Character
 local h=ch and ch:FindFirstChildOfClass("Humanoid")
 local root=ch and ch:FindFirstChild("HumanoidRootPart")
 if not root or not h then return end
 if h.Health<=0 then
  if s.trip then root.Anchored=false clearTrip(p,s) end
  return
 end
 local tool=ch:FindFirstChild(R.candy)
 if tool and tool:IsA("Tool") then
  h:UnequipTools()
 end
 if tool and tool==s.tool and s.Cleared==#R.courses then
  if s.trip==-1 then move(p,s) return end
  if not s.trip and not immobilized(s) and not root.Anchored
    and root.Position.Y>=58 and root.Position.Y<90 and math.abs(root.Position.X-R.course(s.World).origin)<48 then
   s.trip=now
   root.Anchored=true
   p:SetAttribute("CandyTrip",now)
  end
 end
 if s.trip then
  local pos=root.Position
  if s.trip>0 then
   if now>=s.trip+R.swallow then
    landOnIsland(ch,root)
    root.Anchored=false
    h.WalkSpeed=R.speed(s.Speed)
    s.trip=-1
    p:SetAttribute("CandyTrip",-1)
   end
  elseif pos.Y<53 or math.abs(pos.X-R.islandX)>78 or math.abs(pos.Z)>92 then
   landOnIsland(ch,root)
  elseif math.abs(pos.X-R.islandX)<4 and math.abs(pos.Z+15)<2.5 then
   move(p,s)
  end
  return
 end
 if s.Phase=="Finished" then return end
 if s.Phase=="Countdown" then
  if now<s.Start then return end
  s.Phase="Running"
  apply(p,s)
  update(p,s)
  send(p,"go")
 end
 if s.Phase=="Train" then ride(p,s,now) return end
 local course=R.course(s.World)
 local pos=root.Position
 local x,y,d=pos.X-course.origin,pos.Y-60,-pos.Z
 if s.Phase=="Lobby" then
  local platform=math.abs(x)<=8 and d>=-128
  local halfWidth=if s.World>1 then 31 else 47
  if y< -8 or math.abs(x)>halfWidth or (d< -121 and not platform) then
   move(p,s)
  elseif d> -40 then
   move(p,s,-46)
   send(p,"depot")
  end
  return
 end
 if y< -8 or math.abs(x)>22 or d-s.last>math.max(28,dt*70+12) or d<s.Station*R.length-34 then
  recover(p,s)
  return
 end
 local oldD,oldX,oldY=s.last,s.lastX or x,s.lastY or y
 s.last=d
 s.lastX=x
 s.lastY=y
 local function near(depth,across,up,reachX,reachY,reachD)
  -- Include the segment between samples, so fast players still hit thin pickups.
  local t=if d~=oldD then math.clamp((depth-oldD)/(d-oldD),0,1) else 1
  local between=math.abs(oldD+(d-oldD)*t-depth)<reachD and
   math.abs(oldX+(x-oldX)*t-across)<reachX and math.abs(oldY+(y-oldY)*t-up)<reachY
  return between or (math.abs(d-depth)<reachD and math.abs(x-across)<reachX and math.abs(y-up)<reachY)
 end
 if s.Boost~=0 and now>=s.Boost then s.Boost=0 apply(p,s) update(p,s) end
 -- Tide and Volcano descend up to four studs below the station floor.
 if math.abs(x)>16.5 or y< -2 or y>22 then return end
 for j,at in course.boosts do
  local lane=course.boostX(j)
  if not s.pads[j] and near(at,lane,2.5,4.5,2.5,5.1) then
   s.pads[j]=true
   s.Boost=now+1.65
   apply(p,s)
   update(p,s)
   send(p,"boost")
  end
 end
 local base=s.Station*14
 if s.previous>0 and s.previous<#course.items and d>course.items[s.previous+1].d+4 and not s.got[s.previous+1] then
  s.Streak=0
  s.previous=0
  update(p,s)
 end
 for j=base+1,math.min(#course.items,base+14) do
  local item=course.items[j]
  if not s.got[j] and near(item.d,item.x,item.y,4.2,item.high and 6 or 5,3.8) and (not item.high or y>=item.y-3.1) then
   s.got[j]=true
   s.Sparks+=1
   s.SectionSparks+=1
   s.Streak=if j==s.previous+1 then s.Streak+1 else 1
   s.previous=j
   local extra=({[5]=25,[25]=75,[50]=175})[s.Sparks] or 0
   pay(s,item.value+extra)
   send(p,"pick",j,item.value,extra)
   if s.Streak%6==0 then
    local bonus=math.min(s.Streak*2,60)
    pay(s,bonus)
    send(p,"combo",s.Streak,bonus)
   end
   update(p,s)
  end
 end
 if d>=(s.Station+1)*R.length then
  s.Station+=1
  local payout=course.reward(s.Station)
  if s.SectionSparks>=10 then
   s.Perfect+=1
   local extra=15*s.Station
   pay(s,extra)
   send(p,"clean",extra)
  end
  s.SectionSparks=0
  if s.Station==course.count then
   s.Phase="Finished"
   s.EndTime=math.max(.01,now-s.Start)
   s.Wins+=1
   s.PB=s.Best==0 or s.EndTime<s.Best
   if s.PB then
    s.Best=s.EndTime
    s[records[s.World]]=s.Best
    if s.World==1 then showRecords() end
   end
   s.Bonus=payout+math.min(300,25*s.Wins)+(s.Fragile and R.fragileBonus or 0)
   pay(s,s.Bonus)
   s.Boost=0
   apply(p,s)
   if s.World==s.Cleared+1 then
    s.Cleared=s.World
    grantCandy(p,s)
    task.spawn(save,p,s)
   end
   if R.hats[s.Wins] then send(p,"skin",R.hats[s.Wins]) end
  else
   pay(s,payout)
   send(p,"station",s.Station,payout)
  end
  update(p,s)
 end
end
-- Stations are independent. Keep the train until the last waiting player
-- leaves, using a wider exit zone so a step backwards won't dismiss it.
local stations={}
for world in R.courses do stations[world]={} end
local function dispatch(now)
 for _,stop in stations do stop.wanted=false end
 for p,s in sessions do
  if not s.ready or s.Phase~="Lobby" or s.trip then s.waiting=nil continue end
  local ch=p.Character
  local root=ch and ch:FindFirstChild("HumanoidRootPart")
  local h=ch and ch:FindFirstChildOfClass("Humanoid")
  local pos=root and root.Position
  local near=s.waiting==s.World
  if pos and h and h.Health>0 and pos.Y>56 and pos.Y<80
   and pos.Z>=(near and 98 or 106) and pos.Z<=129
   and math.abs(pos.X-R.course(s.World).origin)<(near and 20 or 14) then
   s.waiting=s.World
   stations[s.World].wanted=true
  else
   s.waiting=nil
  end
 end
 for _,stop in stations do
  if stop.departure and now>=stop.departure+R.travel then
   stop.arrival,stop.departure=nil,nil
  end
  -- Reverse an empty approach at the same point on its easing curve.
  if stop.retreat and now>=stop.retreat+R.approach then stop.retreat=nil end
  if stop.wanted and not stop.arrival then
   stop.arrival=now+(stop.retreat and now-stop.retreat or R.approach)
   stop.retreat=nil
  elseif stop.arrival and not stop.departure and not stop.wanted then
   stop.retreat=now-math.max(0,stop.arrival-now)
   stop.arrival=nil
  end
 end
 for p,s in sessions do
  if not s.ready then continue end
  local stop=stations[s.World]
  if s.arrival~=stop.arrival or s.leaving~=stop.departure or s.retreat~=stop.retreat then
   s.retreat=stop.retreat
   p:SetAttribute("TrainRetreat",s.retreat)
   s.arrival,s.leaving=stop.arrival,stop.departure
   p:SetAttribute("TrainArrival",s.arrival)
   p:SetAttribute("TrainLeaving",s.leaving)
  end
 end
end
local elapsed=0
Run.Heartbeat:Connect(function(dt)
 elapsed+=dt
 if elapsed<.05 then return end
 local now=workspace:GetServerTimeNow()
 for p,s in sessions do if s.ready then tickPlayer(p,s,now,elapsed) end end
 dispatch(now)
 elapsed=0
end)

-- This optional order can only be collected at the counter in the depot.
local counter=map and map:FindFirstChild("Заказ")
if counter then
 local order=Instance.new("ProximityPrompt")
 order.Name="Fragile"
 order.ObjectText="Без падений  +"..R.fragileBonus
 order.ActionText="Взять хрупкий груз"
 order.KeyboardKeyCode=Enum.KeyCode.F
 order.MaxActivationDistance=9
 order.RequiresLineOfSight=false
 order.HoldDuration=.35
 order.Triggered:Connect(function(p)
  local s=sessions[p]
  if not s or not s.ready or s.trip or s.Phase~="Lobby" or s.World~=1 or s.Fragile then return end
  local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  if not root or (root.Position-counter.Position).Magnitude>order.MaxActivationDistance+1 then return end
  s.Fragile=true
  update(p,s)
  send(p,"fragile")
 end)
 order.Parent=counter
end

-- The prompt is a request. Validate the stop, time, avatar and distance
-- here, and reserve one of the seats until the trip ends or the rider leaves.
for world in R.courses do
 local destination=world%#R.courses+1
 local dock=map and map:FindFirstChild("Посадка "..world)
 if not dock then continue end
 local prompt=Instance.new("ProximityPrompt")
 prompt.Name="Board"
 prompt.ObjectText="Экспресс  •  "..R.course(destination).title
 prompt.ActionText="Сесть в поезд"
 prompt.KeyboardKeyCode=Enum.KeyCode.F
 prompt.RequiresLineOfSight=false
 prompt.MaxActivationDistance=8
 prompt.HoldDuration=.3
 prompt.Triggered:Connect(function(p)
  local s=sessions[p]
  if not s or not s.ready or s.trip or s.Phase~="Lobby" or s.World~=world then return end
  local ch=p.Character
  local root=ch and ch:FindFirstChild("HumanoidRootPart")
  local h=ch and ch:FindFirstChildOfClass("Humanoid")
  if not root or not h or h.Health<=0 or (root.Position-dock.Position).Magnitude>9 then return end
  local now=workspace:GetServerTimeNow()
  if destination>s.Cleared+1 then send(p,"locked") return end
  local stop=stations[world]
  if not stop.arrival or now<stop.arrival or (stop.departure and now>=stop.departure) then return end
  local taken={}
  for _,other in sessions do
   if other.World==world and other.SeatX then taken[other.SeatX]=true end
  end
  for _,seat in R.seats do
   if not taken[seat] then
    stop.departure=stop.departure or now+R.boarding
    s.SeatX,s.Departure=seat,stop.departure
    s.Phase="Train"
    apply(p,s)
    ride(p,s,now)
    update(p,s)
    return
   end
  end
  send(p,"full")
 end)
 prompt.Parent=dock
end

-- Anchored lift parts move on the server. All couriers see the same
-- obstacle and its painted face moves with the collision box.
local tween=game:GetService("TweenService")
local lifts=map and map:FindFirstChild("Подъёмники")
local hazards=map and map:FindFirstChild("Ловушки")
-- Contact comes from the actual body, never a trailing accessory or tool.
local function touched(hit)
 local ch=hit.Parent
 local p=ch and Players:GetPlayerFromCharacter(ch)
 local s=p and sessions[p]
 if not s or s.Phase~="Running" or s.trip or p.Character~=ch then return end
 local h=ch:FindFirstChildOfClass("Humanoid")
 if h and h.Health>0 then h.Health=0 end
end
for _,block in (hazards and hazards:GetChildren() or {}) do block.Touched:Connect(touched) end
for _,block in (lifts and lifts:GetChildren() or {}) do
 block.Touched:Connect(touched)
 local period=R.liftPeriod(block.CFrame.Position)
 if not period then continue end
 local cycle=TweenInfo.new(period/2,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true)
 tween:Create(block,cycle,{CFrame=block.CFrame*CFrame.new(0,-2.1,0),Color=Color3.fromHex("0BBB9A")}):Play()
end
