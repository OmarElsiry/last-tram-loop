// Last Tram Loop. Screen coordinates start at the top left.
r=raylib
r.SetTraceLogLevel r.LOG_WARNING
if not r.IsWindowReady then r.InitWindow 1280,720
if r.GetScreenWidth!=1280 then r.SetWindowSize 1280,720
r.SetExitKey 0
import "soda"
for n in range(0,6)
    display(n).mode=displayMode.off
end for
display(7).color="#14273b"
heading=r.LoadFontEx("assets/Lilita.ttf",90)
body=r.LoadFontEx("assets/Nunito.ttf",56)
if r.hasIndex("SetTextureFilter") then
    r.SetTextureFilter heading.texture,1
    r.SetTextureFilter body.texture,1
end if
white=[255,255,255,255]
paper=[255,244,212,255]
ice=[194,224,239,255]
mint=[125,239,192,255]
gold=[255,196,70,255]
sky=[112,202,255,255]
rose=[255,127,117,255]
ink=[18,35,52,255]
dark=[10,23,37,255]
slate=[36,61,82,255]
stone=[57,84,105,255]
faint=[115,146,161,255]
colors=[gold,sky,rose]
cars=["car1","car2","car3"]
letters=["A","B","C"]
art={}
for id in ["panorama","district","sunset","night","car1","car2","car3"]
    sp=new Sprite
    sp.image=file.loadImage("assets/"+id+".png")
    if r.hasIndex("SetTextureFilter") then r.SetTextureFilter sp.image.texture,1
    art[id]=sp
end for
low=function(a,b)
    if a<b then return a
    return b
end function
high=function(a,b)
    if a>b then return a
    return b
end function
limit=function(z,l=0,u=1)
    return low(u,high(l,z))
end function
fade=function(c,t)
    return [c[0],c[1],c[2],round(limit(t)*255)]
end function
draw=function(id,x,y,s=1,angle=0,tint=null)
    sp=art[id]
    sp.x=x
    sp.y=720-y
    sp.scale=s
    sp.rotation=-angle
    if tint==null then sp.tint=white else sp.tint=tint
    sp.draw
end function
label=function(txt,x,y,sz,c=null,bold=0,space=0,align=0)
    if c==null then c=paper
    ft=body
    if bold then ft=heading
    szTxt=r.MeasureTextEx(ft,txt,sz,space)
    r.DrawTextEx ft,txt,[round(x-(1-align)*szTxt.x/2),round(y-sz/2)],sz,space,c
end function
rect=function(x,y,w,h,c)
    r.DrawRectangle round(x),round(y),round(w),round(h),c
end function
disc=function(x,y,rad,c)
    r.DrawCircle round(x),round(y),rad,c
end function
line=function(x,y,xx,yy,th,c)
    r.DrawLineEx [x,y],[xx,yy],th,c
end function
pill=function(x,y,w,h,c)
    rad=h/2
    rect x-w/2+rad,y-rad,w-h,h,c
    disc x-w/2+rad,y,rad,c
    disc x+w/2-rad,y,rad,c
end function
pad=function(n)
    if n<10 then return "0"+n
    return ""+n
end function
sq=function(v)
    return v*v
end function
near=function(x,y,u,v,w,h)
    return abs(x-u)<=w/2 and abs(y-v)<=h/2
end function
