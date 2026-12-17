local r=require("@lune/roblox")
local fs=require("@lune/fs")
local game=r.deserializePlace(fs.readFile("SkyExpress.rbxl"))
local w=game:GetService("Workspace")
print(w.Gravity,w.StreamingEnabled)
for _,o in game:GetDescendants() do
 if o:IsA("LuaSourceContainer") then print(o:GetFullName(),#o.Source) end
 if o:IsA("SpawnLocation") then print(o.CFrame,o.Neutral) end
end
print(w:GetChildren()[1]:GetChildren()[1].Size)
local R=require("./Route")
local coins=0
for i=1,6 do
 local gap=if i>=3 then (i-2)*3+2 else 0
 local level=i-1
 local v=R.speed(level)
 local h=R.jump(level)
 print(i,"traverse",v*2*math.sqrt(2*h/160),"gap",gap,"jump height",h,"barrier",i*.8+.6)
 coins+=R.reward(i)+11*(i+2)
 if i==1 then coins+=25 end
 coins-=R.cost(level)*2
 print("remaining",coins)
 assert(coins>=0)
end
local sources={Aurora="Aurora",Route="Route",Dispatch="Server",Cockpit="Client",Flight="Flight"}
local scripts,spawn,rotors,hurdles,bridges=0,0,0,0,0
for _,o in game:GetDescendants() do
 if o:IsA("LuaSourceContainer") then
  assert(o.Source==fs.readFile(sources[o.Name]..".luau"))
  assert(not string.find(o.Source,"x%-api%-key"))
  scripts+=1
 end
 if o:IsA("BasePart") then
  assert(o.Anchored)
  if o:IsA("SpawnLocation") then
   assert(o.CFrame.Position.Z==-R.start)
   spawn+=1
  end
  if o.Name=="Груз" and o.CanCollide then hurdles+=1 end
  if o.Name=="Обход" and o.CanCollide then bridges+=1 end
 end
 if o:IsA("Model") and o.Parent.Name=="Винты" then
  assert(o.PrimaryPart)
  rotors+=1
 end
end
print(scripts,spawn,rotors,hurdles,bridges)
local candy=game:GetService("StarterPack"):FindFirstChild(R.candy)
assert(candy and candy:IsA("Tool") and not candy.RequiresHandle and not candy.CanBeDropped)
assert(scripts==5 and spawn==1 and rotors==4 and hurdles==10 and bridges==8)
