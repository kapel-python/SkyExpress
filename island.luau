local r=require("@lune/roblox")
local R=require("./Route")
local A,C,pi=r.CFrame.Angles,r.Color3.fromHex,math.pi

return function(part,orb,neon,new)
 local x=R.islandX
 local upright=A(0,0,pi/2)
 local function disk(name,dx,y,d,width,h,c,solid,glow)
  return part(name,x+dx,y,d,h,width,width,c,solid,upright,"Cylinder",glow and "Neon" or nil)
 end
 -- The seven satellite islands form a loop. Either direction works.
 -- Names locate the client-side jewels on the actual collision surfaces.
 disk("Обсерватория",0,-1,0,43,2,"342562",true)
 disk("Экватор",0,-2.1,0,44,.4,"F589D5",false,true)
 disk("Основание",0,-3.3,0,39,2,"544099")
 local points={{32,1,4},{33,3,23},{18,5,37},{0,7,45},{-18,5,37},{-33,3,23},{-32,1,4}}
 for i,pos in points do
  local dx,y,d=table.unpack(pos)
  local c=R.spectrum[i]
  disk("Призма "..i,dx,y-1,d,12,2,"403778",true)
  disk("Ореол",dx,y-.3,d,12.25,.36,c,false,true)
  disk("Мишень",dx,y+.018,d,9,.036,c)
  disk("Сердце",dx,y+.045,d,7,.035,"33264D")
  for j=0,4 do
   local a=j*2*pi/5
   orb(x+dx+math.cos(a)*4,y-2.6,d+math.sin(a)*4,6,3+j%3,6,j%2==0 and "FFE5FA" or "DFDEFF")
  end
  for j=1,3 do
   local h=3+((j+i)%3)*1.5
   part("Кристалл",x+dx+2*j-4,y-4-h*.35,d,2,h,2,c,false,A(.23,j,.16*(2-j)))
  end
 end
 for i,c in R.spectrum do
  local dx=(i-4)*4
  part("Нота",x+dx,.04,0,3.8,.08,6,c,false,nil,nil,"Neon")
  for _,side in {-1,1} do
   neon(x+dx,.05,side*3.4,3.8,.1,.25,c)
  end
  -- A seven-band arch framing the way home.
  local radius=4.4+i*.44
  for j=0,15 do
   local a=(j+.5)*pi/16
   neon(x+radius*math.cos(a),radius*math.sin(a),15,.41,radius*.203,.65,c,A(0,0,a))
  end
 end
 local sign=part("Выход",x,8.5,15,12,2,.4,"261C54")
 for _,side in {r.Enum.NormalId.Back,r.Enum.NormalId.Front} do
  local face=new("SurfaceGui",sign,"Табло",{Face=side,CanvasSize=r.Vector2.new(720,120),LightInfluence=0})
  new("TextLabel",face,"Маршрут",{Size=r.UDim2.fromScale(1,1),Text="НА ТРАССУ",TextScaled=true,
   BackgroundTransparency=1,TextColor3=C("FFF4CC")})
 end
 for i=1,28 do
  local a=i*pi/14
  orb(x+math.cos(a)*22,-3.4,math.sin(a)*22,9,4+i%4,9,i%2==0 and "FFCFEC" or "DFD4FF")
 end
 for _,side in {-1,1} do
  for j=1,2 do
   for _,k in {-1,1} do
    neon(x+side*(14+j*2.35),.06,2+k*.8,2.4,.12,.58,"FFF9C9",A(0,-k*side*.8,0))
   end
  end
 end
 -- Ringed planet at the head of the archipelago.
 orb(x,36,89,35,35,35,"FF91BC")
 for i=1,48 do
  local a=i*pi/24
  neon(x+29*math.cos(a),36+7*math.cos(a),89+29*math.sin(a),1.6,.65,4.1,"FFDB77",A(0,-a,0))
 end
 orb(x-32,52,84,7,7,7,"90EDFF")
 orb(x+37,32,89,11,11,11,"AD80FF")
end
