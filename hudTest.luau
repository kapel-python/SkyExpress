local fs=require("@lune/fs")
local r=require("@lune/roblox")
local luau=require("@lune/luau")
local serde=require("@lune/serde")
local R=require("./Route")
local source=fs.readFile("Client.luau")
local function signal()
 local s={}
 function s:Connect(cb) self.fire=cb return {Disconnect=function() end} end
 s.Once=s.Connect
 return s
end
local function run(w,h,export)
 local requests={}
 local remote={OnClientEvent=signal(),FireServer=function(_,message) table.insert(requests,message) end}
 local rep={WaitForChild=function(_,key) return key=="Route" and R or remote end}
 local calls={}
 local frame={BindToRenderStep=function(_,key,n,cb) calls[key]=cb end}
 local input={InputBegan=signal(),KeyboardEnabled=w>1000,TouchEnabled=w<=1000}
 local meta={__newindex=function(self,k,v)
  rawset(self,k,v)
  if k=="Parent" then table.insert(v.children,self) end
 end}
 local function obj(class)
  return setmetatable({class=class,children={},GetPropertyChangedSignal=function(self) self.prop=signal() return self.prop end,MouseButton1Down=signal(),MouseButton1Up=signal(),Activated=signal(),MouseLeave=signal(),Play=function()end},meta)
 end
 local gui=obj("ScreenGui")
 gui.AbsoluteSize=r.Vector2.new(w,h)
 function gui:SetAttribute(k,v)self[k]=v end
 function gui:GetAttribute(k)return self[k]end
 local root={Position=r.Vector3.new(0,63,-R.start)}
 local hum={MoveDirection=r.Vector3.new(),Move=function()error("Movement must stay manual") end}
 local p={AttributeChanged=signal(),Character={FindFirstChild=function()return root end,FindFirstChildOfClass=function()return hum end},GetAttribute=function(self,k)return self[k]end,Loaded=false,PB=false,Phase="Lobby",loadedChanged=signal()}
 function p:GetAttributeChangedSignal(k) assert(k=="Loaded") return self.loadedChanged end
 local top={TopbarInset=r.Rect.new(163,0,w-2,58),GetPropertyChangedSignal=function()return signal() end}
 local services={Lighting={ClockTime=13.7},GuiService=top,ReplicatedStorage=rep,Players={LocalPlayer=p},RunService=frame,UserInputService=input,TweenService={Create=function(_,o,_,props) return {Play=function()for k,v in props do o[k]=v end end} end},Debris={AddItem=function()end}}
 local game={GetService=function(_,k)return services[k]end}
 local now=123.45
 local workspace={CurrentCamera={FieldOfView=70},GetServerTimeNow=function()return now end}
 local delayed={}
 local function delay(duration,cb,...)
  table.insert(delayed,{untilTime=now+duration,run=cb,args={...}})
 end
 local env={os={clock=function()return now end},script={Parent=gui},game=game,require=function(a)return a end,workspace=workspace,Instance={new=obj},TweenInfo={new=function()return {}end},task={defer=function(f)f()end,delay=delay},Random={new=function()return {NextNumber=function()return .5 end,NextInteger=function()return 6 end} end}}
 for _,key in {"Vector3","Color3","UDim","UDim2","Vector2","ColorSequence","ColorSequenceKeypoint","Enum","CFrame"} do env[key]=r[key] end
 luau.load(source,{environment=env})()
 calls.Express(.016)
 calls.ExpressIntro(.016)
 local byName={}
 local function walk(o)
  if o.Name then byName[o.Name]=o end
  assert(o.Text~="Автобег" and o.Name~="AutoRun")
  for _,node in o.children do walk(node) end
 end
 walk(gui)
 local function bounds(n)
  local node=byName[n]
  local s=node.children[1].Scale
  local a=node.AnchorPoint or r.Vector2.new()
  local l=node.Position.X.Offset+node.Position.X.Scale*w-node.Size.X.Offset*s*a.X
  local t=node.Position.Y.Offset+node.Position.Y.Scale*h-node.Size.Y.Offset*s*a.Y
  return l,t,l+node.Size.X.Offset*s,t+node.Size.Y.Offset*s
 end
 local function check()
  local left,ty,right,bt=bounds("Route")
  local a,b,c,d=bounds("Speed")
  local x,y,z,q=bounds("Jump")
  local l,t,rgt,btm=bounds("Resources")
  assert(a>=0 and z<=w and c<x and left>=0 and right<=w)
  assert(ty>=58 or left>=163)
  assert(b>=58 or a>=163)
  assert(c<=left or bt<=b)
  assert(right<=x or bt<=y)
  assert(t>d and btm<h-56)
 end
 local function color(col)
  if not col then return nil end
  return "#"..col:ToHex()
 end
 local function json(o)
  local pos=o.Position or r.UDim2.new()
  local s=o.Size or r.UDim2.new()
  local ap=o.AnchorPoint or r.Vector2.new()
  local el={key=o.Name,kind=o.class,pos={pos.X.Offset,pos.Y.Offset,pos.X.Scale,pos.Y.Scale},sz={s.X.Offset,s.Y.Offset,s.X.Scale,s.Y.Scale},text=o.Text,clr=color(o.TextColor3),bg=color(o.BackgroundColor3),bgT=o.BackgroundTransparency or 0,rot=o.Rotation or 0,font=o.TextSize,ap={ap.X,ap.Y},children={}}
  for _,node in o.children do
   if node.Visible==false then continue end
   if node.class=="UICorner" then el.rad=node.CornerRadius.Offset
   elseif node.class=="UIScale" then el.scale=node.Scale
   elseif node.class=="UIStroke" then el.out=node.Thickness el.border=color(node.Color)
   elseif node.class=="UIGradient" then el.grad={color(node.Color.Keypoints[1].Value),color(node.Color.Keypoints[#node.Color.Keypoints].Value)}
   elseif node.class=="TextLabel" or node.class=="TextButton" or node.class=="Frame" then table.insert(el.children,json(node)) end
  end
  return el
 end
 local function save(suffix)
  if export then fs.writeFile("preview/hud"..w..suffix..".json",serde.encode("json",json(gui))) end
 end
 local function key(name,used) input.InputBegan.fire({KeyCode=r.Enum.KeyCode[name]},used) end
 local function paint()
  for i=#delayed,1,-1 do
   local call=delayed[i]
   if call.untilTime<=now then
    table.remove(delayed,i)
    call.run(table.unpack(call.args))
   end
  end
  p.AttributeChanged.fire()
  calls.Express(.016)
 end
 local function layout()
  check()
  local active={}
  for _,n in {"Route","Resources","Speed","Jump","Itinerary","Fragile","Home","Leave","Signal","Finish"} do
   if not byName[n].Visible then continue end
   local l,t,x,b=bounds(n)
   assert(l>=0 and t>=0 and x<=w and b<=h,n.." offscreen")
   if n=="Itinerary" and (p.Phase=="Running" or p.Phase=="Countdown") then
    assert(not byName.Mission.Visible and byName.Mission.Text=="" and b-t<=35)
    if (p.Cleared or 0)>=#R.courses then
     assert(b<=h-84,"HUD overlaps backpack")
    elseif w>=568 and w>h then
     assert(math.abs(b-h+12)<.01,"stage card too high")
    end
   elseif n=="Itinerary" then
    local inset=p.Phase=="Lobby" and (p.Cleared or 0)<#R.courses and 12 or 84
    assert(b<=h-inset+.01 and byName.Mission.Visible,"lobby or train card")
   end
   if input.TouchEnabled and (n=="Itinerary") then
    local margin=math.min(w,h)>500 and 170 or 100
    assert(b<=h-margin or l>=margin and x<=w-margin,"HUD touches mobile controls")
   end
   for _,other in active do
    local left,topY,right,bottom=bounds(other)
    assert(l>=right or x<=left or t>=bottom or b<=topY,n.." overlaps "..other.." at "..w.."x"..h.." "..p.Phase)
   end
   table.insert(active,n)
  end
 end
 assert(not byName.Dispatch and not byName.Leave.Visible)
 key("E")
 key("Z")
 assert(#requests==0)
 p.Loaded=true
 p.loadedChanged.fire()
 paint()
 calls.ExpressIntro(.016)
 for _,inset in {r.Rect.new(220,0,w-22,58),r.Rect.new(163,0,w-2,58)} do
  top.TopbarInset=inset
  gui.prop.fire()
  layout()
 end
 assert(not byName.Dispatch and not byName.Leave.Visible and not byName.Finish.Visible)
 assert(not byName.Signal.Visible and not byName.Fragile.Visible)
 save("l")
 key("E",true)
 key("One") -- inventory shortcut must not also buy an upgrade
 key("R")
 calls.Express(.016)
 assert(#requests==0 and hum.MoveDirection.Magnitude==0 and not hum.Jump)
 key("Z")
 key("X")
 assert(requests[1]=="Speed" and requests[2]=="Jump")
 p.Fragile=true
 remote.OnClientEvent.fire("fragile")
 paint()
 assert(byName.Fragile.Visible)
 layout()
 assert(not byName.Start and not byName.Dispatch)
 key("E")
 assert(requests[3]=="start")
 p.Phase="Countdown"
 p.Start=now+3
 root.Position=r.Vector3.new(0,63,12)
 remote.OnClientEvent.fire("face")
 for n=3,1,-1 do
  paint()
  assert(byName.Signal.Visible and byName.Count.Text==tostring(n))
  assert(not byName.Dispatch and not byName.Leave.Visible)
  assert(byName.Timer.Text=="00:00.00")
  layout()
  now+=1
 end
 key("Z") key("Q") key("Q") key("E")
 assert(#requests==3)
 p.Phase="Running"
 paint()
 remote.OnClientEvent.fire("go")
 assert(byName.Signal.Visible and byName.Count.Text=="Вперёд!")
 layout()
 now+=25.82
 p.Coins=220 p.Speed=3 p.Jump=3 p.Station=2 p.Sparks=28
 root.Position=r.Vector3.new(0,63,-369)
 paint()
 assert(not byName.Signal.Visible and byName.Leave.Visible)
 assert(byName.Timer.Text=="00:25.82" and byName.Destination.Text:find(R.names[4],1,true))
 assert(hum.MoveDirection.Magnitude==0 and not hum.Jump)
 layout()
 save("")
 p.Station=6 p.SectionSparks=9
 paint()
 assert(byName.Destination.Text=="Сосны   •   9/10 искр")
 layout()
 p.Cleared=5
 paint()
 layout()
 p.Cleared=0 p.Station=2 p.SectionSparks=0
 paint()
 p.Fragile=false
 paint()
 remote.OnClientEvent.fire("broken")
 assert(not byName.Fragile.Visible)
 key("Q")
 now+=3.1
 paint()
 key("Q")
 assert(#requests==3)
 key("Q")
 assert(requests[4]=="lobby")
 byName.LeaveButton.Activated.fire()
 assert(#requests==4)
 byName.LeaveButton.Activated.fire()
 assert(requests[5]=="lobby")
 for _,data in {{"pick",3,3,25},{"combo",6,12},{"clean",15},{"skin","Радуга"},{"need",12},{"bought","Jump",2},{"station",3,150},{"boost"},{"back"}} do
  remote.OnClientEvent.fire(table.unpack(data))
 end
 remote.OnClientEvent.fire("pick",4,2,0)
 local clicks=0
 for _,o in gui.children do
  if o.Name=="CoinClick" then
   clicks+=1
   assert(o.Volume==0 and o.children[1].HighGain<0)
  end
 end
 assert(clicks==1,"overlapping pickup sounds")
 p.Phase="Finished" p.AdvanceAt=now+R.resultsTime
 p.Fragile=true p.Wins=3 p.Station=R.count p.PB=true p.Bonus=R.fragileBonus+465 p.Earned=5031 p.EndTime=89.33 p.Sparks=107 p.Perfect=5
 paint()
 assert(byName.Finish.Visible and not byName.Dispatch and not byName.Leave.Visible)
 assert(string.find(byName.Bonus.Text,tostring(R.fragileBonus)))
 layout()
 assert(byName.ContinueText.Text:find("4 с"))
 now+=1
 paint()
 assert(byName.ContinueText.Text:find("3 с"))
 p.AdvanceAt=nil
 save("f")
 if input.TouchEnabled then byName.FinishButton.Activated.fire() else key("E") end
 assert(requests[6]=="again")
 p.Phase="Lobby" p.Best=p.EndTime p.Fragile=false p.Station=0 p.Start=0 p.EndTime=0
 remote.OnClientEvent.fire("restart")
 paint()
 assert(not byName.Finish.Visible and not byName.Dispatch and not byName.Fragile.Visible)
 assert(string.find(byName.Record.Text,"01:29.33",1,true))
 remote.OnClientEvent.fire("depot")
 key("E")
 assert(requests[7]=="start")
 p.World=1
 root.Position=r.Vector3.new(0,63,122)
 paint()
 assert(byName.Mission.Text:find("Сначала"))
 remote.OnClientEvent.fire("locked")
 assert(not byName.Home.Visible)
 byName.ReturnHome.Activated.fire()
 assert(#requests==7)
 for world,course in R.courses do
  local id=if world==4 then 2 else world%#R.courses+1
  local target=R.course(id)
  now+=12
  p.TrainArrival=now+R.approach
  p.World=world p.Cleared=world p.Phase="Lobby"
  root.Position=r.Vector3.new(course.origin,63,122)
  paint()
  assert(byName.WorldName.Text:find(course.title,1,true))
  assert(byName.Destination.Text:find(course.title,1,true))
  assert(byName.Mission.Text=="Поезд прибывает")
  now+=R.approach+.1
  paint()
  assert(byName.Mission.Text:find("Удерживай"))
  p.ChoosingRoute=true
  paint()
  assert(byName.Routes.Visible)
  local before=#requests
  byName["Station"..world].Activated.fire()
  if world==1 then byName.Station5.Activated.fire() end
  assert(#requests==before)
  byName["Station"..id].Activated.fire()
  assert(table.remove(requests)=="travel")
  p.ChoosingRoute=nil
  paint()
  assert(not byName.Routes.Visible)
  root.Position=r.Vector3.new(course.origin,63,75)
  calls.Express(.016)
  assert(byName.Mission.Text:find("Выбери станцию",1,true))
  p.TrainTarget=id
  p.Phase="Train"
  p.Departure=now+R.boarding
  root.Anchored=true
  paint()
  layout()
  assert(not byName.Dispatch and not byName.Clouds.Visible and not byName.Home.Visible)
  key("E") key("Q") key("Z")
  assert(#requests==7+world-1)
  now=p.Departure+R.travel/2
  paint()
  assert(byName.Clouds.Visible and byName.Clouds.BackgroundTransparency<.01)
  assert(math.abs(root.CFrame.Position.X-(course.origin+target.origin)/2)<.01)
  now=p.Departure+R.travel
  p.World=id p.Phase="Lobby" p.Station=0
  root.Anchored=false
  root.Position=r.Vector3.new(target.origin,63,75)
  paint()
  layout()
  assert(not byName.Clouds.Visible)
  if id==#R.courses then assert(services.Lighting.ClockTime==18.95) end
  assert(byName.Home.Visible==(id>1))
  if id>1 then
   assert(byName.Destination.Text:find("стрелки") and not byName.Mission.Text:find("навык"))
   p.CandyTrip=-1
   paint()
   key("E") key("Z") key("X")
   byName.ReturnHome.Activated.fire()
   assert(not byName.Home.Visible and #requests==7+world-1)
   p.CandyTrip=0
   paint()
   byName.ReturnHome.Activated.fire()
   assert(requests[#requests]=="home")
  end
  p.Speed=0 p.Jump=0
  p.Phase="Running" p.Station=4 p.Start=now
  paint()
  assert(byName.Destination.Text:find(target.names[6],1,true))
  layout()
  p.Phase="Finished" p.Sparks=70 p.Station=target.count p.EndTime=40
  paint()
  layout()
  assert(byName.Finish.Visible and not byName.Prize.Visible)
  p.Cleared=math.max(p.Cleared,id)
  paint()
  assert(byName.Prize.Visible==(id==#R.courses))
  if byName.Prize.Visible then
   assert(byName.Unlock.Text:find(R.candy,1,true) and byName.Prize.Rotation==-30)
  else
   assert(byName.Unlock.Text:find(R.course(id%#R.courses+1).title,1,true))
  end
 end
end
for _,size in {{2048,921},{1280,720},{844,390},{917,413},{640,315},{667,320},{1024,461},{430,880},{768,1024},{320,480},{375,720},{320,515},{568,270},{480,640},{540,865},{1920,1080}} do
 run(size[1],size[2],require("@lune/process").args[1]=="export")
end
print("HUD layouts, keyboard, touch, lobby, countdown, manual race, fragile cargo, 5 train legs, home, prize, finish + replay OK")
