-- The concourse is a safe, untimed space. The desk and practice steps
-- flank the departure lane, leaving a clear sightline towards the route.
local r=require("@lune/roblox")
local R=require("./Route")
local A,pi=r.CFrame.Angles,math.pi
local sides={-1,1}
local ink,white,steel,mint,gold="22384C","FFFEF8","227D65","7EFFE7","FFB32A"
local red,lemon,blue,teal="FF5061","FFDE55","417DF8","04B7AC"

return function(part,orb,pillar,disk,neon,wings,new,parent,motion,parcel,tree)
 local font=r.Font.new("rbxasset://fonts/families/GothamSSm.json",r.Enum.FontWeight.Bold,r.Enum.FontStyle.Normal)
 local function panel(x,y,d,w,h,text,color)
  local board=part("Указатель",x,y,d,w,h,.4,ink)
  local gui=new("SurfaceGui",board,"Надпись",{Face=r.Enum.NormalId.Back,
   CanvasSize=r.Vector2.new(w*40,h*40),LightInfluence=0})
  new("TextLabel",gui,"Текст",{Size=r.UDim2.fromScale(1,1),Text=text,FontFace=font,
   TextColor3=r.Color3.fromHex(color),TextScaled=true,BackgroundTransparency=1})
 end

 -- Light inlaid marble with a compass at the meeting point.
 part("Вокзал",0,-1,-81,92,2,78,"E0EAC3",true)
 part("Фундамент",0,-3.5,-81,91,3,77,steel)
 part("Киль",0,-6,-81,78,2,66,ink)
 for j=-4,4 do part("Шов",10*j,0,-81,.085,.025,78,"B1CA91") end
 for j=1,7 do part("Шов",0,0,-125+j*10,92,.03,.085,"B1CA91") end
 part("Перрон",0,.01,-81,23,.06,78,steel)
 for _,k in sides do
  part("Кант",k*11.2,.04,-81,.52,.06,78,gold)
  part("Кант",k*10.45,.04,-81,.18,.06,78,white)
  for j=-2,2 do
   local d=-75+j*6
   part("Направление",k*(13.4+math.abs(j)*.85),.048,d,1,.04,2.4,ink)
  end
  for j=1,3 do
   part("Направление",k*1.52,.045,-65+j*5.25,3.98,.055,.94,mint,false,A(0,-k*.56,0))
  end
  part("Балюстрада",k*45.5,1.15,-81,.85,2.3,78,ink,true)
  part("Поручень",k*45.5,2.4,-81,1.05,.34,78,white)
  neon(k*45,1.6,-81,.24,.25,77,mint)
  part("Балюстрада",k*31,1.15,-42.5,30,2.3,1,ink,true)
  part("Поручень",k*31,2.4,-42.5,30,.34,1.05,white)
  for j=0,3 do
   local d=-116+23*j
   pillar(k*45.5,2,d,.83,4,steel)
   orb(k*45.5,4.2,d,1.65,1.65,1.65,lemon)
  end
 end
 pillar(0,.034,-75,10,.1,ink)
 pillar(0,.054,-75,9.42,.1,gold)
 pillar(0,.069,-75,9.04,.1,ink)
 pillar(0,.089,-75,7.88,.1,steel)
 for j=1,16 do
  local a=j*pi/8
  part("Компас",8.44*math.sin(a),.143,-75+8.44*math.cos(a),.29,.04,j%4==0 and 1.64 or .62,
   if j%4==0 then lemon else white,false,A(0,-a,0))
 end
 part("Конверт",0,.152,-75,10,.04,6.6,white)
 for _,k in sides do part("Клапан",2.4*k,.188,-73.75,6.34,.04,.68,red,false,A(0,-k*.62,0)) end
 part("Печать",0,.224,-75.5,2.2,.04,2.2,gold,false,A(0,.785,0))

 -- A closed gate is readable from the spawn even without the HUD.
 part("Шлагбаум",0,1.65,-41,32,3.3,1,ink,true)
 for j=-9,9 do
  part("Сигнал",1.56*j,1.65,-41.54,.9,2.68,.1,gold,false,A(0,0,-.36))
 end
 panel(0,2.3,-41.9,19,3.1,"СТАРТ  •  ИДИ ПО СТРЕЛКАМ",white)
 for _,k in sides do
  part("Стойка вокзала",k*15,3.45,-42,2.2,6.9,3.3,ink,true)
  part("Кожух",k*15,2,-42,2.5,4,3.6,teal)
  for j=1,2 do disk(k*15,3.63+j*1.25,-43.67,.46,.32,j==1 and red or lemon) end
 end

 -- A six-jump practice loop. Falls merely land on the concourse floor.
 -- Each step rises by at most 1.5 studs, with room for a running start.
 part("Зал тренировки",-28,.012,-78,29,.048,64,"9CCE79")
 local steps={
  {-19,-73,1.5}, {-21,-83,3}, {-30,-89,4.5},
  {-38,-81,6}, {-32,-72,7.5}, {-27,-62,9}, {-36,-55,10.5},
 }
 for i,step in steps do
  local x,d,h=table.unpack(step)
  local size=if i==#steps then 9 else 7
  local color=if i==#steps then gold else (if i%2==0 then blue else teal)
  part("Тренажёр",x,h/2,d,size,h,size,ink,true)
  part("Секция",x,h-.68,d,size+.06,1.08,size+.06,color)
  part("Мишень",x,h-.1,d,size+.09,.22,size+.09,white)
  part("Метка",x,h+.019,d,size-1,.04,size-1,color)
  local nextStep=steps[i+1]
  if nextStep then
   local a=math.atan2(nextStep[1]-x,nextStep[2]-d)
   for _,k in sides do
    part("Стрелка",x+k*.81*math.cos(a),h+.06,d-k*.81*math.sin(a),2.27,.055,.72,white,false,A(0,-a-k*.62,0))
   end
  else
   pillar(x-2,h+2.05,d+2,.16,4.1,ink)
   part("Вымпел",x-3.57,h+3.3,d+2,3.14,1.6,.24,red)
  end
 end
 for _,k in sides do part("Стойка зала",-28+k*11.5,8,-44,1,16,1.2,ink,true) end
 part("Фриз",-28,15,-44,26,4.9,1.5,teal)
 panel(-28,15,-44.71,25,4.1,"ТРЕНИРОВКА",white)
 wings(-28,19.84,-44.74,.94)
 panel(-19,1,-76.78,7.6,1.8,"ПРЫЖКИ",white)

 -- The salmon-coloured parcel counter doubles as the contract pickup.
 part("Почта",27,6.25,-49,23,12.5,10,red,true)
 part("Почта",27,11.9,-49,25,2.2,12,ink)
 part("Почта",27,13.07,-49,24,.75,11.25,gold)
 part("Витрина",27,5.45,-54,21,9,.44,ink)
 for j=-4,4 do
  local c=j%2==0 and red or white
  part("Тент",27+j*2.7,10.86,-56,2.7,.58,5.66,c,false,A(-.23,0,0))
  part("Тент",27+j*2.7,9.68,-58.72,2.7,1.22,.42,c)
 end
 part("Стойка выдачи",24,1.24,-58,17,2.48,5,red,true)
 part("Прилавок",24,2.56,-58,17.4,.46,5.4,white,true)
 part("Заказ",23,2.7,-61,2.8,.85,.66,gold)
 parcel(17.3,3.61,-57.7,.27,blue,false)
 parcel(30.8,3.61,-58,.27,mint,false)
 panel(24,7.9,-58.63,16.9,2.49,"ХРУПКИЙ ГРУЗ",lemon)
 panel(24,5.75,-58.63,16.9,2,"Без падений  +"..R.fragileBonus,white)
 -- Station clock. The unrotated hub is the animation pivot.
 disk(27,17.6,-49,5.61,2,ink)
 disk(27,17.6,-50,5.12,.8,gold)
 disk(27,17.6,-50.5,4.58,.42,white)
 for j=1,12 do
  local a=j*pi/6
  part("Часы",27-math.sin(a)*3.98,17.6+math.cos(a)*3.98,-50.79,.32,.78,.11,ink,false,A(0,0,a))
 end
 part("Часы",25.89,18.3,-50.9,.55,2.94,.18,ink,false,A(0,0,1.02))
 local hand=new("Model",motion,"Часы")
 local hub=orb(27,17.6,-51,.98,.98,.98,red)
 hub.Parent=hand
 hand.PrimaryPart=hub
 part("Стрелка",27,19.31,-51,.32,3.42,.15,red).Parent=hand
 for _,k in sides do
  for j=0,1 do
   local x,d=k*(18+j*21),-113
   pillar(x,.84,d,3.9,1.68,ink)
   pillar(x,1.57,d,4,.72,gold)
   tree(x,1.92,d,.96,teal,"70EC81")
  end
 end

 -- Face the arrivals side of the lobby, behind the player's right shoulder.
 local function display(name,x,y,d,w,h)
  local board=part(name,x,y,d,w,h,.55,ink,false,A(0,pi,0))
  local gui=new("SurfaceGui",board,"Display",{Face=r.Enum.NormalId.Back,
   CanvasSize=r.Vector2.new(w*40,h*40),LightInfluence=0})
  return function(key,row,rows,value,col)
   new("TextLabel",gui,key,{Position=r.UDim2.fromScale(.04,row/rows+.012),
    Size=r.UDim2.fromScale(.92,.9/rows),Text=value,FontFace=font,
    TextColor3=r.Color3.fromHex(col),TextScaled=true,BackgroundTransparency=1})
  end
 end
 for _,k in sides do
  part("Опора табло",26+k*9,4,-100,.72,8,.8,steel,true)
  neon(26+k*10.4,7,-99.81,.36,9,.5,mint)
 end
 part("Рамка табло",26,7,-100.5,21,10.4,.62,blue)
 local ranks=display("Рекорды",26,7,-99.86,20,10)
 ranks("Header",0,4,"РЕКОРДЫ НА СЕРВЕРЕ",mint)
 ranks("Place1",1,4,"Кто финиширует первым?",lemon)
 ranks("Place2",2,4,"",white)
 ranks("Place3",3,4,"",white)

 -- A suspended mail train along the back of the station.
 -- Split the rail so no part exceeds Roblox's 2048 stud limit.
 for i=2,#R.courses do
  local a,b=R.courses[i-1].origin,R.courses[i].origin
  if i==2 then a-=180 end
  if i==#R.courses then b+=180 end
  part("Монорельс",(a+b)/2,-1.7,-132,b-a,3.5,4,ink)
  neon((a+b)/2,-1,-129.97,b-a,.59,.22,mint)
 end
 local train=new("Model",motion,"Экспресс")
 local function carriage(fn,...)
  local o=fn(...)
  o.Parent=train
  if not train.PrimaryPart then train.PrimaryPart=o end
 end
 for j=-1,1 do
  local x=j*29
  -- Open observation car. Seats face the platform, towards world -Z.
  if j==0 then
   carriage(part,"Салон",0,.59,-132,27,1,10,steel)
   carriage(part,"Задняя стенка",0,5,-136.6,27,8,.6,ink)
   for _,seat in R.seats do
    carriage(part,"Спинка",seat,3.47,-133.2,3.55,3.4,.7,blue)
    carriage(part,"Сиденье",seat,1.9,-132,3.55,.62,2.4,teal)
    carriage(part,"Подголовник",seat,5.1,-133.2,3.55,.72,.8,white)
    carriage(part,"Иллюминатор",seat,6.6,-136.1,3.52,3,.32,"73DCFF")
   end
   for _,k in sides do
    carriage(part,"Стойка",k*12.7,5,-127.6,1.35,8.35,1.35,white)
    carriage(neon,k*12.7,5,-126.91,.54,7,.16,mint)
   end
   carriage(part,"Крыша",0,9.3,-132,27.4,1.4,10.48,red)
   carriage(neon,0,9,-126.7,26,.36,.19,lemon)
   carriage(part,"Подножка",0,.44,-126.7,26,.72,1.2,gold)
   continue
  end
  carriage(part,"Вагон",x,4.8,-132,27,9,10,white)
  carriage(part,"Пояс",x,2.68,-132,27.2,1.23,10.24,red)
  carriage(part,"Крыша",x,9.3,-132,27.4,1.4,10.48,blue)
  for i=-2,2 do
   carriage(part,"Окно",x+5*i,6.38,-127,4.18,3.76,.36,ink)
   carriage(part,"Стекло",x+5*i,6.38,-126.8,3.67,3.19,.25,"68D9FF")
  end
  for _,k in sides do carriage(disk,x+8*k,1,-127,1.93,.77,ink) end
 end
 carriage(orb,43,4.88,-132,17,9.5,10,red)
 carriage(orb,46.4,6.47,-132,8.2,4.13,8,ink)
 carriage(orb,51,4.08,-132,1.44,1.44,1.44,lemon)
end
