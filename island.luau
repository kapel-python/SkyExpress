local r=require("@lune/roblox")
local R=require("./Route")
local A,V,C=r.CFrame.Angles,r.Vector3.new,r.Color3.fromHex

return function(part,orb,neon,new)
 local x=R.islandX
 local function disk(y,width,h,c)
  part("Обсерватория",x,y,0,h,width,width,c,true,A(0,0,math.pi/2),"Cylinder")
 end
 disk(-1,43,2,"342562")
 disk(-2.2,44,.45,"F589D5")
 disk(-3.3,39,2,"544099")
 for i=1,7 do
  local c=R.spectrum[i]
  local dx=(i-4)*4
  part("Нота",x+dx,.04,0,3.8,.08,6,c,false,nil,nil,"Neon")
  for _,side in {-1,1} do
   local y=6+math.abs(dx)*.34
   neon(x+dx,y,side*3,.08,y*2,.08,c)
   orb(x+dx,y*2,side*3,.85,.85,.85,c)
  end
  -- A seven-band arch framing the way home.
  local radius=4.4+i*.44
  for j=0,23 do
   local a=(j+.5)*math.pi/24
   neon(x+radius*math.cos(a),radius*math.sin(a),15,.41,radius*.14,.65,c,A(0,0,a))
  end
 end
 local sign=part("Выход",x,8.5,15,12,2,.4,"261C54")
 local face=new("SurfaceGui",sign,"Табло",{Face=r.Enum.NormalId.Back,CanvasSize=r.Vector2.new(720,120)})
 new("TextLabel",face,"Маршрут",{Size=r.UDim2.fromScale(1,1),Text="НА ТРАССУ",TextScaled=true,
  BackgroundTransparency=1,TextColor3=C("FFF4CC")})
 for i=1,36 do
  local a=i*math.pi/18
  local cx,z=x+math.cos(a)*23,math.sin(a)*23
  orb(cx,-2.8,z,10,5+i%4,9,i%2==0 and "FFCFEC" or "DFD4FF")
  local c=R.spectrum[i%7+1]
  neon(cx,3+i%6,z,.16,2,.16,c)
  neon(cx,3+i%6,z,1.3,.16,.16,c)
 end
 -- Ringed planet and its moons above the exit.
 orb(x,22,44,21,21,21,"FF91BC")
 for i=1,64 do
  local a=i*math.pi/32
  neon(x+16*math.cos(a),22+4*math.cos(a),44+16*math.sin(a),.6,.38,1.7,"FFDB77",A(0,a,0))
 end
 orb(x-16,31,37,4,4,4,"90EDFF")
 orb(x+20,17,40,6,6,6,"AD80FF")
end
