local fs=require("@lune/fs")
local r=require("@lune/roblox")
local luau=require("@lune/luau")
local function signal()
 local s={}
 function s:Connect(cb) self.fire=cb return {Disconnect=function() end} end
 return s
end
local R=require("./Route")
local remote={OnClientEvent=signal()}
local rep={WaitForChild=function(_,key) return key=="Route" and R or remote end}
local run={BindToRenderStep=function(self,_,_,cb) self.guide=cb end,RenderStepped=signal(),UnbindFromRenderStep=function() end}
local cf=r.CFrame
local root={Position=r.Vector3.new(0,63,25)}
local h={FloorMaterial=r.Enum.Material.Plastic,MoveDirection=r.Vector3.new(0,0,-1)}
local ch={WaitForChild=function()return root end,FindFirstChild=function()return root end,FindFirstChildOfClass=function()return h end}
local p={GetAttribute=function(self,k)return self[k]end,GetAttributeChangedSignal=function(self) self.change=signal() return self.change end,Loaded=true,Character=ch,CharacterAdded=signal(),Name="TestPilot"}
local services={ReplicatedStorage=rep,RunService=run,Players={LocalPlayer=p},TweenService={Create=function()return {Play=function()end} end},Debris={AddItem=function()end}}
local function obj(k)
 return {Name=k,Destroy=function() end,PivotTo=function(self,c) self.pose=c end}
end
local workspace={GetServerTimeNow=function()return 100 end,WaitForChild=function()return nil end,CurrentCamera={CFrame=cf.new(0,69,43)},Gravity=160}
local gui={AutoRun=true,Destroying=signal(),GetAttribute=p.GetAttribute,SetAttribute=function(self,k,v)self[k]=v end}
local env={game={GetService=function(_,k)return services[k]end},task={spawn=function(f,...) f(...) end},script={Parent=gui},require=function(m)return m end,workspace=workspace,Instance={new=obj},TweenInfo={new=function()return {}end}}
for _,k in {"Vector3","Color3","Enum","CFrame","NumberSequence","ColorSequence"} do env[k]=r[k] end
luau.load(fs.readFile("Flight.luau"),{environment=env})()
for j,at in {0,20,48,60,90,120,240,480,1000} do
 root.Position=r.Vector3.new(0,63,-at)
 p.Wins=j-1
 p.change.fire()
 run.guide(.025)
 run.RenderStepped.fire(.04)
 for _,evt in {"pick","combo","skin","boost","station","restart"} do remote.OnClientEvent.fire(evt,j) end
end
gui.Destroying.fire()
print("Flight mock playback passed")
