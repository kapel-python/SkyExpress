local Players=game:GetService("Players")
local Rep=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local Input=game:GetService("UserInputService")
local Debris=game:GetService("Debris")
local p=Players.LocalPlayer
local R=require(Rep:WaitForChild("Route"))
local net=Rep:WaitForChild("Courier")
local gui=script.Parent
local C=Color3.fromHex
local V=Vector3.new
local U=UDim2.fromOffset
local A=Vector2.new
local total=R.length*R.count
local ink,blue,white,gold,mint,pink=C("202052"),C("39438D"),C("FFFFFF"),C("FFDE41"),C("52F6CD"),C("FF88CB")
local sky,orange,ice=C("65DFFF"),C("FF9124"),C("DCF3FF")
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false) end)

local function attr(k) return p:GetAttribute(k) or 0 end
local function new(kind,parent,t)
 local o=Instance.new(kind)
 for k,v in t do o[k]=v end
 o.Parent=parent
 return o
end
local function tween(o,time,props,style)
 local t=Tween:Create(o,TweenInfo.new(time,style or Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props)
 t:Play()
 return t
end
local function rect(parent,x,y,w,h,color,r,angle,kind)
 local o=new(kind or "Frame",parent,{Position=U(x,y),Size=U(w,h),BackgroundColor3=color or white,
  BackgroundTransparency=color and 0 or 1,BorderSizePixel=0,Rotation=angle or 0})
 if r then new("UICorner",o,{CornerRadius=UDim.new(0,r)}) end
 return o
end
local function outline(o,n,color)
 return new("UIStroke",o,{Thickness=n,Color=color or ink,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local function shade(o,a,b,angle)
 o.BackgroundColor3=white
 return new("UIGradient",o,{Color=ColorSequence.new(a,b),Rotation=angle or 90})
end
local function label(parent,x,y,w,h,text,color,size,left)
 local t=new("TextLabel",parent,{Position=U(x,y),Size=U(w,h),Text=text,TextColor3=color,
  BackgroundTransparency=1,Font=Enum.Font.GothamBlack,TextSize=size,TextScaled=true,
  TextXAlignment=left and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center})
 new("UITextSizeConstraint",t,{MaxTextSize=size,MinTextSize=7})
 return t
end
local function layer(name,w,h)
 local o=rect(gui,0,0,w,h)
 o.Name=name
 local s=new("UIScale",o,{})
 return o,s
end
local function pop(o,amount)
 o.Scale=amount or .85
 tween(o,.32,{Scale=1},Enum.EasingStyle.Back)
end
-- Raised faces use a separate base so the shadow stays put on touch.
local function tile(parent,x,y,w,h,a,b,active)
 local shell=rect(parent,x,y,w,h)
 local base=rect(shell,0,4,w,h,ink,18)
 outline(base,3)
 local o=rect(shell,0,0,w,h,a,17,0,active and "TextButton" or "Frame")
 shade(o,a,b)
 outline(o,3)
 local glint=rect(o,14,4,math.min(35,w*.24),3,white,3)
 glint.BackgroundTransparency=.45
 if active then
  o.Text=""
  o.AutoButtonColor=false
  local function up() tween(o,.11,{Position=U(0,0)}) end
  o.MouseButton1Down:Connect(function() tween(o,.07,{Position=U(0,4)}) end)
  o.MouseButton1Up:Connect(up)
  o.MouseLeave:Connect(up)
  o.Activated:Connect(up)
 end
 return o
end
local function gem(parent,x,y,s,coin)
 local o=rect(parent,x,y,32,32)
 new("UIScale",o,{Scale=s})
 if coin then
  outline(rect(o,0,0,32,32,orange,20),2)
  local disk=rect(o,1,0,30,28,gold,20)
  shade(disk,C("FFFBB4"),gold)
  outline(rect(o,5,4,22,20,gold,16),1.6,C("F19B19"))
  rect(o,11,9,10,10,C("EF8E15"),2,45)
  rect(o,6,3,9,3,white,2,-25)
 else
  local d=rect(o,4,4,24,24,orange,5,45)
  outline(d,2)
  shade(d,C("FFF586"),orange,15)
  rect(o,10,10,12,12,white,2,45)
  rect(o,0,1,5,5,white,1,45)
 end
 return o
end
local function chevrons(parent,x,y,angle)
 local o=rect(parent,x,y,30,30,nil,nil,angle)
 for i=0,1 do
  rect(o,1+i*12,7,18,6,ink,4,45)
  rect(o,1+i*12,16,18,6,ink,4,-45)
 end
end
local function chick(parent,x,y,scale)
 local o=rect(parent,x,y,48,44)
 new("UIScale",o,{Scale=scale})
 for _,side in {-1,1} do outline(rect(o,16+side*18,23,16,11,white,8,side*-32),2) end
 local head=rect(o,5,5,38,36,gold,20)
 shade(head,C("FFF691"),C("FFBC27"))
 outline(head,2.4)
 for _,side in {-1,1} do
  rect(o,22+side*8,19,4,7,ink,3)
  rect(o,20+side*12,27,8,4,C("FF8872"),3)
 end
 outline(rect(o,18,26,12,7,orange,4),1.5,C("CB6615"))
 local cap=rect(o,6,0,33,14,sky,9,-7)
 outline(cap,2)
 local dye=shade(cap,sky,C("3286FF"),30)
 outline(rect(o,9,10,35,5,ice,3,-4),1.8)
 rect(o,18,3,6,6,white,2,45)
 return function(wins)
  if wins>=5 then dye.Color=ColorSequence.new({
   ColorSequenceKeypoint.new(0,pink),ColorSequenceKeypoint.new(.35,gold),
   ColorSequenceKeypoint.new(.67,mint),ColorSequenceKeypoint.new(1,C("9169FF"))})
  elseif wins>=3 then dye.Color=ColorSequence.new(C("E7A8FF"),C("753CFC"))
  elseif wins>=1 then dye.Color=ColorSequence.new(C("FF92A1"),C("FF354E"))
  else dye.Color=ColorSequence.new(sky,C("3286FF")) end
 end
end

-- Layout uses the device safe area, with the upper left reserved for Roblox menus.
local GuiService=game:GetService("GuiService")
gui.ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets
gui.SafeAreaCompatibility=Enum.SafeAreaCompatibility.None
local navy=C("182742")
local function panel(parent,w,h,r)
 local o=rect(parent,0,0,w,h,navy,r)
 o.BackgroundTransparency=.11
 return o
end
local function press(button)
 button.Text=""
 button.AutoButtonColor=false
 local scaler=new("UIScale",button,{})
 button.AnchorPoint=A(.5,.5)
 button.Position=U(button.Size.X.Offset*.5,button.Size.Y.Offset*.5)
 local function restore() tween(scaler,.11,{Scale=1}) end
 button.MouseButton1Down:Connect(function() tween(scaler,.08,{Scale=.96}) end)
 button.MouseButton1Up:Connect(restore)
 button.MouseLeave:Connect(restore)
 button.Activated:Connect(restore)
end
local info,infoScale=layer("Resources",103,68)
local sparksBox=panel(info,103,31,14)
gem(sparksBox,8,6,.60,false)
local sparksText=label(sparksBox,30,1,65,29,"0/5",white,16)
local bank=panel(info,103,31,14)
bank.Position=U(0,37)
gem(bank,8,5,.64,true)
local wallet=label(bank,30,1,65,29,"0",gold,17)
local toast=rect(info,0,75,136,24,navy,11)
toast.BackgroundTransparency=.12
toast.Visible=false
local toastText=label(toast,5,1,126,22,"",white,13)
local serial=0
local function notice(text,color)
 serial+=1
 local n=serial
 toastText.Text=text
 toastText.TextColor3=color or white
 toast.Visible=true
 task.delay(1.45,function()
  if serial==n then toast.Visible=false end
 end)
end
local upgrades={}
for i,k in {"Speed","Jump"} do
 local holder,scale=layer(k,118,44)
 local b=rect(holder,0,0,118,44,i==1 and C("8AF2D1") or C("FFC1E0"),13,0,"TextButton")
 press(b)
 outline(b,1.5,navy)
 label(b,5,2,108,20,i==1 and "Скорость" or "Прыжок",navy,15)
 local val=label(b,6,22,47,19,"Ур. 0",navy,12)
 local chip=rect(b,54,22,57,18,navy,9)
 gem(chip,5,2,.42,true)
 local cost=label(chip,20,0,33,18,"20",white,13)
 upgrades[k]={panel=holder,s=scale,sub=val,cost=cost,chip=chip}
 b.Activated:Connect(function() net:FireServer(k) end)
end

local map,ms=layer("Route",186,36)
local track=panel(map,186,36,12)
local sector=label(track,6,2,37,19,"1/6",mint,13)
local dist=label(track,44,2,59,19,"0 м",white,13)
local timer=label(track,103,2,77,19,"00:00.00",white,13)
local bar=rect(track,12,25,162,4,C("617189"),2)
local fill=rect(bar,0,0,0,4,mint,2)
local dots={}
for j=1,R.count do dots[j]=rect(bar,162*j/R.count-2,-.5,5,5,white,3) end
local marker=rect(bar,-4,-2,8,8,gold,5)
local bottom,bs=layer("Controls",132,42)
bottom.AnchorPoint=A(.5,1)
bottom.Position=UDim2.new(.5,0,1,-78)
local inactive,active=C("E0E5EA"),C("49ED86")
local autoBtn=rect(bottom,0,0,132,42,inactive,18,0,"TextButton")
autoBtn.Name="AutoRun"
press(autoBtn)
local border=outline(autoBtn,1.7,C("546477"))
local autoText=label(autoBtn,4,0,124,42,"Автобег",navy,17)
local saveInfo=label(bottom,-54,-21,240,18,"Прогресс не сохраняется",white,13)
new("UIStroke",saveInfo,{Thickness=1.5,Color=ink})
local intro
local auto=false
local function setAuto(on)
 auto=on
 gui:SetAttribute("AutoRun",on)
 autoBtn.BackgroundColor3=on and active or inactive
 border.Color=on and C("099049") or C("546477")
 border.Thickness=on and 2.5 or 1.7
 autoText.Text=on and "✓ Автобег" or "Автобег"
 autoText.TextColor3=on and C("054C2E") or navy
end
setAuto(false)
local function toggle()
 if attr("EndTime")==0 and attr("Aurora")==0 then setAuto(not auto) end
end
autoBtn.Activated:Connect(toggle)
Input.InputBegan:Connect(function(key,used)
 if intro and (key.UserInputType==Enum.UserInputType.MouseButton2 or key.UserInputType==Enum.UserInputType.Touch) then intro.moving=true end
 if used or attr("EndTime")~=0 then return end
 if key.KeyCode==Enum.KeyCode.R then toggle()
 elseif key.KeyCode==Enum.KeyCode.Z then net:FireServer("Speed")
 elseif key.KeyCode==Enum.KeyCode.X then net:FireServer("Jump") end
end)

local shadeBG=rect(gui,0,0,0,0,ink)
shadeBG.Size=UDim2.fromScale(1,1)
shadeBG.BackgroundTransparency=.38
shadeBG.Visible=false
shadeBG.ZIndex=4
local results,rs=layer("Finish",424,362)
results.ZIndex=6
results.AnchorPoint=A(.5,.5)
results.Position=UDim2.fromScale(.5,.5)
results.Visible=false
local card=tile(results,0,0,424,362,white,C("CEEFFF"))
local banner=rect(card,14,14,396,54,gold,16)
outline(banner,3)
shade(banner,C("FFF588"),C("FFBA31"))
label(banner,40,1,316,52,"МАЯК ЗАЖЖЁН!",ink,30)
gem(banner,9,12,.9,false)
gem(banner,358,12,.9,false)
local summary=label(card,12,72,400,25,"",blue,16)
local finalTime=label(card,10,96,404,53,"",ink,48)
local personal=label(card,10,149,404,24,"",blue,17)
local reward=rect(card,20,185,384,57,ink,16)
gem(reward,18,9,1.2,true)
local earnings=label(reward,61,2,310,30,"",gold,22)
local bonus=label(reward,61,31,310,20,"",white,14)
local capResult=chick(card,24,249,1)
local unlock=label(card,78,250,326,42,"",ink,17)
local retry=tile(card,20,300,384,44,C("9AFFDB"),C("16E49C"),true)
label(retry,9,1,341,42,"Следующая доставка",ink,21)
chevrons(retry,339,7,0)
retry.Activated:Connect(function() net:FireServer("again") end)

local compactStart=false
local function resize()
 local w,h=gui.AbsoluteSize.X,gui.AbsoluteSize.Y
 if w<1 or h<1 then return end
 local topLeft,topRight,topHeight=168,w-12,58
 if GuiService then
  local bounds=GuiService.TopbarInset
  if bounds.Width>0 then
   topLeft=math.max(topLeft,bounds.Min.X+10)
   topRight=math.min(topRight,bounds.Max.X-10)
   topHeight=math.max(topHeight,bounds.Max.Y)
  end
 end
 local available=topRight-topLeft
 local stacked=available<359
 local portrait=h>w
 compactStart=portrait or h<490
 local s=math.min(1.06,math.max(.6,(w-28)/440))
 local y=8
 if stacked then
  -- In portrait put the thin race strip in free top-bar space when possible.
  s=math.max(.58,math.min(1,(w-24)/248))
  local fits=available>=144
  ms.Scale=if fits then math.min(1,available/186) else math.min(1,(w-16)/186)
  map.Position=if fits then U(topRight-186*ms.Scale,10) else U((w-186*ms.Scale)/2,topHeight+3)
  y=topHeight+(fits and 3 or 46)
  upgrades.Speed.panel.Position=U(w/2-124*s,y)
  upgrades.Jump.panel.Position=U(w/2+6*s,y)
 else
  s=math.min(s,available/440)
  local left=math.clamp((w-440*s)*.5,topLeft,math.max(topLeft,topRight-440*s))
  ms.Scale=s
  map.Position=U(left+127*s,y+4*s)
  upgrades.Speed.panel.Position=U(left,y)
  upgrades.Jump.panel.Position=U(left+322*s,y)
 end
 for _,u in upgrades do u.s.Scale=s end
 infoScale.Scale=math.clamp(math.min(h/435,w/700),.82,1.04)
 info.Position=U(11,math.max(topHeight+7,y+44*s+11,math.min(150,h*.21)))
 bs.Scale=math.clamp(math.min(w/440,h/420),.86,1.04)
 rs.Scale=math.min(1.18,(w-26)/424,math.max(.1,(h-30)/362))
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
if GuiService then GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(resize) end
resize()
local function sound(rate)
 local s=new("Sound",gui,{SoundId="rbxasset://sounds/electronicpingshort.wav",Volume=.23,PlaybackSpeed=rate})
 s:Play()
 Debris:AddItem(s,3)
end
local function clock(t)
 local c=math.max(0,math.round(t*100))
 return string.format("%02d:%02d.%02d",math.floor(c/6000),math.floor(c/100)%60,c%100)
end

local rand=Random.new()
local function celebrate()
 results.Position=UDim2.fromScale(.5,.62)
 tween(results,.41,{Position=UDim2.fromScale(.5,.5)},Enum.EasingStyle.Back)
 local colors={gold,pink,sky,mint,white,orange}
 for j=1,46 do
  local flake=rect(shadeBG,0,0,rand:NextInteger(5,11),rand:NextInteger(9,17),colors[j%6+1],2,j*19)
  local x=rand:NextNumber()
  flake.Position=UDim2.fromScale(x,-rand:NextNumber(0,.8))
  local duration=rand:NextNumber(1.7,3.8)
  tween(flake,duration,{Position=UDim2.fromScale(x+rand:NextNumber(-.16,.16),1.2),Rotation=j*19+640},Enum.EasingStyle.Linear)
  Debris:AddItem(flake,duration+.1)
 end
 for i,rate in {1,1.26,1.5,2} do task.delay((i-1)*.12,sound,rate) end
end
local function bounce(o)
 local s=new("UIScale",o,{})
 o.AnchorPoint=A(.5,.5)
 o.Position+=U(o.Size.X.Offset/2,o.Size.Y.Offset/2)
 return function() pop(s,1.16) end
end
local bumpWallet=bounce(wallet)
local bumpSpark=bounce(sparksText)
for _,u in upgrades do u.bump=bounce(u.chip) end
local function moneyText(n)
 local tens=n%100
 if tens>=11 and tens<=14 then return n.." монет" end
 if n%10==1 then return n.." монета" end
 if n%10>=2 and n%10<=4 then return n.." монеты" end
 return n.." монет"
end
local function refresh()
 local money,wins=attr("Coins"),attr("Wins")
 wallet.Text=tostring(money)
 for k,u in upgrades do
  local n=attr(k)
  local max=n>=R.max
  local cost=R.cost(n)
  local available=not max and money>=cost
  if available and u.ready==false then u.bump() end
  u.ready=available
  u.sub.Text="Ур. "..n
  u.cost.Text=max and "Макс" or tostring(cost)
  u.cost.TextColor3=if max then mint elseif available then gold else ice
 end
 local i=attr("Station")
 sector.Text=math.min(i+1,R.count).."/"..R.count
 for j,dot in dots do dot.BackgroundColor3=j<=i and mint or white end
 local sparks=attr("Sparks")
 local goal=sparks<5 and 5 or sparks<25 and 25 or sparks<50 and 50 or #R.items
 sparksText.Text=sparks.."/"..goal
 saveInfo.Visible=p:GetAttribute("NoSave")==true
 local finished=attr("EndTime")>0

 local justFinished=finished and not results.Visible
 for _,o in {info,upgrades.Speed.panel,upgrades.Jump.panel,map,bottom} do o.Visible=not finished end
 results.Visible=finished
 shadeBG.Visible=finished
 if finished then
  if justFinished then setAuto(false) celebrate() end
  summary.Text="Рейс №"..wins.."    •    Искры "..sparks.."/"..#R.items.."    •    Этапы с бонусом "..attr("Perfect").."/"..R.count
  finalTime.Text=clock(attr("EndTime"))
  personal.Text=attr("PB")==true and "Новый личный рекорд!" or "Личный рекорд    "..clock(attr("Best"))
  earnings.Text="За рейс  +"..moneyText(attr("Earned"))
  bonus.Text="В том числе за финиш  +"..attr("Bonus")
  capResult(wins)
  local hat=R.hats[wins]
  if hat then unlock.Text="Новая кепка Пика «"..hat.."»!"
  elseif wins<5 then unlock.Text="Кепка Пика «"..R.hats[wins<3 and 3 or 5].."» за "..(wins<3 and "3 доставки" or "5 доставок")
  else unlock.Text="У Пика вся коллекция кепок!" end
 end
end
-- Batch the per-attribute changes from each server award into one paint.
local queued=false
p.AttributeChanged:Connect(function()
 if queued then return end
 queued=true
 task.defer(function() queued=false refresh() end)
end)
refresh()
local function face()
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 local cam=workspace.CurrentCamera
 if root and cam then
  local at=root.Position
  if attr("Start")==0 and attr("Station")==0 and not auto then
   intro={start=os.clock(),blend=0}
  else
   intro=nil
  end
  cam.CFrame=CFrame.lookAt(at+V(0,5.5,11),at+V(0,1.5,-4))
 end
end
-- Slide down to the normal player camera when leaving the depot.
-- Default camera remains active, so reorientation works immediately in a race.
Run:BindToRenderStep("ExpressIntro",Enum.RenderPriority.Camera.Value+1,function(dt)
 if attr("Aurora")~=0 then intro=nil return end
 if not intro then return end
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 local cam=workspace.CurrentCamera
 if not root or not cam or attr("EndTime")>0 then intro=nil return end
 local pos=root.Position
 if pos.Z<0 or pos.Z>36 then intro=nil return end
 if auto or os.clock()-intro.start>8 or math.abs(pos.Z+R.start)>.6 or math.abs(pos.X)>.6 then intro.moving=true end
 if intro.moving then intro.blend=math.min(1,intro.blend+dt*2) end
 local t=intro.blend
 local t2=t*t*(3-2*t)
 local high=compactStart and 5.85 or 5.6
 local start=CFrame.lookAt(pos+V(0,6,18),pos+V(0,high,0))
 local target=CFrame.lookAt(pos+V(0,4.6,12),pos+V(0,1.5,0))
 cam.CFrame=start:Lerp(target,t2)
 if t>=1 then intro=nil end
end)
net.OnClientEvent:Connect(function(kind,a,b,c)
 if kind=="face" then task.defer(face)
 elseif kind=="pick" then
  sound(1.25+(a%6)*.1)
  bumpWallet()
  bumpSpark()
  if c>0 then notice("Искры  +"..c,gold) end
 elseif kind=="combo" then notice(a.." подряд  +"..b,mint)
 elseif kind=="clean" then notice("10 искр  +"..a,gold)
 elseif kind=="need" then notice("Нужно ещё "..a,C("FFCAD4"))
 elseif kind=="bought" then
  sound(1.85)
  upgrades[a].bump()
 elseif kind=="station" then
  bumpWallet()
  notice("Этап "..a.."  +"..b,gold)
 elseif kind=="restart" then
  toast.Visible=false
 end
end)
if p:GetAttribute("Loaded") then face() else p:GetAttributeChangedSignal("Loaded"):Once(face) end
Run:BindToRenderStep("Express",Enum.RenderPriority.Input.Value+2,function(dt)
 local ch=p.Character
 local h=ch and ch:FindFirstChildOfClass("Humanoid")
 local root=ch and ch:FindFirstChild("HumanoidRootPart")
 if not h or not root then return end
 local now=workspace:GetServerTimeNow()
 if attr("Aurora")~=0 then
  if auto then setAuto(false) end
  return
 end
 local d=math.clamp(-root.Position.Z,0,total)
 if auto and attr("EndTime")==0 then
  h:Move(V(math.clamp(h.MoveDirection.X+(gui:GetAttribute("AssistX") or 0),-1,1),0,-1).Unit,false)
 end
 local boost=attr("Boost")>now
 local cam=workspace.CurrentCamera
 if cam then cam.FieldOfView+=(70+(boost and 10 or 0)+attr("Speed")*.45-cam.FieldOfView)*math.min(1,dt*6) end
 if results.Visible then return end
 local advance=162*d/total
 fill.Size=U(advance,4)
 marker.Position=U(advance-4,-2)
 marker.BackgroundColor3=boost and mint or gold
 dist.Text=math.floor(d).." м"
 dist.TextColor3=boost and gold or mint
 local start=attr("Start")
 timer.Text=clock(start>0 and now-start or 0)
end)
