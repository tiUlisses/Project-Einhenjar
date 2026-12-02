"""Heads for the compact anime cast. The three paint planes remain independently editable."""
from functools import lru_cache
import math
import re
from PIL import Image, ImageDraw

SIZE=(56,55)
SS=4
CAST={
 'espadachim':('umber','espresso',('high','rope'),'steady'),
 'mago':('fair','copper',('curl','part'),'intense'),
 'arqueiro':('golden','ebony',('crop','braids'),'hawk'),
 'acolito':('bronze','silver',('wave','close'),'elder'),
 'atirador':('sienna','plum',('low','cascade'),'bold'),
}
# Warm direct light across the forehead; neighbouring buildings cool the shadow edge.
SKIN={
 'umber':('#55333c','#795041','#a4684d','#c88a60','#e1a477','#f5c38b','#7b4650'),
 'fair':('#794945','#a36757','#c68b6b','#ebb794','#f6cfaa','#ffe6bf','#b87970'),
 'golden':('#613b42','#85513e','#ad7351','#d49966','#eeb581','#f8d69a','#a45f55'),
 'bronze':('#5c3943','#805145','#a86f57','#c78a66','#e1a77b','#f5c493','#945b59'),
 'sienna':('#683b3d','#925441','#bb7850','#d99a64','#efb77d','#fad29a','#ad6460'),
}
HAIR={
 'espresso':('#261c29','#3a2532','#55323b','#704347','#965e52','#bc8768'),
 'plum':('#261c2a','#3c2635','#54323f','#724550','#93605e','#c08b73'),
 'ebony':('#24212a','#353039','#4a3a40','#654947','#866057','#ad8071'),
 'copper':('#462235','#703641','#9d4840','#c16748','#e08d56','#f2ae68'),
 'silver':('#51454e','#71646b','#918585','#b1a5a1','#d2c5b7','#f0e1c8'),
}
IRIS={'steady':('#4e3539','#91613e'),'intense':('#5b4842','#a2804f'),'hawk':('#52413f','#938254'),
      'elder':('#514747','#99806b'),'bold':('#56363b','#a36a3c')}
SUN=('#805c39','#bc894d','#f9ce77')
# Paths are in native pixels. Curves keep their corners after the single raster pass.
class Pen:
 def __init__(self, mirror=False):
  self.im=Image.new('RGBA',(SIZE[0]*SS,SIZE[1]*SS));self.d=ImageDraw.Draw(self.im)
  self.mirror=mirror
 def point(self,p):
  return (round((56-p[0] if self.mirror else p[0])*SS),round(p[1]*SS))
 def path(self,shape,fill=None,stroke=None,width=.8):
  tok=re.findall(r'[A-Za-z]|-?(?:\d*\.\d+|\d+)',shape);i=0;v=[];pos=(0,0)
  def pair():
   nonlocal i
   a=(float(tok[i]),float(tok[i+1]));i+=2;return a
  closed=False
  while i<len(tok):
   op=tok[i];i+=1
   if op=='M' or op=='L':
    pos=pair();v.append(pos)
   elif op in ('Q','C'):
    old=pos;b=pair();c=pair();d=pair() if op=='C' else None
    for j in range(1,8):
     t=j/7;s=1-t
     if d is None:p=tuple(s*s*u+2*s*t*w+t*t*y for u,w,y in zip(old,b,c))
     else:p=tuple(s**3*u+3*s*s*t*w+3*s*t*t*y+t**3*z for u,w,y,z in zip(old,b,c,d))
     v.append(p)
    pos=v[-1]
   elif op=='Z':closed=True
   else:raise ValueError(op)
  pts=[self.point(p) for p in v]
  if fill:self.d.polygon(pts,fill=fill)
  if stroke:self.d.line(pts+([pts[0]] if closed else []),fill=stroke,width=max(1,round(width*SS)),joint='curve')
 def line(self,pts,color,width=.8):self.d.line([self.point(v) for v in pts],fill=color,width=max(1,round(width*SS)),joint='curve')
 def dot(self,x,y,rx,ry,col,out=None,width=.55):
  a=self.point((x-rx,y-ry));b=self.point((x+rx,y+ry))
  self.d.ellipse((min(a[0],b[0]),min(a[1],b[1]),max(a[0],b[0]),max(a[1],b[1])),fill=col,outline=out,width=max(1,round(width*SS)))
 def end(self):
  # One filtered sample per pixel retains dark eyelids and fine rim light at map scale.
  return self.im.resize(SIZE,Image.Resampling.LANCZOS)

# View 0 south/front, 1 south-east, 2 east, 3 north-east, 4 back.
FACE=[
 'M17 25 Q17 16 24 14 Q32 12 38 17 Q41 20 40 28 L39 35 Q39 39 35 42 L31 45 Q28 47 25 45 L20 42 Q17 40 16 35 Q14 29 17 25 Z',
 'M17 23 Q20 15 29 15 Q38 14 41 21 L41 30 Q41 32 42.3 33.7 L40.4 35.2 Q40 40 36.5 43 L32 45.6 Q30.5 46.4 27 45 L21 41 Q17 38 15.7 34 Q14.4 29 17 23 Z',
 'M15 23 Q19 13 30 15 Q37 14 40 20 Q40 24 39.4 27 L39.2 30 Q39.5 31.8 42 33.6 L42.3 34.5 L39.9 35.6 L39 38 L38 38.8 Q38.7 41.5 37.3 43 L32.2 44.9 Q30.1 46.1 26 44.6 L20 40 Q15 36 15 32 Z',
 'M15 24 Q15 13 27 13 Q38 13 41 23 L40 33 L38 38 Q36 42 31 44 Q26 46 21 43 Q14 38 15 30 Z',
 'M16 23 Q16 13 28 13 Q39 13 40 25 L39 36 Q37 43 30 45 Q22 46 17 39 Q15 34 16 23 Z',
]
def anime_eye(p,x,y,w,h,skin,ir,mode,angle=0,far=False):
 # The near eye has a relaxed lower lid, a dark upper wedge and amber below the pupil.
 def q(pts):
  return [(x+w*a,y+h*b+angle*a) for a,b in pts]
 ox,oy=x,y
 if mode in ('hurt','dano','closed','blink'):
  p.line(q([(0,.45),(.3,.7),(.7,.65),(1,.22)]),'#493039',.95);return
 p.path('M%.2f %.2f Q%.2f %.2f %.2f %.2f Q%.2f %.2f %.2f %.2f Q%.2f %.2f %.2f %.2f Z'%tuple(z for pt in q([(0,.25),(.42,-.15),(1,.1),(1.04,.73),(.62,.98),(.14,1.05),(0,.25)]) for z in pt), '#f6dfbd')
 p.dot(x+w*.63,y+h*.47+angle*.63,w*.25,h*.49,ir[0])
 p.dot(x+w*.68,y+h*.74+angle*.68,w*.14,h*.17,ir[1])
 p.dot(x+w*.57,y+h*.35+angle*.57,w*.12,h*.30,'#392730')
 p.line(q([(-.14,.02),(.08,.2),(.38,-.02),(.73,-.055),(1,.14)]),'#402a33',1.22 if not far else .90)
 p.line(q([(.25,.96),(.57,.98),(.81,.85)]),skin[2],.49)
 p.dot(x+w*.51,y+h*.22+angle*.51,.66 if not far else .36,.64,'#fff9e7')
def face(p,k,view,phase):
 skin,hc,styles,who=CAST[k];c=SKIN[skin];h=HAIR[hc]
 p.path('M23 37 L34 37 L33 46 L35 48 Q29 51 22 47 Z',c[2],c[0],.65)
 p.path('M23 39 L32 40 Q33 45 28 47 L24 47 Z',c[1])
 p.path(FACE[view],c[3],c[0],.87)
 if view>=3:
  p.path('M17 30 Q27 23 39 29 L38 37 Q34 44 29 44 Q22 43 18 37 Z',c[1])
  if view==3:
   p.path('M34.1 27.7 Q38.2 26.9 39.5 30.3 Q40.9 33.0 39.5 35.7 L37.8 36.2 Q38.3 39.2 34.6 42 Q33.2 43.1 32.5 42.4 Q34.3 40.3 33.4 37.6 Q32.2 35.4 32.5 32.2 Q32.9 29 34.1 27.7 Z',c[2])
   p.dot(36,33.3,2.25,3.25,c[3],c[1],.64)
   p.path('M35 32.3 Q36.8 30.7 37.4 32.8 Q35.5 33.1 36.4 34.8',None,c[1],.62)
   if k in ('atirador','espadachim'):p.dot(36.2,36.7,1.0,1.52,SUN[1],c[0],.46)
  return
 p.path('M18 24 Q22 17 32 17 Q36 17 38 20 Q29 20 26 26 Q22 31 23 35 L21 37 Q23 41 28 43.8 L29 45 Q22 43 18 37 Q15 32 18 24 Z',c[2])
 if view!=0:
  p.path('M25 41 Q30 44 34 42.8 Q37 42 39 39 Q37.5 42.5 33 45 L30 45 L25 43 Z',c[2])
  p.dot(19.3,34.1,3.3,4.3,c[3],c[0],.66);p.path('M17.8 33.4 Q19 31.1 21.2 33.3 Q19.2 33.5 20.4 35.8',None,c[1],.85)
  if k in ('atirador','espadachim'):p.dot(19.4,38,1.35,1.85,SUN[1],c[0],.45);p.dot(19.1,38.1,.65,1.16,c[0]);p.dot(18.5,38,.38,.65,SUN[2])
 else:
  for ex in (15.7,40.2):
   p.dot(ex,33.4,1.85,3.3,c[2],c[0],.6)
  if k in ('atirador','espadachim'):
   for ex in (16.1,39.7):p.dot(ex,37,1.05,1.5,SUN[1],c[1])
 eyes=[[(18.9,30,6.1,4.0,-.6),(31.7,29.6,6.1,4.,-.1)],
       [(24.5,30,6.6,4.25,-.6),(36.6,29.3,3.5,3.65,-.25)],
       [(32.4,29.8,5.5,4,-.28)]][view]
 for j,(x,y,w,eh,ang) in enumerate(eyes):
  if who in ('elder','hawk','intense'):eh*=.78
  if who=='elder':y+=.7
  if phase in ('acao','acao2','combat','guarda','attack','focus'):ang+=(-.58 if view==0 and j==1 else .60)
  anime_eye(p,x,y,w,eh,c,IRIS[who],phase,ang,far=(view==1 and j==1))
  if not (view==1 and j==1 and who=='elder'):
   by=y-2.8
   p.path('M%.2f %.2f Q%.2f %.2f %.2f %.2f'%(x-.4,by+.4,x+w*.50,by-1.6,x+w*.9,by+[.5,.15,.65,-.2,0][list(CAST).index(k)]),None,h[2] if who=='elder' else h[1],.91 if who!='steady' else 1.2)
  if who=='elder':p.line([(x+.4,y+eh+1.4),(x+2.2,y+eh+1.8),(x+3.5,y+eh+1.2)],c[1],.65)
 if view==0:nx,ny=28.5,36.1;mx,my=27,40.3
 elif view==1:nx,ny=36,35.3;mx,my=32.8,39.8
 else:nx,ny=39.7,34.5;mx,my=35.8,39.1
 if view!=2:p.path('M%.2f %.2f L%.2f %.2f L%.2f %.2f'%(nx+.3,ny-1.6,nx-.8,ny,nx+.6,ny+.35),None,c[1],.59)
 p.dot(nx+.3,ny-.85,.52,.7,c[4])
 if who in ('bold','steady','hawk'):p.line([(mx-1.45,my-.15),(mx-.1,my+.42),(mx+1.2,my+.14),(mx+1.85,my-.4)],c[0],.67)
 else:p.line([(mx-1.4,my),(mx+.8,my-.13),(mx+1.55,my+.1)],c[0],.68)
 p.line([(mx-.3,my+1.28),(mx+.88,my+1.2)],c[4],.64)
 if who=='elder':
  p.path('M%.2f %.2f Q%.2f %.2f %.2f %.2f'%(mx-4,my-1.6,mx-.8,my-3.4,mx+1.7,my-1.5),None,h[3],1.1)
  p.line([(mx-2,43),(mx+1,43)],h[3],1)
 elif view!=2:
  p.dot(nx-8.6,ny+.35,1.15,.65,c[6]);p.dot(nx-5.3,ny+.16,.6,.36,c[4])

def lock(p,xy,rx,ry,pal,glow=True,turn=.0):
 x,y=xy;c=pal;t=turn
 # One sculpted curl, lighter on the crown with a curved tuck in the low outer edge.
 p.path(f'M{x-rx} {y+ry*.12} Q{x-rx*.96} {y-ry*.91} {x+rx*.02} {y-ry} Q{x+rx*.82} {y-ry*.98} {x+rx} {y-ry*.15} Q{x+rx*1.08} {y+ry*.62} {x+rx*.32} {y+ry} Q{x-rx*.38} {y+ry*1.12} {x-rx*.83} {y+ry*.72} Q{x-rx} {y+ry*.52} {x-rx} {y+ry*.12} Z',c[2],c[0],.58)
 p.path(f'M{x-rx*.91} {y+ry*.22} Q{x-rx*.92} {y-ry*.58} {x-rx*.15} {y-ry*.77} Q{x+rx*.41} {y-ry*.91} {x+rx*.72} {y-ry*.51} Q{x+rx*.03} {y-ry*.62} {x-rx*.27} {y-ry*.34} Q{x-rx*.63} {y-ry*.15} {x-rx*.91} {y+ry*.22} Z',c[3])
 p.path(f'M{x+rx*.90} {y+ry*.05} Q{x+rx*.87} {y+ry*.88} {x+rx*.1} {y+ry*.91} Q{x-rx*.30} {y+ry*.91} {x-rx*.47} {y+ry*.62} Q{x+rx*.1} {y+ry*.66} {x+rx*.29} {y+ry*.32} Q{x+rx*.43} {y+ry*.01} {x+rx*.07} {y+ry*.08}',None,c[1],.55)
 if glow:p.path(f'M{x-rx*.60+t} {y-ry*.46} Q{x-rx*.36+t} {y-ry*.71} {x+rx*.03+t} {y-ry*.68}',None,c[4],.7)
def ribbon(p,x,y,pal):
 p.path(f'M{x} {y} Q{x-5} {y+2} {x-8} {y+6} Q{x-5} {y+5} {x-5} {y+7} Q{x-2} {y+5} {x+1} {y+1} Z',pal[1],pal[0],.6)
 p.path(f'M{x+1} {y+1} Q{x-2} {y+5} {x-2} {y+9} L{x+.6} {y+7} Q{x+2} {y+8} {x+3} {y+8} Q{x+1} {y+5} {x+2} {y+1} Z',pal[1],pal[0],.6)
 p.line([(x-.5,y+.6),(x-3,y+3.2),(x-5,y+4.5)],pal[2],.65)
def braid(p,x,y,sg,n,c):
 for i in range(n):
  xx=x+sg*(i*.46+math.sin(i*.72)*1.4);yy=y+i*1.85;r=2.5-i*.10
  p.path(f'M{xx-r} {yy} Q{xx-r*.7} {yy-1.65} {xx+.3} {yy-.75} L{xx+r} {yy+.5} Q{xx+.8} {yy+3} {xx-.65} {yy+2.55} Z',c[2],c[0],.55)
  p.line([(xx-r+.6,yy),(xx-.1,yy+1.1)],c[4],.64)
 p.dot(xx,yy+2.5,1.65,.8,SUN[1],SUN[0],.43)
 p.path(f'M{xx-1.4} {yy+3} Q{xx} {yy+4} {xx-1.4} {yy+7} Q{xx+2.8} {yy+5} {xx+1.5} {yy+3} Z',c[2],c[0],.56)
def textured_bun(p,x,y,c,large=False):
 rr=1.02 if large else .84
 for dx,dy,r in [(-2.9,-3.4,3.8),(1.2,-4.5,4.4),(4.6,-2,3.4),(-4.0,.4,4.2),(-2.6,3.3,3.7),(1.4,3.4,4.3),(3.5,.6,4.3),(0,-.4,4.4)]:
  lock(p,(x+dx*rr,y+dy*rr),r*rr,r*.82*rr,c,glow=((dx+dy)<1))
def hair_planes(front,back,k,view,cut):
 c=HAIR[CAST[k][1]];mode=CAST[k][2][cut];mirror=front.mirror
 # The root of each updo shifts all the way from near temple to nape on the reverse cycle.
 rootx={0:17,1:15,2:14,3:20,4:28}[view]
 if mode=='high':
  textured_bun(back,rootx+1,12,c,True);ribbon(back,rootx-1,15,SUN)
 if mode=='low':textured_bun(back,rootx-1,32.5,c,True)
 if mode in ('rope','braids'):
  braid(back,16 if view!=2 else 17,31,-1,7 if mode=='rope' else 6,c)
  if mode=='braids' or view>=3:braid(back,38 if view!=2 else 25,31,1,6,c)
 if mode=='cascade':
  for x,y,r in [(15,25,5.1),(14,31,4.6),(15,36,4.7),(17,40,3.9),(20,42,3.5),(24,39,4),(33,39,4),(38,36,4),(41,32,3.6)]:
   lock(back,(x,y),r,r*1.1,c,glow=(x<22))
 if mode=='part':
  p=back
  p.path('M14 21 Q16 15 27 15 Q40 14 41 26 L40 33 Q40 38 42 42 L38 41 Q39 44 37 46 Q37 43 32 43 L26 46 L27 42 L22 44 L17 46 Q17 42 13 41 Q16 34 14 28 Z',c[2],c[0],.9)
  p.path('M17 27 Q17 34 15 39 Q19 37 21 31',None,c[3],1.1)
 cap=front
 if view==3:
  # The nape and ear rotate out of the hair mass before the back view.
  cap.path('M12 29 Q10 18 16 13 Q20 8 28 8.9 Q37 9.4 40 17 Q42.5 21.5 40.6 27.1 L39.5 31.4 Q37.6 29.2 36.8 28.5 Q34.9 29.7 35.6 33.9 Q35.8 36.2 33.7 36.3 L32.2 35.3 Q30.6 38.5 27.6 39.3 L26.5 38 Q23.2 41.3 19.2 40.3 L17.4 38.2 Q13.1 36 12 29 Z',c[2],c[0],.95)
  cap.path('M12.8 24.1 Q13.4 17.1 20.3 12.3 Q25.6 9 32.3 11.5 Q23.7 11.6 17.7 18.4 Q14.8 20.6 12.8 24.1 Z',c[3])
  cap.path('M13 28 Q15.1 32.9 19.6 34.4 Q24.4 36.9 31.8 31.5 Q33.5 30.1 35.2 28.7 Q32.8 35.6 28 37.6 L26.9 36.8 Q22.7 40.5 19 38.1 Q15 36.4 13 31.8 Z',c[1])
  if mode in ('curl','crop','close','cascade'):
   for j,(x,y,r) in enumerate([(13,25,3.1),(12.8,20,3.6),(15.2,15.4,4),(20.2,11.6,4),(26.6,10.3,4.),(33,12.1,3.9),(37.3,15.3,3.4),(39.0,20.3,3.),(34,27.4,3.2),(30.7,31.8,3.8),(23.7,34.9,3.6),(17,33.8,3.3)]):
    size=r*(.65 if mode=='close' else 1)
    lock(cap,(x,y),size,size*.82,c,glow=(x<32 and j%3!=2))
   cap.path('M30 19 Q34.5 17.4 38.8 22 Q39.8 24 38.9 25.5 Q38.7 22.9 35.3 21.6 Q32.4 20.9 30 19 Z',c[3])
  else:
   cap.path('M14.8 23.4 Q17.3 16 25.6 12.9 Q29.2 11.6 32.1 12.1',None,c[4],1.0)
   cap.path('M16.1 27.6 Q20.1 19.3 28.3 16 Q33.4 14.5 37.8 17',None,c[3],1.3)
   cap.path('M17.4 31.1 Q24.3 29.1 30.2 22.6 Q33.3 19.4 37.8 19.8',None,c[1],.85)
   cap.path('M18.9 31.4 Q24.3 28.5 27.5 25.5',None,c[3],.8)
  if mode in ('low','high'):
   bx,by=(19,32) if mode=='low' else (22,12)
   textured_bun(cap,bx,by,c,mode=='high')
   if mode=='high':ribbon(cap,bx-3,by+4,SUN)
   else:cap.path('M23.2 29.2 Q24 31.4 22.7 33.2',None,SUN[1],1.1)
  return
 if view==4:
  cap.path('M13.2 30 Q12 22 15 16 Q18 10 26 9.2 Q34 8 39 13 Q44 18 43 26.5 Q42.8 31 40 35 L39 38 L36 36.8 Q34 39 33 40 L31.2 38.8 Q27 42 23 40.2 L21.5 41 L20 38 Q15.3 37 14 33 Z',c[2],c[0],.95)
  cap.path('M14 26 Q14 17 20 13 Q26 9 32 11 Q33 11 35 12.5 Q27 11 21 16 Q17 19 14 26 Z',c[3])
  cap.path('M16 31 Q22 38 30 33 Q36 30.4 41 25 Q41.3 33.5 37.5 36.5 L36 36 L33 39.1 L31.5 38 Q25 41 22 38.5 Q18 38 16 35 Z',c[1])
  if mode=='close':
   for j,(x,y) in enumerate([(15,25),(15,21),(17,17),(20,13),(25,11),(31,11),(36,13),(40,16),(41,21),(40,25)]):lock(cap,(x+1,y+1),2.5,2.3,c,glow=j<6)
  elif mode in ('curl','crop','cascade'):
   for j,(x,y,r) in enumerate([(15,24,3.2),(16,18,3.1),(19,14,3.9),(26,11,4.0),(31,11.2,4),(37,14,4),(40,20,4),(41,25,3),(38,30,4),(34,34,3.2),(28,36,3.7),(21,35,3.3),(18,32,3)]):
    lock(cap,(x,y),r,r*.83,c,glow=(x+y)<52)
  else:
   for j in range(4):
    xx=15+j*5; yy=18-abs(2-j)
    cap.path(f'M{xx} {yy+6} Q{xx+1} {yy+.4} {xx+7} {yy-3}',None,c[3 if j%2 else 4],.85)
    cap.path(f'M{xx+1} {30+j%2} Q{xx+5} {34+j%2} {xx+11} {28+j%2}',None,c[1],.81)
  if mode in ('low','high') and view==4:
   textured_bun(cap,28,32 if mode=='low' else 12,c,True)
   if mode=='high':ribbon(cap,25,16,SUN)
  if mode=='close':cap.path('M21 36 Q27 38 33 36',None,c[3],.85)
  return
 # Sculpted crown and fringe. The nose must remain visible in profile.
 if view==2:
  front.path('M12 28 Q10 17 20 11 Q27 7.6 34 11 Q40 13 41.5 18 Q43 21 40 24 Q38 22 36 22 L33 24 Q33 22 33 20 Q29 23 26 27 L23 29.5 Q23.2 26 24 24 Q21 27 19.5 31.5 Q18.2 29.5 15.9 31 L15 34 Q12 32 12 28 Z',c[2],c[0],.9)
 elif view==0:
  front.path('M12.5 29 Q11 19 17 13.5 Q21 9.4 27 9 Q37 9 41 16 Q44 21 42 27 Q42 29 40.5 32 L39.2 30 L38 26 Q35 26 32 21.5 Q32 24 33.3 25.6 Q29 24 27 20.8 Q24 25 21 26.2 L22 23 Q19 25 17.3 28.8 L16 33 Q13 32 12.5 29 Z',c[2],c[0],.9)
 else:
  front.path('M11.8 28 Q11 21 14 16 Q18 10 25 9.5 Q32 8 37 11.9 Q41.5 14 42.5 20 Q43 22 40.8 24 L39.0 21.6 Q38 19.7 35.7 20 Q34.4 23 31 25 Q31.3 23.5 31.4 21.9 Q29.5 25.3 25.2 27.5 L25.6 25 Q22 27.1 20.9 30.3 L20.4 32 Q18.9 29.8 18.3 29 Q17 28.7 16.2 30.4 L15 34 Q12.7 32.8 11.8 28 Z',c[2],c[0],.9)
 if mode in ('low','high','rope','part','wave','braids'):
  front.path('M13.4 24.5 Q14 18.6 18.4 15 Q22 11.6 29.6 10.6 Q26.6 13.4 20.2 16.8 Q15.4 20.2 13.4 24.5 Z',c[3])
  front.path('M16 20.2 Q19.3 15.1 25.2 13.2',None,c[4],.97)
  front.path('M18.2 19 Q20.1 16.9 23.2 16',None,c[5],.49)
  front.path('M14.3 25.8 Q18.1 26 21.6 22.8 Q25.5 19 31.7 18 Q27.6 19.9 23.4 24.4 Q18 30.5 15 29.4',None,c[1],1.0)
  front.path('M19 24 Q23 22 27.4 17.6 Q32.5 12.2 36.9 13.5',None,c[3],1)
  front.path('M28.2 16.8 Q31.6 13.8 34.2 14.2',None,c[4],.8)
  front.path('M34.6 15.8 Q38.1 14.2 40.7 18.7',None,c[3],1.1)
  if mode in ('low','high','rope'):
   if mode in ('low','high'):
    # Interlocking swept waves catch separate bands of light, as on the approved curls.
    for j,(xx,yy,ang) in enumerate([(14.9,19.8,.4),(17.3,15.9,.7),(21.2,13.0,.5),(25.8,11.6,.2),(30.5,11.7,-.2),(34.8,13.7,-.3)]):
     front.path(f'M{xx-2} {yy+2} Q{xx-2.8} {yy-.25} {xx-.5} {yy-1.35} Q{xx+1.5} {yy-2.15} {xx+3.4} {yy-.5} Q{xx+1.3} {yy-.54} {xx+.3} {yy+.6} Q{xx-.8} {yy+1.6} {xx-2} {yy+2} Z',c[3],c[1],.46)
     if j in (1,2,4):front.path(f'M{xx-1.3} {yy+.45} Q{xx-.4} {yy-1.2} {xx+1} {yy-1}',None,c[4],.8)
    front.path('M26.5 18.3 Q27.4 15.4 30.5 15.2 Q32.6 15.4 32.5 17.8 Q31.6 16.8 30 17.1 Q28.1 18.1 26.5 18.3 Z',c[3],c[1],.55)
    if mode=='low':front.path('M13.5 27 Q13.0 29 14 30.7',None,SUN[1],.8)
   for j,(xx,yy) in enumerate([(17.7,18.1),(21.9,16),(27,13),(32.3,12.7)]):
    front.path(f'M{xx-1} {yy+.7} Q{xx-.2} {yy-1.3} {xx+2.1} {yy-1.3} Q{xx+3.9} {yy-1.4} {xx+3.8} {yy+.5}',None,c[3 if j%2 else 4],.75)
   # A tapered curl crosses the ear rather than covering the eyes.
   front.path('M21.5 24.9 Q18.5 27.5 19.7 30.4 Q21.5 33 20.5 34.9 Q19.7 36.2 18.5 36.6 Q19.8 35 19.7 34.4 Q18.9 32.7 17.9 31.6 Q16.8 28.6 19.2 25.6 Z',c[2],c[0],.65)
   if view!=0:front.path('M38.3 17.6 Q43 16.6 43.8 21.4 Q44.3 23.5 42.7 25.8 Q41.1 27.9 42.1 29.2 Q43.9 31.2 42.0 33.1 Q43 31.0 41.6 30 Q39.6 28.3 41.7 25 Q43.8 21.1 40.1 19.7 Z',c[2],c[0],.6)
  if mode=='high':ribbon(front,16,15.3,SUN);front.path('M15.2 16 Q18 13 20 13.3',None,SUN[2],1.15)
  if mode=='braids':front.path('M13.9 23.5 Q16.5 15.5 22 13.1 Q30 10.3 35.7 12',None,'#78815b',1.6)
  if mode=='wave':
   front.path('M17.1 23.8 Q19 17.5 25.7 14 Q31.5 11 35.6 13.1 Q29.4 13 23.7 17.4 Q20.4 19.4 17.1 23.8 Z',c[4])
   front.path('M15.5 26 Q16.6 21 19.3 19.6',None,c[5],1.1)
  if mode=='part':
   front.path('M32.7 12.4 Q40.6 12.7 42.7 20.5 Q43.6 26.8 41.6 29 Q41.7 26 39.6 24.6 Q37.3 22.4 37.6 18.7 Q36.7 15 32.7 12.4 Z',c[2],c[0],.65)
 else:
  seq=[(12.8,24.3,3.3),(13.7,19.8,3.8),(16.2,16.0,4.2),(21.1,12.5,4.5),(26.5,11.2,4.),(31.7,12.1,4.1),(36.4,13.5,3.8),(39.2,17,3.3),(39.7,20.8,2.7),(17.0,23.7,3.5),(20.2,20.7,3.5),(24.3,17.7,3.3),(29,14.1,2.9)]
  if mode=='close':
   seq=[(x+1,y+1,r*.66) for x,y,r in seq]
  for j,(xx,yy,rr) in enumerate(seq):
   lock(front,(xx,yy),rr,rr*.83,c,glow=(xx<32 or not mirror))
  if mode=='cascade':
   for xx,yy,rr in [(13.3,28,3.2),(15,31,3.1),(16.2,33,2.5),(39.7,21.8,2.6)]:
    lock(front,(xx,yy),rr,rr*1.05,c)
  if mode=='crop':front.path('M13.0 20.3 Q18.6 13.4 27.7 12.6',None,'#839069',1.4)

@lru_cache(maxsize=512)
def head(class_id,direction_index,hair_index,phase='normal'):
 if class_id not in CAST:raise KeyError(class_id)
 if direction_index not in range(8) or hair_index not in (0,1):raise ValueError('Vista ou penteado inválido')
 mirror=direction_index in (3,4,5);view=(2,1,0,1,2,3,4,3)[direction_index]
 skin,back,front=(Pen(mirror) for _ in range(3))
 state=phase if isinstance(phase,str) else 'normal'
 face(skin,class_id,view,state)
 hair_planes(front,back,class_id,view,hair_index)
 return skin.end(),back.end(),front.end()

# Pixel-painted plates sampled from the approved original artwork for the two hero diagonals.
# Every plate is a native transparent 56x55 cell. The forehead and neck continue under a replacement cut.
from pathlib import Path as _Path
_PLATES = _Path(__file__).resolve().parent / 'matrizes-rostos'
_drawn_head = head

@lru_cache(maxsize=24)
def _painted(class_id):
 layers=[]
 for i in range(3):
  with Image.open(_PLATES/f'{class_id}-{i}.png') as source:
   layers.append(source.convert('RGBA'))
 return tuple(layers)

@lru_cache(maxsize=512)
def head(class_id,direction_index,hair_index,phase='normal'):
 if direction_index not in (1,3):
  return _drawn_head(class_id,direction_index,hair_index,phase)
 if hair_index not in (0,1):raise ValueError('Penteado inválido')
 skin,under,over=_painted(class_id)
 if hair_index:
  _,under,over=_drawn_head(class_id,1,1,phase)
  # Align the alternative hairline to each person's traced temple.
  drop={'espadachim':2,'mago':0,'arqueiro':2,'acolito':0,'atirador':1}[class_id]
  def shifted(layer):
   out=Image.new('RGBA',SIZE);out.alpha_composite(layer,(1,drop));return out
  under,over=shifted(under),shifted(over)
 if direction_index==3:return tuple(l.transpose(Image.Transpose.FLIP_LEFT_RIGHT) for l in (skin,under,over))
 return skin,under,over


# All directions resolve to the same painted master. Each cel keeps identical skin
# bytes for interchangeable cuts. Run girar_rostos.py to reconstruct this folder.
@lru_cache(maxsize=80)
def _cel(class_id, direction_index, hair_index):
 folder=_PLATES.parent/'giro-rostos'
 out=[]
 for index in range(3):
  with Image.open(folder/f'{class_id}-{direction_index}-{hair_index}-{index}.png') as source:
   out.append(source.convert('RGBA'))
 return tuple(out)

def head(class_id,direction_index,hair_index,phase='normal'):
 if class_id not in CAST:raise KeyError(class_id)
 if direction_index not in range(8) or hair_index not in (0,1):raise ValueError('Vista ou penteado inválido')
 return _cel(class_id,direction_index,hair_index)
