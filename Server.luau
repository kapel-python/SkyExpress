local Players=game:GetService("Players")
local Rep=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local R=require(Rep:WaitForChild("Route"))
local event=Rep:WaitForChild("Courier")
local sessions={}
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
 for _,key in {"Coins","Speed","Jump","Wins","Best","Station","Sparks","Start","Boost","EndTime","Bonus","Earned","Streak","Perfect","PB","SectionSparks"} do
  p:SetAttribute(key,s[key])
 end
 p.leaderstats["Доставки"].Value=s.Wins
 p.leaderstats["Монеты"].Value=s.Coins
end
local function apply(p,s)
 local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
 if not h then return end
 h.UseJumpPower=false
 h.JumpHeight=R.jump(s.Jump)
 h.WalkSpeed=s.EndTime>0 and 0 or R.speed(s.Speed)+(s.Boost>workspace:GetServerTimeNow() and 9 or 0)
end
local function reset(s)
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
  p:SetAttribute("Aurora",0)
  s.cooldown=workspace:GetServerTimeNow()+2
 end
end
local function move(p,s)
 clearTrip(p,s)
 local ch=p.Character
 if not ch or not ch:FindFirstChild("HumanoidRootPart") then return end
 local z=s.Station==0 and -R.start or -s.Station*R.length-3
 ch:PivotTo(CFrame.new(0,64,z))
 ch.HumanoidRootPart.AssemblyLinearVelocity=Vector3.zero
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
 local record={Coins=s.Coins,Speed=s.Speed,Jump=s.Jump,Best=s.Best,Wins=s.Wins,Stamp=DateTime.now().UnixTimestampMillis}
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
local function join(p)
 if sessions[p] then return end
 local s={Coins=0,Speed=0,Jump=0,Wins=0,Best=0,last=R.start,joined=DateTime.now().UnixTimestampMillis,id=game:GetService("HttpService"):GenerateGUID(false)}
 sessions[p]=s
 reset(s)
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
   if s.ready then move(p,s) else h.WalkSpeed=0 end
  end
 end
 p.CharacterAdded:Connect(spawn)
 if p.Character then task.spawn(spawn,p.Character) end
 local ok,data
 for attempt=1,3 do
  ok,data=pcall(function() return db:GetAsync("pilot_"..p.UserId) end)
  if ok or not db or Run:IsStudio() then break end
  task.wait(attempt*.45)
 end
 if sessions[p]~=s then return end
 if ok and type(data)=="table" then
  for _,k in {"Coins","Speed","Jump","Wins","Best"} do s[k]=data[k] or 0 end
 end
 s.persist=ok
 p:SetAttribute("NoSave",not ok)
 s.ready=true
 update(p,s)
 move(p,s)
 p:SetAttribute("Loaded",true)
end
Players.PlayerAdded:Connect(join)
for _,p in Players:GetPlayers() do task.spawn(join,p) end
Players.PlayerRemoving:Connect(function(p)
 local s=sessions[p]
 sessions[p]=nil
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
 if not s or not s.ready or os.clock()<(s.next or 0) then return end
 s.next=os.clock()+.18
 if s.trip then
  if s.trip==-1 and action=="return" then move(p,s) end
  return
 end
 if action=="Speed" or action=="Jump" then
  local cost=R.cost(s[action])
  if s[action]>=R.max then return end
  if cost>s.Coins then send(p,"need",cost-s.Coins) return end
  s.Coins-=cost
  s[action]+=1
  apply(p,s)
  update(p,s)
  send(p,"bought",action,s[action])
 elseif action=="again" and s.EndTime>0 then
  reset(s)
  move(p,s)
  update(p,s)
  send(p,"restart")
 elseif action=="return" and s.EndTime==0 then move(p,s) end
end)
local function tickPlayer(p,s,now,dt)
 local ch=p.Character
 local h=ch and ch:FindFirstChildOfClass("Humanoid")
 local root=ch and ch:FindFirstChild("HumanoidRootPart")
 if not root or not h or s.EndTime>0 then return end
 if h.Health<=0 then
  if s.trip and s.trip>0 then root.Anchored=false end
  clearTrip(p,s)
  return
 end
 local pos=root.Position
 local candy=ch:FindFirstChild(R.candy)
 if candy and candy:IsA("Tool") then
  h:UnequipTools()
  if not s.trip and now>=(s.cooldown or 0) and not root.Anchored
    and math.abs(pos.X)<39 and pos.Y>=60 and pos.Y<90 and math.abs(-pos.Z-s.last)<28 then
   s.trip=now
   root.Anchored=true
   p:SetAttribute("Aurora",now)
  end
 end
 if s.trip then
  if s.trip>0 then
   if now-s.trip>=R.swallow then
    ch:PivotTo(CFrame.new(R.islandX,64,12))
    root.AssemblyLinearVelocity=Vector3.zero
    root.Anchored=false
    s.trip=-1
    s.Boost=0
    update(p,s)
    h.WalkSpeed=16
    p:SetAttribute("Aurora",-1)
   end
  elseif pos.Y<53 or math.abs(pos.X-R.islandX)>26 or math.abs(pos.Z)>26
    or (math.abs(pos.X-R.islandX)<4 and math.abs(pos.Z+15)<2.5) then
   move(p,s)
  end
  return
 end
 local x,y,d=pos.X,pos.Y-60,-pos.Z
 if y< -8 or math.abs(x)>39 or d< -42 or d-s.last>math.max(28,dt*70+12) or d<s.Station*R.length-40 then
  move(p,s)
  send(p,"back")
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
 if math.abs(x)>16.5 or y<0 or y>22 then return end
 if s.Start==0 and d>=0 then s.Start=now update(p,s) end
 if s.Start==0 then return end
 for j,at in R.boosts do
  local lane=j%2==0 and 0 or (j==1 and 0 or (math.ceil(j/2)%2==0 and 6 or -6))
  if not s.pads[j] and near(at,lane,2.5,4.5,2.5,5.1) then
   s.pads[j]=true
   s.Boost=now+2.6
   apply(p,s)
   update(p,s)
   send(p,"boost")
  end
 end
 local base=s.Station*14
 if s.previous>0 and s.previous<#R.items and d>R.items[s.previous+1].d+4 and not s.got[s.previous+1] then
  s.Streak=0
  s.previous=0
  update(p,s)
 end
 for j=base+1,math.min(#R.items,base+14) do
  local item=R.items[j]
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
  local payout=R.reward(s.Station)
  if s.SectionSparks>=10 then
   s.Perfect+=1
   local extra=15*s.Station
   pay(s,extra)
   send(p,"clean",extra)
  end
  s.SectionSparks=0
  if s.Station==R.count then
   s.EndTime=math.max(.01,now-s.Start)
   s.Wins+=1
   s.PB=s.Best==0 or s.EndTime<s.Best
   if s.PB then s.Best=s.EndTime end
   s.Bonus=payout+math.min(300,25*s.Wins)
   pay(s,s.Bonus)
   s.Boost=0
   apply(p,s)
   if R.hats[s.Wins] then send(p,"skin",R.hats[s.Wins]) end
  else
   pay(s,payout)
   send(p,"station",s.Station,payout)
  end
  update(p,s)
 end
end
local elapsed=0
Run.Heartbeat:Connect(function(dt)
 elapsed+=dt
 if elapsed<.05 then return end
 local now=workspace:GetServerTimeNow()
 for p,s in sessions do if s.ready then tickPlayer(p,s,now,elapsed) end end
 elapsed=0
end)
