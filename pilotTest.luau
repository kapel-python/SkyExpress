local R=require("./Route")
local trials=0
local failures=0
for _,fps in {20,24,25,30,36,45,50,59,60,90,120,144} do
 for speed=0,10 do
  for jump=0,10 do
   local d,x,v,h,vy,t,boost=R.start,0,0,0,0,0,0
   local prev=0
   local failed=false
   local pads={}
   local function problem(msg)
    if failures<5 then print(msg,speed,jump,d,x,h,fps) end
    failures+=1
    failed=true
   end
   while d<1080 and not failed do
    local zone=math.floor(d/180)+1
    local z=d%180
    local dt=1/fps
    local steer,hop=R.guide(d,x,R.speed(speed),R.jump(jump),160,boost-t)
    if hop and h==0 then vy=math.sqrt(320*R.jump(jump)) end
    if zone>=2 then
     for _,loc in {60,132} do
      if math.abs(z-loc)<1.6 and math.abs(x)<7.8 and h<zone*.8+.6 then problem("wall") break end
     end
     if zone>=3 and math.abs(z-96)<((zone-2)*3+2)/2 and math.abs(x)<8.7 and h<=0 then problem("gap") end
    end
    for j,at in R.boosts do
     local lane=j%2==0 and 0 or (j==1 and 0 or (math.ceil(j/2)%2==0 and 6 or -6))
     if not pads[j] and math.abs(d-at)<5 and math.abs(x-lane)<4.5 and h<2 then
      pads[j]=true
      boost=t+2.6
     end
    end
    v=R.speed(speed)+(t<boost and 9 or 0)
    local step=dt*v/math.sqrt(1+steer^2)
    d+=step
    x+=steer*step
    h=math.max(0,h+vy*dt-80*dt*dt)
    vy=h==0 and 0 or vy-160*dt
    t+=dt
   end
   trials+=1
  end
 end
end
print("Auto",trials,"failures",failures)
assert(failures==0)
