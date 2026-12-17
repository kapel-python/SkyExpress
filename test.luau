local fs=require("@lune/fs")
local luau=require("@lune/luau")
local function signal()
 local s={}
 function s:Connect(cb) self.fire=cb end
 return s
end
local R=require("./Route")
local remote={OnServerEvent=signal(),FireClient=function()end}
local rep={WaitForChild=function(_,name) return if name=="Route" then R else remote end}
local players={PlayerAdded=signal(),PlayerRemoving=signal(),GetPlayers=function()return {}end}
local run={Heartbeat=signal()}
local data={}
local db={GetAsync=function(_,k)return data[k] end,UpdateAsync=function(_,k,cb)data[k]=cb(data[k]) return data[k] end}
local services={Players=players,RunService=run,ReplicatedStorage=rep,DataStoreService={GetDataStore=function()return db end},HttpService={GenerateGUID=function() return "id" end}}
local now=100
local workspace={GetServerTimeNow=function()return now end}
local game={GetService=function(_,k)return services[k]end,BindToClose=function()end}
local mt={__newindex=function(t,k,v)rawset(t,k,v) if k=="Parent" then v[t.Name]=t end end}
local t={spawn=function(fn,...) if select("#",...)>0 then fn(...) end end,wait=function()return false end}
local source=fs.readFile("Server.luau")
local env={game=game,workspace=workspace,require=function(m)return m end,DateTime={now=function()return {UnixTimestampMillis=42}end},task=t,Instance={new=function()return setmetatable({},mt)end},Vector3={zero={}},CFrame={new=function(x,y,z)return {X=x,Y=y,Z=z}end},os={clock=function()return now end}}
luau.load(source,{environment=env})()
local h={Health=100}
local root={}
local ch={HumanoidRootPart=root,FindFirstChild=function()return root end,FindFirstChildOfClass=function()return h end,WaitForChild=function()return root end,PivotTo=function(_,cf)root.Position=cf end}
local p={UserId=1,CharacterAdded=signal(),Character=ch,SetAttribute=function(self,k,v)self[k]=v end}
players.PlayerAdded.fire(p)
local function step(x,y,d)
 now+=.25
 root.Position={X=x,Y=y+60,Z=-d}
 run.Heartbeat.fire(.25)
end
assert(h.WalkSpeed==11 and h.JumpHeight==3.6)
remote.OnServerEvent.fire(p,"Speed")
assert(p.Speed==0)
step(0,3,0)
for i=1,6 do
 for j=1,14 do
  local item=R.items[(i-1)*14+j]
  step(item.x,item.y,item.d)
  local balance=p.Coins
  step(item.x,item.y,item.d)
  assert(p.Coins==balance)
 end
 step(0,3,i*180)
 assert(p.Station==i)
 if i==1 then
  step(0,-10,182)
  assert(root.Position.Z==-183)
 end
 remote.OnServerEvent.fire(p,"Speed")
 now+=1
 remote.OnServerEvent.fire(p,"Jump")
 assert(p.Speed==i and p.Jump==i)
end
assert(p.Sparks==84 and p.Wins==1 and p.Best>0 and h.WalkSpeed==0)
now+=1
remote.OnServerEvent.fire(p,"again")
assert(p.Station==0 and p.Sparks==0 and p.EndTime==0 and h.WalkSpeed==29)
local money=p.Coins
players.PlayerRemoving.fire(p)
players.PlayerAdded.fire(p)
assert(p.Coins==money and p.Wins==1 and p.Speed==6)
print("server tests passed",money)
assert(not p.NoSave)
step(0,3,-4)
step(0,3,1)
for j=1,6 do step(0,3,j*12) end
assert(p.Streak==6 and p.Earned==55 and p.SectionSparks==6)
step(12,3,84)
step(12,3,89)
assert(p.Streak==0)
step(0,3,96)
assert(p.Streak==1)
local once=p.Earned
remote.OnServerEvent.fire(p,"return")
assert(p.Streak==0 and p.Earned==once and root.Position.Z==-R.start)
step(0,3,0)
for i=1,6 do step(0,3,i*12) end
assert(p.Earned==once and p.SectionSparks==7)
for i=7,14 do step(0,3,i*12) end
step(0,3,180)
assert(p.Perfect==1 and p.SectionSparks==0 and p.Earned+money==p.Coins)
local checkpoint=p.Coins
step(0,3,920)
assert(p.Station==1 and p.Coins==checkpoint and root.Position.Z==-183)
print("combo, clean, reset, persistence, duplicate rewards OK")

-- Rolling back the map must not drop records or levels from later routes.
players.PlayerRemoving.fire(p)
data.pilot_1={Coins=412,Speed=17,Jump=18,Wins=6,Best=31,Best1800=84.2,BestAurora=42.3}
players.PlayerAdded.fire(p)
step(0,3,0)
step(0,3,12)
players.PlayerRemoving.fire(p)
local saved=data.pilot_1
assert(saved.Best1800==84.2 and saved.BestAurora==42.3,"lost newer course records")
assert(saved.Speed==17 and saved.Jump==18 and saved.Coins>412 and saved.Best==31 and saved.Wins==6)
print("Recovery build preserves new records and upgrades")
