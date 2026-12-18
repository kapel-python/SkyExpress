import os
os.chdir(os.path.dirname(os.path.abspath(__file__)))
import subprocess,ctypes as ct, numpy as np,json,argparse
from PIL import Image,ImageFont,ImageDraw
from math import *
parser=argparse.ArgumentParser()
parser.add_argument("dist",nargs="*",type=float,default=[0])
parser.add_argument("--world",type=int,choices=range(1,6),default=1)
parser.add_argument("--file",default="../SkyExpress.rbxl")
parser.add_argument("--pos",nargs=3,type=float,default=[0,69,18])
parser.add_argument("--target",nargs=3,type=float,default=[0,64,-6])
parser.add_argument("--fov",type=float,default=70)
parser.add_argument("--size",nargs=2,type=int,default=[1280,720])
parser.add_argument("--ss",type=int,default=2)
parser.add_argument("--bare",action="store_true")
parser.add_argument("--avatar",action="store_true")
parser.add_argument("--hud",choices=["depot","race","finish"],help="HUD snapshot from hudTest.luau export")
parser.add_argument("--root",nargs=3,type=float,help="avatar root position at distance 0, default 11 studs ahead of camera at y=63")
parser.add_argument("--time",type=float,default=0,help="Pik and spark animation time")
parser.add_argument("--prefix",default="view")
args=parser.parse_args()
for point in (args.pos,args.target,args.root):
 if point: point[0]+=1080*(args.world-1)
subprocess.run(["../.tools/lune","run","export.luau",args.file,str(args.world)],check=True)
if not os.path.exists("ray.so") or os.path.getmtime("ray.so")<os.path.getmtime("ray.cpp"):
 subprocess.run("g++ -std=c++17 -ffast-math -O3 -shared -fPIC ray.cpp -o ray.so".split(),check=True)
draw=ct.CDLL('./ray.so').draw
draw.restype=None
draw.argtypes=[ct.c_int,ct.c_int,ct.c_float,ct.c_void_p,ct.c_int,ct.c_void_p,ct.c_void_p,ct.c_void_p]
data=json.load(open("scene.json"))
w,h=[i*args.ss for i in args.size]
def unit(a):return a/np.linalg.norm(a)
def render(dist):
 eye=np.array(args.pos)-[0,0,dist]
 root=np.array(args.root or [args.pos[0],63,args.pos[2]-11])-[0,0,dist]
 time=args.time
 fwd=unit(np.array(args.target)-np.array(args.pos))
 right=unit(np.cross(fwd,[0,1,0]))
 down=np.cross(fwd,right)
 cam=np.array([eye,right,down,fwd],np.float32)
 f=h*.5/tan(radians(args.fov*.5))
 rows=[]
 def add(kind,cf,size,color,material):
  rows.append([{'Ball':1,'Cylinder':2}.get(kind,0),int(material=="Neon"),*cf,*size,*color])
 for o in data["parts"]:add(*o)
 def rx(a):
  c,s=cos(a),sin(a)
  return np.array([[1,0,0],[0,c,-s],[0,s,c]])
 def ry(a):
  c,s=cos(a),sin(a)
  return np.array([[c,0,s],[0,1,0],[-s,0,c]])
 def rz(a):
  c,s=cos(a),sin(a)
  return np.array([[c,-s,0],[s,c,0],[0,0,1]])
 def piece(color,size,offset=(0,0,0),kind="Ball",spin=np.eye(3),mat=""):
  add(kind,[*(p+rot@offset),*(rot@spin).flat],size,list(bytes.fromhex(color)),mat)
 modern="v24" not in args.file
 if not args.bare and args.hud!="depot":
  for i,r in enumerate(data["items"]):
   if r['d']< -root[2]-1 or r['d']>162-root[2]:continue
   p=np.array([r['x'],r['y']+60+.25*sin(time*3+(i+1)*.58),-r['d']])
   if not modern:
    rot=ry(1.2+(i+1)*.24)
    piece("FF871F" if r["high"] else "FFB21F",[.48,2.25,2.25],kind="Cylinder")
    piece("FFFFFF" if r["high"] else "FFDB57",[.56,1.17,1.17],kind="Block",spin=rx(pi/4),mat="Neon")
    continue
   rot=ry(pi/2+sin(time*2.8+(i+1)*.42)*.74)@rz(.09)
   hi=r['high']
   size=1.22 if hi else 1
   piece('F25B46' if hi else 'ED8410',np.array([.37,2.1,2.1])*size,kind="Cylinder")
   piece('FFAB26' if hi else 'FFDA27',np.array([.42,1.85,1.85])*size,kind="Cylinder")
   piece('FFFDF3' if hi else 'FFF596',np.array([.48,.88,.88])*size,kind="Block",spin=rx(.785),mat="Neon")
   if hi:
    for side in (-1,1):
     piece('FFFDF3',[.22,.43,1.2],[0,.15,side*1.52],"Block",rx(-side*.28))
     piece('FFFDF3',[.21,.32,.74],[0,-.25,side*1.36],"Block",rx(-side*.28))
 if args.avatar and modern:
  p=root+[3.35,1.28+sin(time*3.1)*.27,.55]
  rot=rx(.08)@ry(-.24+.12*sin(time*2))@rz(sin(time*4)*.1)
  piece('FFDD37',[1.72,1.62,1.65])
  piece('FFF5C9',[1.33,.94,.98],[0,-.32,.37])
  piece('007EDA',[1.71,.14,1.22],[0,.59,.56])
  piece('22CEFF',[1.66,.78,1.67],[0,.65,0])
  piece('FFFDF3',[.24,.14,.24],[0,1.06,0])
  piece('FFFDF3',[.32,.32,.12],[0,.8,.76])
  piece('FF822B',[.43,.24,.35],[0,-.11,.85])
  for k in (-1,1):
   piece('262357',[.195,.275,.16],[k*.37,.12,.74])
   piece('FFFDF3',[.068,.07,.058],[k*.37-.02,.17,.81])
   piece('FF957F',[.21,.115,.14],[k*.57,-.085,.6])
   piece('FF9C21',[.33,.23,.47],[k*.31,-.74,.19])
   flap=rz(k*(sin(time*13)*.68+.17))
   piece('FFFDF3',[.87,.41,.69],np.array([k*.75,0,0])+flap@[.36*k,0,0],spin=flap)
 if args.avatar:
  def av(x,y,xsz,ysz,zsz,col,kind="Block"):
   add(kind,[*(root+[x,y-3,0]),*np.eye(3).flat],[xsz,ysz,zsz],col,"")
  skin=[255,196,120]
  av(0,4.6,1.52,1.44,1.48,skin,"Ball")
  av(0,3,2,2,1.1,[28,146,238])
  for k in (-1,1):
   av(1.48*k,3,.94,2,1,skin)
   av(.5*k,1,.97,2,1,[46,57,79])
  if modern:
   p=root+[0,0,.77]
   rot=np.eye(3)
   special=args.hud=="race"
   piece("F68E18" if special else "2453B5",[1.43,1.16,.52],kind="Block")
   piece("FFE257" if special else "27CAFF",[1.47,.65,.1],[0,.23,.26],"Block")
   piece("FFFDF3",[.92,.6,.08],[0,0,.33],"Block")
   for k in (-1,1):
    piece("262357",[.11,1.16,.08],[.59*k,0,.32],"Block")
    piece("FFDD37",[.18,.18,.06],[.59*k,-.18,.37],"Block")
    piece("FF586F",[.55,.06,.04],[.22*k,.12,.38],"Block",rz(.55*k))
    for j in range(3):
     wing=rz(-1.38*k)
     length=1.13-j*.21
     piece("FFFDF3" if j<2 else "78FFF5",[length,.18,.14],
           np.array([k*(.76+.12*j),.34,.12])+wing@[k*length/2,0,0],"Block",wing)
   if special:piece("56F7FF",[.33,.33,.28],[0,0,.44],"Block",rz(pi/4),"Neon")
 rows=np.array(rows,np.float32)
 img=np.empty((h,w,3),np.float32)
 depth=np.empty((h,w),np.float32)
 draw(w,h,f,cam.ctypes.data,len(rows),rows.ctypes.data,depth.ctypes.data,img.ctypes.data)
 out=Image.fromarray(np.clip(img,0,255).astype('uint8'))
 for txt,cf,sz,rgb in data['signs']:
  rot=np.array(cf[3:]).reshape(3,3)
  u,v,n=rot.T
  center=np.array(cf[:3])+n*sz[2]*.5-eye
  z=np.dot(center,fwd)
  if z<.5 or z>480 or np.dot(center,n)>0:continue
  font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',80)
  b=font.getbbox(txt)
  mask=Image.new("L",(b[2]-b[0],b[3]-b[1]))
  ImageDraw.Draw(mask).text((-b[0],-b[1]),txt,fill=255,font=font)
  ratio=min(.92*sz[0]/mask.width,.66*sz[1]/mask.height)
  proj=np.array([[f,0,w*.5],[0,f,h*.5],[0,0,1]])@cam[1:]@np.array([ratio*u,-ratio*v,center-ratio*(u*mask.width-v*mask.height)*.5]).T
  corners=proj@np.array([[0,mask.width,mask.width,0],[0,0,mask.height,mask.height],[1,1,1,1]])
  if min(corners[2])<.1:continue
  corners=corners[:2]/corners[2]
  x0,y0=np.maximum(0,np.floor(corners.min(axis=1)).astype(int))
  x1,y1=np.minimum([w,h],np.ceil(corners.max(axis=1)).astype(int))
  if x1<=x0 or y1<=y0:continue
  inv=np.linalg.inv(proj)@np.array([[1,0,x0],[0,1,y0],[0,0,1]])
  coeffs=tuple((inv/inv[2,2]).flat)[:8]
  mask=mask.transform((x1-x0,y1-y0),Image.Transform.PERSPECTIVE,coeffs,Image.Resampling.BICUBIC)
  yy,xx=np.ogrid[.5:y1-y0,.5:x1-x0]
  zbuf=1/(inv[2,0]*xx+inv[2,1]*yy+inv[2,2])
  alpha=np.where(depth[y0:y1,x0:x1]>zbuf-.06,np.asarray(mask),0).astype('uint8')
  out.paste(tuple(map(int,rgb)),(int(x0),int(y0)),Image.fromarray(alpha))
 if args.hud:
  from hud import draw_hud
  out=draw_hud(out,args.size,args.hud)
 path=f"{args.prefix}{dist:g}.png"
 out.resize(args.size,Image.Resampling.LANCZOS).save(path)
 print(path)
for dist in args.dist:render(dist)
