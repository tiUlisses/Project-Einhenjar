"""Peças de tecido e couro derivadas do estudo compacto aprovado da Atiradora.
Cada peça tem eixo e pivôs próprios, guardados em pivos.json. A aplicação do
tecido acompanha os membros da matriz e preserva as transparências e pregas.
"""
from functools import lru_cache
from pathlib import Path
from math import hypot
import json
from PIL import Image, ImageColor
BASE=Path(__file__).parent/'matrizes-anatomia'
ANCHORS=json.loads((BASE/'pivos.json').read_text())
@lru_cache(80)
def tile(name,palette):
 im=Image.open(BASE/(name+'.png')).convert('RGBA')
 if palette is None:return im
 # Reaproveita a distribuição de sombra e os pequenos reflexos da prega.
 ramp=[ImageColor.getrgb(c) for c in palette]
 levels=([42,80,122,170] if name.startswith('calca') else [65,114,169,217] if name.startswith('manga') else [64,108,156,200])
 def paint(px):
  r,g,b,a=px
  if not a:return (0,0,0,0)
  y=r*.35+g*.5+b*.15
  if y<levels[0]: i=0;t=0
  elif y>=levels[-1]:i=2;t=1
  else:i=next(j for j in range(3) if y<levels[j+1]);t=(y-levels[i])/(levels[i+1]-levels[i])
  return (*[round(ramp[i][j]*(1-t)+ramp[i+1][j]*t) for j in range(3)],a)
 im.putdata(list(map(paint,im.getdata())));return im
def paint(canvas,name,start,end,span_scale,palette=None,mirror=False):
 image=tile(name,tuple(palette) if palette else None)
 ax,ay=ANCHORS[name]['a'];bx,by=ANCHORS[name]['b'];sx,sy=start;ex,ey=end
 u,v=bx-ax,by-ay;ln=max(.1,hypot(u,v));u,v=u/ln,v/ln
 q,r=ex-sx,ey-sy;dl=max(1.,hypot(q,r));q,r=q/dl,r/dl
 along=dl/ln;across=span_scale/ANCHORS[name]['s']*(-1 if mirror else 1)
 # Extrai uma parte em resolução dupla no raster do membro.
 target_w,target_h=canvas.surface.size;unit=target_w/128.
 m00=(u*q/along+v*r/across)/unit;m01=(u*r/along-v*q/across)/unit
 m10=(v*q/along-u*r/across)/unit;m11=(v*r/along+u*q/across)/unit
 C=ax-m00*sx*unit-m01*sy*unit;F=ay-m10*sx*unit-m11*sy*unit
 # Limite as amostras aos quatro cantos da peça transformada.
 ts=[]
 for x,y in [(0,0),(image.width,0),(0,image.height),(image.width,image.height)]:
  x-=ax;y-=ay;ao=(x*u+y*v)*along;co=(-x*v+y*u)*across
  ts.append(((sx+ao*q-co*r)*unit,(sy+ao*r+co*q)*unit))
 left=max(0,int(min(x for x,_ in ts))-3);right=min(target_w,int(max(x for x,_ in ts))+4)
 top=max(0,int(min(y for _,y in ts))-3);bottom=min(target_h,int(max(y for _,y in ts))+4)
 if right<=left or bottom<=top:return
 aff=(m00,m01,C+left*m00+top*m01,m10,m11,F+left*m10+top*m11)
 warped=image.transform((right-left,bottom-top),Image.Transform.AFFINE,aff,Image.Resampling.BICUBIC)
 canvas.surface.alpha_composite(warped,(left,top))
