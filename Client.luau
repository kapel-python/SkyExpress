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
local course=R
local lighting=game:GetService("Lighting")
local ink,blue,white,gold,mint,pink=C("202052"),C("39438D"),C("FFFFFF"),C("FFDE41"),C("52F6CD"),C("FF88CB")
local sky,orange,ice=C("65DFFF"),C("FF9124"),C("DCF3FF")
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false) end)

local function attr(k) return p:GetAttribute(k) or 0 end
local function worldIndex() return math.clamp(attr("World"),1,#R.courses) end
local function nextIndex() return math.min(worldIndex()+1,#R.courses) end
local function trainTarget() return p:GetAttribute("TrainTarget") or worldIndex() end
local function nextLocked() return nextIndex()>attr("Cleared")+1 end
local hours={13.7,15,11,17.6,18.95}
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
local shortcuts=Input.KeyboardEnabled and not Input.TouchEnabled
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
local saveInfo=label(info,0,75,139,22,"Прогресс не сохраняется",white,12)
new("UIStroke",saveInfo,{Thickness=1.5,Color=ink})
local serial=0
local function notice(text,color)
 serial+=1
 local n=serial
 toastText.Text=text
 toastText.TextColor3=color or white
 toast.Visible=true
 toast.Position=U(-30,75)
 tween(toast,.17,{Position=U(0,75)})
 saveInfo.Position=U(0,101)
 task.delay(1.45,function()
  if serial==n then toast.Visible=false saveInfo.Position=U(0,75) end
 end)
end
local function phase()
 if not p:GetAttribute("Loaded") then return "Loading" end
 return p:GetAttribute("Phase") or "Loading"
end
local function buy(k)
 if (phase()=="Lobby" or phase()=="Running") and attr(k)<R.max then net:FireServer(k) end
end
local upgrades={}
for i,k in {"Speed","Jump"} do
 local holder,scale=layer(k,118,44)
 local b=rect(holder,0,0,118,44,i==1 and C("8AF2D1") or C("FFC1E0"),13,0,"TextButton")
 press(b)
 outline(b,1.5,navy)
 local title=i==1 and "Бег +4" or "Прыжок +0,6"
 label(b,5,2,108,20,shortcuts and title.."  ["..(i==1 and "Z" or "X").."]" or title,navy,12)
 local val=label(b,6,22,47,19,"Ур. 0",navy,12)
 local chip=rect(b,54,22,57,18,navy,9)
 gem(chip,5,2,.42,true)
 local cost=label(chip,20,0,33,18,"20",white,13)
 upgrades[k]={panel=holder,s=scale,sub=val,cost=cost,chip=chip}
 b.Activated:Connect(function() buy(k) end)
end

local map,ms=layer("Route",186,36)
local track=panel(map,186,36,12)
local sector=label(track,6,2,37,19,"",mint,13)
local dist=label(track,44,2,59,19,"0 м",white,13)
local timer=label(track,103,2,77,19,"00:00.00",white,13)
timer.Name="Timer"
local bar=rect(track,12,25,162,4,C("617189"),2)
local fill=rect(bar,0,0,0,4,mint,2)
local dots={}
for j=1,R.count do dots[j]=rect(bar,162*j/R.count-2,-.5,5,5,white,3) end
local marker=rect(bar,-4,-2,8,8,gold,5)
local depot=panel(map,186,36,12)
local capLobby=chick(depot,6,3,.66)
local depotName=label(depot,42,1,136,18,"Небесный экспресс",white,14)
depotName.Name="WorldName"
local departures=label(depot,42,18,136,16,"",mint,12)
local best=panel(info,126,31,14)
local record=label(best,5,1,116,29,"",white,13)
record.Name="Record"

-- Keep the central view and the two touch-control corners free.
local itinerary,gs=layer("Itinerary",272,51)
itinerary.AnchorPoint=A(.5,1)
local board=panel(itinerary,272,51,14)
local stripe=rect(board,9,10,4,31,mint,2)
local destination=label(board,19,3,242,22,"",mint,16)
destination.Name="Destination"
local tip=label(board,19,25,242,21,"",white,14)
tip.Name="Mission"

local exit,xs=layer("Leave",118,40)
local leave=rect(exit,0,0,118,40,navy,14,0,"TextButton")
leave.Name="LeaveButton"
press(leave)
local leaveLabel=label(leave,4,1,110,23,"",white,15)
local leaveSub=label(leave,4,23,110,14,"",ice,11)
local home,hs=layer("Home",118,40)
local returnHome=rect(home,0,0,118,40,navy,14,0,"TextButton")
returnHome.Name="ReturnHome"
press(returnHome)
label(returnHome,4,1,110,23,"На Землю",mint,15)
label(returnHome,4,23,110,14,"Вернуться в мир 1",ice,11)
returnHome.Activated:Connect(function()
 if phase()=="Lobby" and worldIndex()>1 and attr("CandyTrip")==0 then net:FireServer("home") end
end)
local parcel,ps=layer("Fragile",136,42)
local seal=panel(parcel,136,42,13)
outline(seal,1.5,gold)
label(seal,4,2,128,20,"Хрупкий груз",gold,14)
label(seal,4,20,128,18,"Без падений  +"..R.fragileBonus,white,12)

local signal,ss=layer("Signal",150,78)
signal.AnchorPoint=A(.5,.5)
signal.Visible=false
local number=label(signal,0,0,150,78,"",gold,67)
number.Name="Count"
new("UIStroke",number,{Thickness=3,Color=ink})

local intro
local function depart()
 if phase()=="Lobby" then net:FireServer("start")
 elseif phase()=="Finished" then net:FireServer("again") end
end
local confirmUntil=0
local function disarm()
 confirmUntil=0
 leave.BackgroundColor3=navy
 leaveLabel.Text=shortcuts and "В депо  [Q]" or "В депо"
 leaveSub.Text="Прервать рейс"
end
local function requestExit()
 if phase()~="Running" then return end
 if os.clock()<confirmUntil then
  disarm()
  net:FireServer("lobby")
 else
  confirmUntil=os.clock()+3
  leave.BackgroundColor3=C("A02F52")
  leaveLabel.Text="Ещё раз?"
  leaveSub.Text="Этапы сбросятся"
 end
end
disarm()
leave.Activated:Connect(requestExit)
Input.InputBegan:Connect(function(key,used)
 if intro and (key.UserInputType==Enum.UserInputType.MouseButton2 or key.UserInputType==Enum.UserInputType.Touch) then intro=nil end
 if used or attr("CandyTrip")~=0 then return end
 if attr("ChoosingRoute")==true then
  if key.KeyCode==Enum.KeyCode.Q then net:FireServer("cancelRoute") end
  return
 end
 if key.KeyCode==Enum.KeyCode.E then depart()
 elseif key.KeyCode==Enum.KeyCode.Q then requestExit()
 elseif key.KeyCode==Enum.KeyCode.Z then buy("Speed")
 elseif key.KeyCode==Enum.KeyCode.X then buy("Jump") end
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
local headline=label(banner,40,1,316,52,"МАЯК ЗАЖЖЁН!",ink,30)
gem(banner,9,12,.9,false)
gem(banner,358,12,.9,false)
local summary=label(card,12,72,400,25,"",blue,16)
local finalTime=label(card,10,96,404,53,"",ink,48)
local personal=label(card,10,149,404,24,"",blue,17)
local reward=rect(card,20,185,384,57,ink,16)
gem(reward,18,9,1.2,true)
local earnings=label(reward,61,2,310,30,"",gold,22)
local bonus=label(reward,61,31,310,20,"",white,14)
bonus.Name="Bonus"
local portraitBox=rect(card,24,249,48,44)
local capResult=chick(portraitBox,0,0,1)
-- A capsule spins into the results row. It stays there if the player
-- leaves the card open, without covering the return button on phones.
local capsule=rect(card,48,271,48,44,nil,nil,-30)
capsule.Name="Prize"
capsule.AnchorPoint=A(.5,.5)
capsule.Visible=false
local prizeScale=new("UIScale",capsule,{Scale=1})
local shell=rect(capsule,2,10,44,24,pink,12)
outline(shell,2)
local hues={}
for j,hex in R.spectrum do
 hues[j]=ColorSequenceKeypoint.new((j-1)/(#R.spectrum-1),C(hex))
end
new("UIGradient",shell,{Color=ColorSequence.new(hues),Rotation=0})
rect(shell,21,0,2,24,ink,1)
rect(shell,6,4,30,4,white,2).BackgroundTransparency=.32
local function reveal()
 capsule.Rotation=-390
 tween(capsule,.73,{Rotation=-30},Enum.EasingStyle.Back)
 pop(prizeScale,.06)
 for j,hex in R.spectrum do
  local a=math.pi*2*j/#R.spectrum
  local spark=rect(card,48,271,8,8,C(hex),2,45)
  spark.AnchorPoint=A(.5,.5)
  tween(spark,.82,{Position=U(48+46*math.cos(a),271+34*math.sin(a)),Rotation=225,BackgroundTransparency=1})
  Debris:AddItem(spark,.9)
 end
end
local unlock=label(card,78,250,326,42,"",ink,17)
unlock.Name="Unlock"
local retry=tile(card,20,300,384,44,C("9AFFDB"),C("16E49C"),true)
retry.Name="FinishButton"
local continueText=label(retry,9,1,341,42,"",ink,21)
continueText.Name="ContinueText"
chevrons(retry,339,7,0)
retry.Activated:Connect(depart)

-- Private departure board. The dots and rails form a single line on touch screens.
local routes,routeScale=layer("Routes",350,338)
routes.AnchorPoint=A(.5,.5)
routes.Position=UDim2.fromScale(.5,.5)
routes.ZIndex=8
routes.Visible=false
local sheet=rect(routes,0,0,350,338,navy,22)
outline(sheet,3,mint)
label(sheet,20,10,260,34,"Куда поедем?",white,23,true)
local close=rect(sheet,297,6,44,42,blue,14,0,"TextButton")
close.Text=""
label(close,0,0,44,42,"×",white,28)
close.Activated:Connect(function() net:FireServer("cancelRoute") end)
rect(sheet,34,79,4,212,ice,2)
local rows={}
for id,stop in R.courses do
 local y=55+(id-1)*54
 local dot=rect(sheet,22,y+9,28,28,C(stop.colors[1]),14)
 outline(dot,2,white)
 label(dot,0,0,28,28,tostring(id),white,15)
 local row=rect(sheet,64,y,270,46,blue,13,0,"TextButton")
 row.Name="Station"..id
 row.Text=""
 label(row,12,0,110,46,stop.title,white,17,true)
 local status=label(row,124,6,136,34,"",mint,14)
 rows[id]={row=row,status=status}
 row.Activated:Connect(function()
  if routes.Visible and id~=worldIndex() and id<=R.unlocked(attr("Cleared")) then
   net:FireServer("travel",id)
  end
 end)
end
local function showRoutes(world)
 local last=R.unlocked(attr("Cleared"))
 for id,v in rows do
  local here=id==world
  local open=id<=last
  v.row.BackgroundColor3=if here then C("205C73") elseif open then blue else ink
  v.row.AutoButtonColor=open and not here
  v.status.TextColor3=if here then gold elseif open then mint else ice
  v.status.Text=if here then "Вы здесь" elseif open then "Поехать   →" else "Пройди мир "..(id-1)
 end
end
local compactStart=false
local function placeCards()
 local mode=phase()
 local lobby=mode=="Lobby"
 local race=mode=="Running" or mode=="Countdown"
 local width,height=if race then 228 else 272,if race then 30 else 51
 itinerary.Size=U(width,height)
 board.Size=itinerary.Size
 stripe.Position=U(9,race and 6 or 10)
 stripe.Size=U(4,race and 18 or 31)
 destination.Position=U(19,race and 4 or 3)
 destination.Size=U(width-30,22)
 tip.Visible=not race
 -- Only players with the unlocked tool need space for a hotbar.
 local area=gui.AbsoluteSize
 local margin=math.min(area.X,area.Y)>500 and 170 or 100
 local inset=if (race or lobby) and attr("Cleared")<#R.courses then 12 else 84
 if Input.TouchEnabled and area.X<width*gs.Scale+2*margin then inset=margin+4 end
 itinerary.Visible=phase()~="Finished" and not (area.Y<304 and lobby)
 itinerary.Position=UDim2.new(.5,0,1,-inset)
 parcel.Position=U(gui.AbsoluteSize.X-11-136*ps.Scale,exit.Position.Y.Offset+((phase()=="Running" or lobby and worldIndex()>1) and 48*xs.Scale or 0))
end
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
 local edgeY=math.max(topHeight+7,y+44*s+11)
 xs.Scale=infoScale.Scale
 exit.Position=U(w-11-118*xs.Scale,edgeY)
 hs.Scale=xs.Scale
 home.Position=exit.Position
 ps.Scale=math.min(infoScale.Scale,(w-32)/262)
 ss.Scale=math.clamp(h/520,.68,1.16)
 local signalY=math.max(h*.34,edgeY+40*ss.Scale)
 if w<2*(11+136*ps.Scale)+150*ss.Scale then signalY=math.max(signalY,edgeY+94*xs.Scale+40*ss.Scale) end
 signal.Position=UDim2.new(.5,0,0,signalY)
 gs.Scale=math.clamp(math.min((w-114)/272,h/410),.74,1.15)
 placeCards()
 routeScale.Scale=math.min(1.2,(w-24)/350,(h-22)/338)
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
-- A short, damped pickup click. Coalesce bursts from one network frame.
local lastPickup=-math.huge
local function pickupSound(index)
 local now=os.clock()
 if now-lastPickup<.075 then return end
 lastPickup=now
 local spark=course.items[index]
 local rare=spark and spark.high
 local click=new("Sound",gui,{Name="CoinClick",SoundId="rbxasset://sounds/electronicpingshort.wav",
  Volume=rare and .16 or .11,PlaybackSpeed=rare and 1.18 or 1.04})
 new("EqualizerSoundEffect",click,{LowGain=-5,MidGain=2,HighGain=-9})
 click:Play()
 tween(click,rare and .19 or .13,{Volume=0})
 Debris:AddItem(click,.3)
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
local lastPhase,lastStage,lastWorld,lastCleared
local seenPrize=false
local welcomed=false
local bumpNumber=bounce(number)
local function countdown(text,color,rate)
 if signal.Visible and number.Text==text then return end
 signal.Visible=true
 number.Text=text
 number.TextColor3=color
 bumpNumber()
 sound(rate)
end
local function refresh()
 local world=worldIndex()
 course=R.course(world)
 local upcoming=R.course(nextIndex())
 local final=world==#R.courses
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
 sector.Text=math.min(i+1,course.count).."/"..course.count
 for j,dot in dots do
  dot.Visible=j<=course.count
  dot.Position=U(162*j/course.count-2,-.5)
  dot.BackgroundColor3=j<=i and mint or white
 end
 local sparks=attr("Sparks")
 local goal=sparks<5 and 5 or sparks<25 and 25 or sparks<50 and 50 or #course.items
 sparksText.Text=sparks.."/"..goal
 saveInfo.Visible=p:GetAttribute("NoSave")==true
 local mode=phase()
 local lobby,running,finished=mode=="Lobby",mode=="Running",mode=="Finished"
 local loaded=mode~="Loading" and mode~="Train"
 local fragile=attr("Fragile")==true
 local stage=math.min(i+1,course.count)
 local changed=lastPhase~=mode
 if not finished then seenPrize=false end
 if not changed and lastWorld==world and lastCleared~=attr("Cleared") then placeCards() end
 lastCleared=attr("Cleared")
 if changed or lastWorld~=world then
  disarm()
  signal.Visible=false
  placeCards()
  if mode=="Train" then
   intro=nil
   sound(1.05)
   task.delay(.2,sound,1.48)
  elseif finished then celebrate() end
 end
 if changed or stage~=lastStage then
  board.Position=U(0,4)
  tween(board,.32,{Position=U(0,0)},Enum.EasingStyle.Back)
 end
 lastPhase,lastStage,lastWorld=mode,stage,world
 info.Visible=loaded and not finished
 for _,u in upgrades do u.panel.Visible=lobby or running end
 map.Visible=loaded and not finished
 depot.Visible=lobby
 best.Visible=lobby
 track.Visible=not lobby
 sparksBox.Visible=not lobby
 exit.Visible=running
 home.Visible=lobby and world>1 and attr("CandyTrip")==0
 parcel.Visible=loaded and not finished and fragile
 results.Visible=finished
 routes.Visible=lobby and attr("ChoosingRoute")==true and attr("CandyTrip")==0
 if routes.Visible then showRoutes(world) end
 shadeBG.Visible=finished or routes.Visible
 shadeBG.Active=routes.Visible
 if mode=="Train" then
  stripe.BackgroundColor3=gold
  destination.TextColor3=gold
  destination.Text="Экспресс   •   "..R.course(trainTarget()).title
 elseif not loaded then
  destination.Text="Небесный экспресс"
  tip.Text="Загружаем профиль…"
 elseif lobby then
  depotName.Text=world.."/"..#R.courses.."  •  "..course.title
  departures.Text=(course.length*course.count).." м   •   Доставок "..wins
  if not welcomed then
   welcomed=true
   notice("Добро пожаловать!",mint)
  end
  capLobby(wins)
  record.Text=attr("Best")>0 and "Рекорд  "..clock(attr("Best")) or "Рекорда пока нет"
  stripe.BackgroundColor3=mint
  destination.TextColor3=mint
  destination.Text=shortcuts and "Иди на стрелки или нажми E" or "Иди на светящиеся стрелки"
  if fragile then tip.Text="Донеси груз без падений"
  elseif nextLocked() then tip.Text="Пройди трассу, чтобы открыть «"..upcoming.title.."»"
  elseif final and attr("Cleared")<#R.courses then tip.Text="Награда за финиш — Радужка"
  else tip.Text="↓ Поезд за спиной  •  Выбери станцию" end
 elseif not finished then
  local tint=C(course.colors[stage])
  stripe.BackgroundColor3=tint
  destination.TextColor3=tint
  local count=attr("SectionSparks")
  local goal=course.stages[stage].level
  local training=if attr("Speed")<goal and attr("Jump")<goal then "Бег и прыжок"
   elseif attr("Speed")<goal then "Бег" elseif attr("Jump")<goal then "Прыжок" else nil
  local progress=if training then training.." ≈ ур. "..goal elseif count>=10 then "Бонус за искры" else count.."/10 искр"
  destination.Text=course.names[stage+1].."   •   "..progress
  tip.Text=""
 else
  continueText.Text="К поезду"..(shortcuts and "  [E]" or "")
  headline.Text=final and "АВРОРА ЗАЖЖЕНА!" or "МАЯК ЗАЖЖЁН!"
  summary.Text="Искры "..sparks.."/"..#course.items.."   •   Бонусы "..attr("Perfect").."/"..course.count.."   •   Падения "..attr("Falls")
  finalTime.Text=clock(attr("EndTime"))
  personal.Text=attr("PB")==true and "Новый личный рекорд!" or "Личный рекорд    "..clock(attr("Best"))
  earnings.Text="За рейс  +"..moneyText(attr("Earned"))
  bonus.Text=fragile and "В том числе за хрупкий груз  +"..R.fragileBonus or "В том числе за финиш  +"..attr("Bonus")
  capResult(wins)
  local hat=R.hats[wins]
  local prize=final and attr("Cleared")>=#R.courses
  capsule.Visible=prize
  portraitBox.Visible=not prize
  if prize then
   unlock.Text="Радужка в рюкзаке! Выбери её в депо"
   if not seenPrize then reveal() seenPrize=true end
  elseif final then
   unlock.Text="Все пять миров пройдены!"
  else
   local extra=hat and "Кепка «"..hat.."»  •  " or ""
   unlock.Text=extra.."Открыт рейс  →  "..upcoming.title
  end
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
  intro=if phase()=="Lobby" then 0 else nil
  if at.Z>=117 then
   cam.CFrame=CFrame.lookAt(at+V(0,5,-11),at+V(0,1,5))
  else
   cam.CFrame=CFrame.lookAt(at+V(0,5.5,11),at+V(0,1.5,-4))
  end
 end
end
-- A short arrival shot. Give camera control back immediately on movement.
Run:BindToRenderStep("ExpressIntro",Enum.RenderPriority.Camera.Value+1,function(dt)
 if attr("CandyTrip")~=0 then intro=nil return end
 if not intro then return end
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 local cam=workspace.CurrentCamera
 if not root or not cam or phase()~="Lobby" then intro=nil return end
 local pos=root.Position
 if math.abs(pos.Z+R.start)>.65 or math.abs(pos.X-course.origin)>.65 then intro=nil return end
 intro+=dt
 local t=math.clamp(intro/2.1,0,1)
 local angle=1-t*t*(3-2*t)
 local extra=compactStart and 4 or 7
 cam.CFrame=CFrame.lookAt(pos+V(-4*angle,5.5+5*angle,11+angle*extra),pos+V(0,1.5,-4))
 if t>=1 then intro=nil end
end)
local brokenUntil=0
net.OnClientEvent:Connect(function(kind,a,b,c)
 if kind=="face" then task.defer(face)
 elseif kind=="locked" then notice("Сначала пройди мир "..worldIndex(),gold)
 elseif kind=="fragile" then
  sound(1.37)
  notice("Груз на борту",gold)
 elseif kind=="broken" then
  brokenUntil=os.clock()+2
  notice("Груз разбит • Беги дальше",C("FFCAD4"))
 elseif kind=="depot" then
  notice("Встань на светящиеся стрелки",mint)
 elseif kind=="back" and os.clock()>=brokenUntil then
  notice("Возврат к станции",ice)
 elseif kind=="pick" then
  pickupSound(a)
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
  saveInfo.Position=U(0,75)
 end
end)
if p:GetAttribute("Loaded") then face() else p:GetAttributeChangedSignal("Loaded"):Once(face) end
-- The camera follows the same easing curve as the actual carriage. Two
-- layers of mist close around the window as the train enters the cloud bank.
local mist=rect(gui,0,0,0,0,white)
mist.Name="Clouds"
mist.Size=UDim2.fromScale(1,1)
mist.Visible=false
mist.ZIndex=2
shade(mist,C("A8DEFF"),white)
itinerary.ZIndex=3
local wisps={}
for j=1,14 do
 local wisp=rect(mist,0,0,0,0,j<=7 and ice or white,999)
 wisp.AnchorPoint=A(.5,.5)
 wisp.Size=UDim2.fromScale(.47,.67+.09*math.sin(j*3))
 wisps[j]=wisp
end
local atPlatform=false
local function journey(now,cam)
 local departure=attr("Departure")
 if departure<=0 then return end
 local t=math.clamp((now-departure)/R.travel,0,1)
 local speed=math.sin(t*math.pi)
 local fog=math.clamp((speed-.71)/.27,0,1)
 fog=fog*fog*(3-2*fog)
 local dir=if trainTarget()>worldIndex() then 1 else -1
 local x=R.shuttle(worldIndex(),now,departure,trainTarget())
 local at=V(x,64,132)
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 -- The anchored server character stays at the platform until arrival.
 if root and root.Anchored and now<departure+R.travel then root.CFrame=CFrame.new(x,63.65,132) end
 if cam then
  local pan=dir*(2*t-1)
  cam.CFrame=CFrame.lookAt(at+V(pan*(4+speed*18),2+7*speed,-13-speed*19),at)
  cam.FieldOfView=62+speed*18
 end
 mist.Visible=fog>0
 mist.BackgroundTransparency=1-fog
 for j,wisp in wisps do
  local side=j<=7 and -1 or 1
  wisp.Position=UDim2.fromScale(((j-1)%7)/5-.1+dir*(.5-t)*.48,.5+side*(.91-.68*fog+.05*math.sin(j+t*8)))
  wisp.BackgroundTransparency=1-.92*fog
 end
 if lighting then
  local hour=hours[worldIndex()]
  lighting.ClockTime=hour+(hours[trainTarget()]-hour)*t*t*(3-2*t)
 end
 tip.Text=if now<departure then "Отправление через "..math.ceil(departure-now).." с"
  elseif t<.75 then "Сквозь облака   •   "..math.floor(t*100).."%" else "Прибываем на платформу"
end
Run:BindToRenderStep("Express",Enum.RenderPriority.Camera.Value+2,function(dt)
 if attr("CandyTrip")~=0 then return end
 if confirmUntil>0 and os.clock()>=confirmUntil then disarm() end
 local now=workspace:GetServerTimeNow()
 if lastPhase=="Finished" and attr("AdvanceAt")>0 then
  local left=math.max(0,math.ceil(attr("AdvanceAt")-now))
  continueText.Text="К поезду  •  "..left.." с"..(shortcuts and "  [E]" or "")
 end
 local start=attr("Start")
 local elapsed=now-start
 -- Use one clock for the cue and the timer even if the go event arrives first.
 if lastPhase=="Countdown" and start>0 then
  local n=math.clamp(math.ceil(-elapsed),1,3)
  countdown(tostring(n),gold,1.22-n*.1)
 elseif lastPhase=="Running" and start>0 and elapsed<.7 then
  countdown("Вперёд!",mint,1.7)
 else
  signal.Visible=false
 end
 local boost=attr("Boost")>now
 local cam=workspace.CurrentCamera
 if lastPhase=="Train" then journey(now,cam) return end
 mist.Visible=false
 if lighting then
  local hour=hours[worldIndex()]
  if math.abs(lighting.ClockTime-hour)>.001 then lighting.ClockTime=hour end
 end
 if cam then
  local fov=if lastPhase=="Running" then 70+attr("Speed")*.22+(boost and 7 or 0) elseif lastPhase=="Countdown" then 64 else 70
  cam.FieldOfView+=(fov-cam.FieldOfView)*(1-math.exp(-dt*6))
 end
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 if lastPhase=="Lobby" and root then
  local nearTrain=root.Position.Z>106 and math.abs(root.Position.X-course.origin)<13
  if nearTrain then
   local docked,status=R.platformStatus(now,attr("TrainArrival"))
   destination.Text="Экспресс   •   "..course.title
   local action=shortcuts and "Удерживай F" or "Удерживай «Выбрать станцию»"
   tip.Text=if attr("Cleared")==0 then "Сначала пройди мир «"..course.title.."»"
    elseif docked then action else status
  elseif atPlatform then
   refresh()
  end
  atPlatform=nearTrain
 end
 if lastPhase~="Running" and lastPhase~="Countdown" then return end
 if not root then return end
 local total=course.length*course.count
 local d=math.clamp(-root.Position.Z,0,total)
 local advance=162*d/total
 fill.Size=U(advance,4)
 marker.Position=U(advance-4,-2)
 marker.BackgroundColor3=boost and mint or gold
 dist.Text=math.floor(d).." м"
 dist.TextColor3=boost and gold or mint
 timer.Text=clock(start>0 and elapsed or 0)
end)
