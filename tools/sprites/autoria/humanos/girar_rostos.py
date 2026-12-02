"""Giro pintado por projeção de partes dos rostos aprovados, em células de 56 por 55."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageChops
import sys
from functools import lru_cache
M=Path(__file__).parent/'matrizes-rostos'
G=Path(__file__).parent/'giro-rostos'
S=(56,55)
I=Image.Resampling.BICUBIC
def layer():return Image.new('RGBA',S)
def cut(im,pts):
 mask=Image.new('L',(224,220));ImageDraw.Draw(mask).polygon([(round(x*4),round(y*4)) for x,y in pts],fill=255)
 if im.size!=S:raise ValueError(im.size)
 result=im.copy();result.putalpha(ImageChops.multiply(im.getchannel('A'),mask.resize(S,Image.Resampling.LANCZOS)))
 return result
def box(im,xy):return cut(im,[(xy[0],xy[1]),(xy[2],xy[1]),(xy[2],xy[3]),(xy[0],xy[3])])
def warp(im,x=0,y=0,sx=1,sy=1,sh=0):return im.transform(S,Image.Transform.AFFINE,(1/sx,-sh/(sy*sx),(y*sh/sy-x)/sx,0,1/sy,-y/sy),I)
def patch(im,src,dst):
 x,y,X,Y=src;a,b,A,B=dst
 return warp(box(im,src),a-x*(A-a)/(X-x),b-y*(B-b)/(Y-y),(A-a)/(X-x),(B-b)/(Y-y))
def mirrored(im):return im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
def assembly(*layers):
 a=layer()
 for entry in layers:a.alpha_composite(entry)
 return a
def painted(k):
 return tuple(Image.open(M/f'{k}-{i}.png').convert('RGBA') for i in range(3))
# Landmark locations in the independent paint layers. Midline at the near cheek is used
# to reconstruct the two eyes while retaining the genuine eyelash and iris shapes.
LAND={
 'atirador':(36.7,20.7, (4,26,17,45),(12,11,33,24),(39,19,48,45)),
 'espadachim':(39.0,20,(1,0,24,29),(16,17,34,30),(41,19,49,46)),
 'mago':(36.5,20,(7,18,20,35),(17,11,34,26),(36,12,46,29)),
 'arqueiro':(38.5,21,(3,29,20,44),(13,12,31,24),(41,21,48,46)),
 'acolito':(37.5,20,(7,19,22,41),(13,12,32,25),(38,15,46,31))}
def recolour(im,gain):
 r,g,b,a=im.split()
 def p(c,v):return c.point(lambda t:max(0,min(255,round(t*v))))
 return Image.merge('RGBA',(p(r,gain),p(g,gain),p(b,gain),a))
def frontal_skin(s,x):
 # Center seam deliberately coincides with the nose; the second eye is reflected from the near one.
 # Center a measured face midline for each scanline, including the original jaw taper.
 main=layer()
 for y in range(s.height):
  mid=x if y<36 else x-(min(10,y-36)*.48)
  row=s.crop((0,y,s.width,y+1))
  scale=.88 if y>40 else .82
  moved=row.transform((56,1),Image.Transform.AFFINE,(1/scale,0,mid-28.35/scale,0,1,0),I)
  main.paste(moved.crop((0,0,29,1)),(0,y))
 a=main
 b=mirrored(a);b=recolour(b,.96);out=assembly(b,a)
 # Repaint the nose and the closed mouth from their original pixels.
 nose=patch(s,(x-1.8,36,x+1.8,40),(26.3,36.3,29.1,40.3))
 mouth=patch(s,(x-5.7,39,x+1,43.1),(24.4,39.8,31.5,43.4))
 return assembly(out,nose,mouth)
def profile_skin(s,x):
 # Narrow cheek, retain the genuine near eye; erase the distant eye by cropping along the bridge.
 part=cut(s,[(7,11),(35,11),(39.7,19),(39.8,26),(x+.1,29.2),(x+.1,34),(x+1.1,37),(x+2.2,38.4),(x+1,39.5),(x+.8,42.2),(x-2.5,45.8),(x-4,46.8),(36,51),(12,51)])
 return warp(part,8.8,0,.86,1)
def back_skin(s):
 # Actual neck skin gains slightly cooler reflected light under the nape.
 return recolour(assembly(box(s,(19,41,36,53)),patch(s,(22,36,30,42),(21,35,37,45))),.91)
def crown_cap(h,k,target, gain=1, tex=0):
 x,eye,bun,texbox,wisp=LAND[k]
 # Use the upper curls/crown of the same hairstyle. Real pigment and highlight clusters
 # are propagated down the back by curved overlap rather than stamped vector ellipses.
 segment=patch(h,texbox,target)
 return recolour(segment,gain)
def back_hair(h,k,angle):
 x,eye,bun,tex,wisp=LAND[k]
 im=layer()
 if k in ('atirador','espadachim'):
  im=assembly(
   crown_cap(h,k,(12,11,43,30),.99),crown_cap(h,k,(12.5,21,44,40),.87),
   crown_cap(h,k,(12,14,40,31),.98),crown_cap(h,k,(14,10,39,27),1),
   crown_cap(h,k,(18,21,40,39),.90))
 elif k in ('mago','acolito','arqueiro'):
  im=assembly(crown_cap(h,k,(11,10,44,31)),crown_cap(h,k,(11,17,44,38),.94),
              crown_cap(h,k,(13,23,43,43),.88),crown_cap(h,k,(13,11,40,31)))
 # Softer hair shape; additional exposed strands are layered separately after mask.
 mask=[(13,39),(12,35),(11,30),(11,24),(12,19),(14,15),(18,12),(22,10),(27,9),(30,9),(35,10),(40,13),(43,18),(44,24),(44,31),(43,35),(40,39),(37,41),(33,42),(27,43),(21,42),(16,40)]
 im=cut(im,mask)
 # Feather the overlapping paint patches to a single continuous, rounded silhouette.
 # A midtone painted undercoat covers sampling vacancies between curl lobes.
 from PIL import ImageStat
 rgb=ImageStat.Stat(h.convert('RGB'),h.getchannel('A')).mean
 tone=tuple(max(0,int(n*.80)) for n in rgb)
 contour=Image.new('L',(112,110));q=ImageDraw.Draw(contour);q.ellipse((24,20,86,80),fill=255)
 contour=contour.resize(S,Image.Resampling.LANCZOS)
 under=Image.new('RGBA',S,(*tone,255));under.putalpha(contour)
 orig=assembly(under,im)
 feather=Image.new('L',(56,55));ImageDraw.Draw(feather).ellipse((12,10,43,40),fill=255)
 # Alpha at the crown sides slowly resolves into individual edge pixels.
 orig.putalpha(ImageChops.multiply(orig.getchannel('A'),feather.filter(ImageFilter.GaussianBlur(.55))))
 im=orig
 if k in ('atirador','espadachim'):
  bu=patch(h,bun,(20,28,35,45) if k=='atirador' else (18,4,38,22))
  if angle==3:bu=warp(bu,-4,0)
  im=assembly(im,bu)
 if k=='arqueiro':
  flap=patch(h,(7,23,19,33),(13,26,24,41))
  im=assembly(im,flap)
 if angle==3:
  # Rightmost temple, ear and curl turn past the hair mass on the reverse three-quarter.
  edge=patch(h,wisp,(37,20,45,42)); im=assembly(warp(im,-2,0,.97),edge)
 return im
def frontal_hair(h,k):
 x,eye,bun,tex,wisp=LAND[k]
 # Tilt the main fringe to follow the viewer-facing brow. A separate wisp frames the far temple.
 a=warp(h,2.5,0,.87)
 # Fold the near-side lock inward only, preserve the bun on its actual side.
 t=patch(h,wisp,(36,21,44,42))
 side=patch(h,bun,(8,24,19,44) if k=='atirador' else (7,4,23,21) if k=='espadachim' else (10,16,20,35))
 rim=patch(h,tex,(15,11,36,25))
 top=assembly(side,rim,a,t)
 # restore the far cheek opening when the hairline of the original oblique pose runs lower.
 return top
def profile_hair(h,k):
 x,eye,bun,tex,wisp=LAND[k]
 base=warp(h,2.4,0,.96)
 # Extend a rear crown plane over the far eye: a profile shows only the near eyebrow.
 rear=crown_cap(h,k,(10,11,30,27))
 return assembly(rear,base)
def under_temple(h,s,k,angle):
 # Reverse shows the ears and shade under the jaw before the face turns away.
 ear_src={'atirador':(17,32,24,42),'espadachim':(17,32,24,42),'mago':(18,32,23,40),
          'arqueiro':(20,32,25,40),'acolito':(17,32,23,42)}[k]
 ear=patch(s,ear_src,(35,32,41,42));return assembly(back_skin(s),ear)
def cachos_atiradora(h):
 _, _, coque, textura, mecha = LAND['atirador']
 franja = cut(h,[(10,22),(14,14),(22,8),(37,7),(44,14),(46,23),(45,34),(39.5,27),(37,23),(32,23),(26,26),(21,30),(17,33),(13,35)])
 cacho = cut(h,[(3,29),(6,26),(12,26),(15,30),(16,36),(12,42),(8,44),(4,43),(2,40)])
 posterior = assembly(patch(cacho,coque,(8,22,19,36)),patch(cacho,coque,(9,30,19,42)),
     patch(cacho,coque,(13,34,22,44)),patch(cacho,coque,(39,31,46,42)),patch(cacho,coque,(40,24,46,35)))
 anterior = assembly(franja,patch(h,textura,(14,9,36,23)),patch(h,mecha,(37,21,44,36)))
 return assembly(posterior,anterior)

def partes_atiradora(direcao, corte):
 nomes = {0: 'L', 2: 'S', 4: 'L', 5: 'NE', 6: 'N', 7: 'NE'}
 vista = nomes[direcao]
 pasta = M / 'atiradora-giro'
 arquivos = (f'{vista}-pele.png', f'{vista}-c{corte}-posterior.png', f'{vista}-c{corte}-anterior.png')
 planos = []
 for nome in arquivos:
  with Image.open(pasta / nome) as original:
   plano = original.convert('RGBA')
  planos.append(mirrored(plano) if direcao in (4,5) else plano)
 return tuple(planos)

def corte_intercambiavel(classe, direcao):
 """Monta o corte secundário usando o contorno autoral de cada vista e a pele aprovada."""
 from rostos import _drawn_head, Pen, lock
 pele = parts(classe, direcao, 0)[0]
 _, posterior, anterior = _drawn_head(classe, direcao, 1)
 # Cada par de têmporas vem da pintura individual, com a mesma franja nos dois lados do giro.
 lateral = -1 if direcao in (3,4,5) else 1
 dx = (1 if classe == 'arqueiro' else 0) * lateral if direcao not in (2,6) else 0
 dy = 1 if classe in ('arqueiro','espadachim') else 0
 if classe == 'acolito':
  # Nos fios rentes, os pequenos cachos de prata e a luz quente do cais continuam
  # sobre toda a calota, inclusive quando se vê a nuca.
  tons = ('#655150','#8f7870','#b09d94','#d1bfb1','#f1dcca','#fff0d9')
  pen = Pen(mirror=direcao in (3,4,5))
  for j,(x,y) in enumerate(((18,16),(22,14),(26,12.5),(30,12.5),(34,13.5),
                            (15.5,20),(20,18),(24,17),(28,16),(32,16),(36,17.5),
                            (15,24),(18.5,22),(22.5,21),(26.5,20),(30.5,20),(35,21.5),
                            (16,27),(20,26),(24,25),(28,24),(32.5,25))):
   lock(pen,(x+(-.45,.2,.6)[j%3],y+(.2,-.3,.1,.65)[j%4]),2.4+(j%3)*.23,2.0+(j%4)*.15,tons,glow=(x<31 and j%3!=0))
  if direcao in (5,6,7):
   for j,(x,y) in enumerate(((18,30),(22,29),(26,28),(30,29),(34,28),(37,26),(20,33),(24,34),(28,33),(32,32),(27,37))):
    lock(pen,(x+(-.6,.3,.5)[j%3],y+(-.6,.2,.5,.1)[j%4]),2.6,2.2,tons,glow=(j%4==0))
  desenho = pen.end()
  desenho.putalpha(ImageChops.multiply(desenho.getchannel('A'),anterior.getchannel('A')))
  # Os canais preservam o contraste que já distingue sombreado, raiz e luz.
  r,g,b,a = anterior.split()
  anterior = Image.merge('RGBA',(r.point(lambda x:min(255,round(x*1.14+5))),g.point(lambda x:min(255,round(x*1.04))),b.point(lambda x:min(255,round(x*.93))),a))
  anterior = assembly(anterior,desenho)
 # Nas diagonais de frente, a testa da matriz pintada é mais larga do que o esboço.
 escala = 1.10 if direcao in (1,3) else 1.04
 eixo = 28
 def ajustar(im):
  return warp(im, eixo * (1 - escala) + dx, dy, escala)
 posterior, anterior = ajustar(posterior), ajustar(anterior)
 if direcao in (5,6,7):
  # Mantém o pescoço que veste a gola. Retira as placas auxiliares do couro cabeludo,
  # que no corte original eram inteiramente cobertas pelo volume da cabeleira.
  max_x = 38 if direcao == 7 else 36
  min_x = 18 if direcao == 5 else 20
  pele = cut(pele, [(min_x,26),(max_x,26),(max_x,37),(35,42),(33,50),(23,50),(22,43),(min_x,39)])
 return pele, posterior, anterior

def parts(k,d,alt):
 if alt and k in ('espadachim','mago','arqueiro','acolito'):
  return corte_intercambiavel(k,d)
 if k == 'atirador' and d not in (1,3):
  return partes_atiradora(d,alt)
 f,b,h=painted(k);hair=assembly(b,h)
 if alt:hair=cachos_atiradora(hair)
 if d in (1,3) and not alt:res=(f,b,h)
 elif d in (1,3):
  res=(f,layer(),hair)
 elif d==2:
  front=frontal_hair(hair,k)
  if k=='atirador' and alt:
   main=cut(front,[(0,0),(55,0),(55,55),(36,55),(36,37),(39,31),(38,26),(33,24),(29,20),(24,24),(21,29),(20,42),(0,46)])
   front=main
  res=(frontal_skin(f,LAND[k][0]),layer(),front)
 elif d in (0,4):
  skin=profile_skin(f,LAND[k][0]); crown=profile_hair(hair,k)
  # Shift the rear hair volume behind the near ear. Fill the back of the skull below its hairline.
  skin=assembly(patch(f,(18,27,25,36),(16,26,24,38)),skin)
  if k=='atirador' and alt:
   crown=cut(crown,[(0,0),(54,0),(54,53),(41,53),(40,41),(41,31),(38,26),(34,24),(27,25),(25,28),(24,34),(21,42),(0,50)])
  # Narrow shaded temporal and nape plate. It follows the nearer ear during the profile.
  if k=='atirador':
   nape=Image.new('RGBA',S)
   nape=cut(Image.new('RGBA',S,(128,76,57,255)),[(12.3,27.4),(20,24),(24,30.5),(25,37.5),(27,42),(23,43.5),(19,39.6),(16.3,38.4),(14.5,36.3),(12.5,33)])
   skin=assembly(nape,skin)
  res=(skin,layer(),crown)
 elif d in (5,7):
  res=(under_temple(hair,f,k,3),layer(),back_hair(hair,k,3))
 else:
  res=(back_skin(f),layer(),back_hair(hair,k,4))
 if d in (3,4,5):res=tuple(mirrored(l) for l in res)
 return res
def export(keys=tuple(LAND)):
 G.mkdir(exist_ok=True)
 for k in keys:
  for d in range(8):
   for alt in range(2):
    for li,im in enumerate(parts(k,d,alt)):im.save(G/f'{k}-{d}-{alt}-{li}.png')
if __name__=='__main__':export(sys.argv[1:] or tuple(LAND))
