local r=require("@lune/roblox")
local R=require("./Route")
local A,C,E=r.CFrame.Angles,r.Color3.fromHex,r.Enum
local ink,white,gold="1D295B","FFFEF8","FFCD50"
return function(part,neon,new,parent,world)
 local home=world==1
 local nextWorld=world%#R.courses+1
 local tint=R.course(nextWorld).colors[1]
 local span=home and 45 or 30
 for _,k in {-1,1} do
  local x=k*(span+8)/2
  part("Балюстрада",x,1.15,-119.5,span-8,2.3,1,ink,true)
  part("Поручень",x,2.4,-119.5,span-8,.34,1.05,white)
  part("Стойка перрона",k*9,5.25,-119.5,1.1,10.5,1.4,ink,true)
  neon(k*9,5,-118.75,.4,9,.15,tint)
  part("Борт перрона",k*7.7,.64,-123,.6,1.3,6,ink,true)
  neon(k*7.7,1.35,-123,.66,.17,6,tint)
  for j=0,4 do
   neon(k*1.12,.075,-92-j*6,2.96,.1,.76,tint,A(0,k*.56,0))
  end
 end
 part("Трап",0,-.55,-123.3,16,1.1,6.6,"566AB4",true)
 part("Линия посадки",0,.045,-125.9,15,.09,.75,gold)
 local dock=part("Посадка "..world,0,2.6,-125,1,1,1,white)
 dock.Transparency=1
 local sign=part("Расписание "..world,0,13.2,-119.5,24,5.6,.6,ink,false,A(0,math.pi,0))
 local display=new("SurfaceGui",sign,"Display",{Face=E.NormalId.Back,CanvasSize=r.Vector2.new(960,224),LightInfluence=0})
 local font=r.Font.new("rbxasset://fonts/families/GothamSSm.json",E.FontWeight.Bold,E.FontStyle.Normal)
 for i,text in {string.format("%02d   •   %s",nextWorld,R.course(nextWorld).title),"Почтовый экспресс"} do
  new("TextLabel",display,i==1 and "Line" or "Departure",{Position=r.UDim2.fromScale(.03,(i-1)*.47+.03),
   Size=r.UDim2.fromScale(.94,.44),Text=text,FontFace=font,TextColor3=C(i==1 and tint or white),
   TextScaled=true,BackgroundTransparency=1})
 end
end
