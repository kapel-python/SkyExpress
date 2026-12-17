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
local function run(w,h,finish,export)
 local remote={OnClientEvent=signal(),FireServer=function() end}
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
 local root={Position=r.Vector3.new(0,63,25)}
 local hum={MoveDirection=r.Vector3.new(),Move=function(self,v)self.MoveDirection=v end}
 local p={AttributeChanged=signal(),Character={FindFirstChild=function()return root end,FindFirstChildOfClass=function()return hum end},GetAttribute=function(self,k)return self[k]end,Loaded=true,PB=false}
 local top={TopbarInset=r.Rect.new(163,0,w-2,58),GetPropertyChangedSignal=function()return signal() end}
 local services={GuiService=top,ReplicatedStorage=rep,Players={LocalPlayer=p},RunService=frame,UserInputService=input,TweenService={Create=function(_,o,_,props) return {Play=function()for k,v in props do o[k]=v end end} end},Debris={AddItem=function()end}}
 local game={GetService=function(_,k)return services[k]end}
 local workspace={CurrentCamera={FieldOfView=70},GetServerTimeNow=function()return 123.45 end}
 local env={script={Parent=gui},game=game,require=function(a)return a end,workspace=workspace,Instance={new=obj},TweenInfo={new=function()return {}end},task={defer=function(f)f()end,delay=function()end},Random={new=function()return {NextNumber=function()return .5 end,NextInteger=function()return 6 end} end}}
 for _,key in {"Vector3","Color3","UDim","UDim2","Vector2","ColorSequence","ColorSequenceKeypoint","Enum","CFrame"} do env[key]=r[key] end
 luau.load(source,{environment=env})()
 calls.Express(.016)
 calls.ExpressIntro(.016)
 local byName={}
 local function walk(o)
  if o.Name then byName[o.Name]=o end
  assert(o.Text~="К станции")
  for _,node in o.children do walk(node) end
 end
 walk(gui)
 local function bounds(n)
  local node=byName[n]
  local s=node.children[1].Scale
  return node.Position.X.Offset,node.Position.Y.Offset,node.Position.X.Offset+node.Size.X.Offset*s,node.Position.Y.Offset+node.Size.Y.Offset*s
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
 check()
 top.TopbarInset=r.Rect.new(220,0,w-22,58)
 top.TopbarInset=top.TopbarInset
 gui.prop.fire()
 check()
 top.TopbarInset=r.Rect.new(163,0,w-2,58)
 gui.prop.fire()
 p.Coins=220 p.Speed=3 p.Jump=3 p.Station=2 p.Sparks=28 p.Start=97.63
 root.Position=r.Vector3.new(0,63,-369)
 p.AttributeChanged.fire()
 calls.Express(.016)
 if finish then
  p.Wins=3 p.Station=6 p.PB=true p.Bonus=465 p.Earned=2831 p.EndTime=60.33 p.Sparks=77 p.Perfect=5
  p.AttributeChanged.fire()
 else
  input.InputBegan.fire({KeyCode=r.Enum.KeyCode.R},false)
  calls.Express(.016)
  assert(gui.AutoRun and hum.MoveDirection.Z<0)
  input.InputBegan.fire({KeyCode=r.Enum.KeyCode.R},false)
  assert(not gui.AutoRun)
  local button=byName.AutoRun
  local idle=button.BackgroundColor3
  button.Activated.fire()
  assert(gui.AutoRun and button.BackgroundColor3.G>button.BackgroundColor3.R+.4)
  button.Activated.fire()
  assert(not gui.AutoRun and button.BackgroundColor3==idle)
  if w==844 then button.Activated.fire() end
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
 if export then
  fs.writeFile("preview/hud"..w..(finish and "f" or "")..".json",serde.encode("json",json(gui)))
 end
 for _,data in {{"pick",3,3,25},{"combo",6,12},{"clean",15},{"skin","Радуга"},{"need",12},{"bought","Jump",2},{"station",3,150},{"boost"},{"back"},{"restart"}} do
  remote.OnClientEvent.fire(table.unpack(data))
 end
end
for _,size in {{1280,720},{844,390},{917,413},{640,315},{667,320},{1024,461},{430,880},{768,1024},{320,480},{375,720},{320,515},{568,270},{1920,1080}} do
 for _,finish in {false,true} do run(size[1],size[2],finish,require("@lune/process").args[1]=="export") end
end
print("HUD layouts, topbar, toggles, keyboard, race + finish OK")
