local R = {
 candy="Радужка", islandX=6000, swallow=4.65,
 spectrum={"FF548E","FF994D","FFDF57","59F6AA","38DEFF","867AFF","EC76FF"},
 start=-25, length=180, count=6, max=10,
 names={"Депо","Мятный сад","Ветропарк","Персиковый мыс","Сиреневые сады","Полярная дуга","Маяк"},
 colors={"6CEDBA","4FE0FB","FF986F","C49AFF","65ADFF","FFCD50"},
 missions={"Собери 5 искр для первого запуска","Перепрыгни барьеры или обойди сбоку","Разрывы впереди! С краю есть мосты","Лови ускорители с бирюзовыми стрелками","Бери золотые искры в прыжке","Доставь заряд на маяк"},
 items={}, boosts={}
}
function R.cost(n) return 20+10*n+5*n*n end
function R.speed(n) return 11+3*n end
function R.jump(n) return 3.6+0.86*n end
function R.reward(i) return 35*i+5*i*i end
for i=1,R.count do
 local base=(i-1)*R.length
 for j=1,14 do
  local t=12*j
  local x=0
  if i>1 and (j<=4 or j>=11) then x=(i%2==0 and 1 or -1)*((j<=4) and j or 15-j)*2 end
  local high=(i>=3 and t==96) or (i>=2 and (t==60 or t==132))
  if high then x=0 end
  table.insert(R.items,{d=base+t,x=x,y=high and (i+3.75) or 2.5,value=high and 9*i or i+2,high=high})
 end
 table.insert(R.boosts,base+36)
 table.insert(R.boosts,base+150)
end
-- Keep the low-level detour walkable even if a player saves all their coins.
-- Return the lateral steering correction and whether to jump this frame.
function R.guide(d,x,speed,height,gravity,boost)
 local zone=math.floor(d/R.length)+1
 if zone<2 or zone>R.count then return math.clamp(-x*.20,-.65,.65),false end
 local z=d%R.length
 local halfFlight=math.sqrt(2*height/gravity)
 local reach=speed*halfFlight
 local gap=zone>=3 and (zone-2)*3+2 or 0
 local barrier=0.8*zone+0.6
 local bypass=height<barrier+1.15 or reach<3.9 or (gap>0 and reach<gap/2+1.7) or (math.abs(x)>8.75 and z>=48 and z<155)
 if bypass and z>=26 and z<158 then
  local lane=zone%2==0 and 11.25 or -11.25
  local target=if z>140 then lane*(158-z)/18 else lane
  return math.clamp((target-x)*.30,-.95,.95),false
 end
 local steer=math.clamp(-x*.20,-.75,.75)
 if boost and boost>halfFlight*1.65 then reach+=9*halfFlight end
 local jumpOffset=reach+math.min(.9,.024*speed)
 for _,center in {60,96,132} do
  if center==96 and gap==0 then continue end
  local left=center-z
  if left<=jumpOffset and left>0 and math.abs(x)<8.6 then return steer,true end
 end
 return steer,false
end
R.hats={[1]="Клубника",[3]="Ежевика",[5]="Радуга"}
return R
