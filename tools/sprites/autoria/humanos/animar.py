"""Elenco jogável em pixel art compacta, com construção articulada e três planos de rosto.
Uso: python3 animar.py --saida PNG (Pillow). Os quadros ficam sem sombra de chão.
"""
from collections import OrderedDict
from functools import lru_cache
from math import cos, sin, pi, hypot, sqrt
from pathlib import Path
import argparse
import json
from PIL import Image, ImageDraw, ImageColor

IDS = ['espadachim', 'mago', 'arqueiro', 'acolito', 'atirador', 'capoeirista']
DIRS = ['L', 'SE', 'S', 'SO', 'O', 'NO', 'N', 'NE']
VECTORS = [(1.,0.),(.7071,.7071),(0.,1.),(-.7071,.7071),(-1.,0.),(-.7071,-.7071),(0.,-1.),(.7071,-.7071)]
STATES = OrderedDict([('repouso',(4,200)),('andar',(6,120)),('guarda',(4,170)),('acao',(5,115)),('dano',(3,130)),('queda',(4,155)),('sentar',(4,195))])
SLOTS = ['Braço e equipamento posteriores','Pernas','Mão posterior','Cabelo posterior','Figurino','Cabeça','Cabelo anterior','Braço e mão anteriores','Equipamento anterior','Dedos e efeitos']
UNIT=2
R=Image.Resampling
LINES = '#382e37'
SKINS={
 'espadachim':('#503637','#824946','#aa6651','#d98f64'), 'atirador':('#56363a','#8e4f42','#b96e4c','#e49a69'),
 'arqueiro':('#573d38','#865541','#b47a56','#e1ae7c'), 'mago':('#865648','#b57c62','#dfa682','#f8caa0'),
 'acolito':('#6b4b47','#94675a','#bb8a70','#ddac88')}
PANTS={
 'espadachim':(('#5d443a','#896037','#b68644','#d9ab58'),('#43404a','#695653','#8a6a57','#bc9676')),
 'mago':(('#70605c','#ab9180','#dfc6a5','#f6e3bc'),('#3b414f','#535c6c','#758087','#a0aca8')),
 'arqueiro':(('#534a3e','#857151','#ad9569','#d7bf89'),('#41463c','#62674b','#8c8961','#bbb188')),
 'acolito':(('#584653','#785e60','#997e76','#c6a48a'),('#574b47','#81695b','#a78e79','#d0baa0')),
 'atirador':(('#4d3839','#754b42','#9e6c50','#c99567'),('#3e414a','#574e57','#776871','#a38681'))}
BOOTS=( '#453235','#69443e','#965e49','#c58a5d')
IVORY=('#79595a','#b38b7a','#e2bfa0','#ffdfb6')
INDIGO=('#2b3249','#454559','#606780','#969ab1')
BRASS=('#5d4543','#986e4e','#c59864','#eed394')
STEEL=('#37414c','#5c6572','#98a2a2','#d4d7ca')
TIMBER=('#4a3236','#775140','#a77850','#d2a770')
GLOW=('#26595e','#418778','#79b69b','#d5f1c1')

def blank(): return Image.new('RGBA',(128,128))
def lerp(a,b,t):return a+(b-a)*t
def mid(a,b,t):return tuple(lerp(x,y,t) for x,y in zip(a,b))
def add(a,b):return tuple(x+y for x,y in zip(a,b))
def tint_rgb(col,shadow,light):
 rgb=ImageColor.getrgb(col);return tuple(max(0,min(255,round(x*light+y*shadow))) for x,y in zip(rgb,(64,58,81)))
def dark(col):
 return tuple(round(x*.53+y*.47) for x,y in zip(ImageColor.getrgb(col),(52,40,48)))
class Art:
 """Pintura em subpixel com redução controlada de curvas para o quadro nativo."""
 def __init__(self):
  self.surface=Image.new('RGBA',(128*UNIT,128*UNIT));self.draw=ImageDraw.Draw(self.surface)
 @staticmethod
 def q(p):return tuple(round(U*UNIT) for U in p)
 def polygon(self,points,color,outline=None,w=.65):
  if len(points)<3:return
  p=[self.q(t) for t in points];self.draw.polygon(p, fill=color)
  if outline:self.draw.line(p+[p[0]], fill=outline, width=max(1,round(UNIT*w)),joint='curve')
 def line(self,points,color,w=.8):self.draw.line([self.q(t) for t in points], fill=color,width=max(1,round(UNIT*w)),joint='curve')
 def oval(self,x,y,rx,ry,col,edge=None):
  x=round(x*UNIT);y=round(y*UNIT);rx=max(1,round(rx*UNIT));ry=max(1,round(ry*UNIT));self.draw.ellipse((x-rx,y-ry,x+rx,y+ry),fill=col,outline=edge,width=1)
 def finish(self):
  return self.surface.resize((128,128),R.LANCZOS)
def cat(points,steps=3):
 """Arredonda os vértices internos; preserva o desenho dos extremos."""
 if len(points)<3:return points
 out=[points[0]]
 for i in range(1,len(points)-1):
  before=mid(points[i-1],points[i],.6);after=mid(points[i],points[i+1],.4);out.append(before)
  for q in range(1,steps+1):
   t=q/steps;out.append(mid(mid(before,points[i],t),mid(points[i],after,t),t))
 out.append(points[-1]);return out
class Limb:
 def __init__(self,a,b):
  self.a=a;self.b=b;vx=b[0]-a[0];vy=b[1]-a[1];length=max(.2,hypot(vx,vy))
  # nx apunta para a esquerda da tela. A pequena luz de cima mantém o pé legível no perfil.
  nx=-vy/length;ny=vx/length
  if nx>0 or (abs(nx)<.05 and ny>0):nx,ny=-nx,-ny
  self.nx=nx;self.ny=ny
 def q(self,t,c):
  x,y=mid(self.a,self.b,t);return (x+self.nx*c,y+self.ny*c)
 def patch(self,a,spec,col,edge=None):
  a.polygon(cat([self.q(t,w) for t,w in spec]),col,edge)
 def line(self,a,spec,col,w=.7):
  a.line(cat([self.q(t,s) for t,s in spec]),col,w)
 def tube(self,art,profile,pal,far=False):
  upper=[self.q(t,pos) for t,pos,neg in profile];lower=[self.q(t,-neg) for t,pos,neg in profile]
  art.polygon(cat(upper)+cat(list(reversed(lower))),pal[1] if far else pal[2],pal[0],.85)
  self.patch(art,[(t,-neg*.9) for t,pos,neg in profile[1:-1]]+[(t,-neg*.08) for t,pos,neg in list(reversed(profile))[1:-1]],pal[0] if far else pal[1])
  if len(profile)>=5:
   self.line(art,[(t,pos*.70) for t,pos,neg in profile[1:4]],pal[2] if far else pal[3],.85)
def proj(d):
 dx,dy=VECTORS[d]
 def p(q):
  x,y,z=q
  # Leve compressão de perspectiva nos movimentos de grande alcance.
  if abs(y)>26:y=(1 if y>0 else -1)*(26+(abs(y)-26)*.69)
  return (64+x*dy+y*dx,107+(y*dy-x*dx)*.39-z*.94)
 return p

# Contato, apoio, passagem, novo contato, apoio oposto, passagem oposta.
# Unidade longitudinal no espaço do mapa; a projeção ortográfica calcula a profundidade em tela.
PASSO_PROFUNDIDADE = (14., 5., -6., -14., -5., 6.)
PASSO_ELEVACAO = (0., 0., 0., 1., 6., 5.)

def _passada_axial(k, d, i, eq, hipheight):
 """Ciclo frontal/dorsal em dois trilhos. O tronco e a bota de apoio conservam o x."""
 apoio = i % 3
 drop = (1.4, 2.1, 0.)[apoio]
 hip = (1.1, 0., hipheight - drop)
 shoulder = (.5, 2.3, hipheight + 23. - drop)
 neck = (.5, 2.6, hipheight + 24.7 - drop)
 legs, arms = {}, {}
 for lado in (-1, 1):
  n = i if lado == 1 else (i + 3) % 6
  f = PASSO_PROFUNDIDADE[n]
  lift = PASSO_ELEVACAO[n]
  # O joelho da perna em suspensão se dobra antes da bota chegar ao contato.
  fx = hip[0] + lado * 6.2
  foot = (fx, f, 3. + lift)
  knee = (fx, 4.4 + f * .62 + 1.25 * lift, 18.3 - drop * .42 + lift * .88)
  legs[lado] = ((hip[0] + lado * 5.2, 0., hip[2]), knee, foot)
  largura = 9.4 if k == 'espadachim' else 8.8
  sh = (shoulder[0] + lado * largura, 2.3 - f * .12, shoulder[2])
  portador = eq and lado == 1 and k in ('mago', 'acolito', 'arqueiro')
  alcance = .66 if portador else 1.
  cotovelo = (hip[0] + lado * 12., 2. - f * .56 * alcance,
              sh[2] - 11.8 + max(f, 0.) * .10)
  altura = (12. if k == 'mago' else 17.) if portador else 23.4
  punho = (hip[0] + lado * (11. if portador else 12.3),
           (6. if portador else 4.2) - f * .92 * alcance,
           sh[2] - altura + max(f, 0.) * .10)
  arms[lado] = (sh, cotovelo, punho)
 return hip, shoulder, neck, legs, arms, 0., 0., PASSO_PROFUNDIDADE[i] / 14.

def _pe_axial(a, topo, tornozelo, frente, proximo, estilo):
 """Pinte a biqueira de frente ou a traseira do salto no eixo fixo do tornozelo."""
 x,y = tornozelo
 couro = BOOTS
 base,meio,luz = (couro[1],couro[2],couro[3]) if proximo else (couro[0],couro[1],couro[2])
 def pontos(pts): return [(x+u,y+v) for u,v in pts]
 if frente:
  contorno = [(-2.6,-3.4),(2.6,-3.4),(3.1,-.1),(3.6,1.8),(3.7,3.0),
              (2.6,4.0),(-2.4,4.0),(-3.6,3.1),(-3.6,1.8),(-3.,.0)]
  a.polygon(pontos(contorno),base,couro[0],.8)
  a.polygon(pontos([(-2.8,1.2),(-1.5,-.2),(1.6,-.1),(2.8,1.8),
                    (2.5,2.8),(-2.8,2.8)]),meio)
  a.line(pontos([(-2.5,1.5),(-1.3,.6),(.6,.5)]),luz,.9)
  a.line(pontos([(-2.8,3.1),(-1.8,3.6),(2.4,3.4)]),couro[0],.8)
 else:
  contorno = [(-2.8,-3.8),(2.6,-3.8),(2.9,-.4),(3.1,2.4),
              (2.3,3.4),(-2.4,3.4),(-3.1,2.2)]
  a.polygon(pontos(contorno),base,couro[0],.8)
  a.polygon(pontos([(-2.5,-2.2),(-.8,-2.8),(1.8,-1.9),(2.3,1.3),
                    (1.2,1.9),(-2.4,1.8)]),meio)
  a.line(pontos([(-.9,-2.6),(-.6,-.9),(-.5,.7)]),luz,.65)
  a.line(pontos([(-2.6,1.9),(-1.,2.3),(2.3,2.0)]),couro[0],1.)
 if estilo:
  a.line(pontos([(-2.35,-2.9),(-.4,-2.25),(2.1,-2.8)]),TIMBER[2],.7)

def _recuo(ax):
 """Sombra de contato da manga em recuo; mantém hue de pele e pano."""
 r,g,b,alpha=ax.split()
 return Image.merge('RGBA',(r.point(lambda v:round(v*.88)),g.point(lambda v:round(v*.88)),
                            b.point(lambda v:round(v*.93)),alpha))

def skeleton(k,d,st,i,eq):
 """Coordenadas r, f, h (lateral, diante, altura); o pé apoiado permanece no chão."""
 phase=2*pi*i/6
 gait=cos(phase) if st=='andar' else 0.
 idle=(0,.7,1.45,.6)[i%4] if st in ['repouso','guarda'] else 0.
 strike=(0.,-.45,1.,.58,.08)[i%5] if st=='acao' else 0.
 sit=(.22,.70,1.,1.)[i%4] if st=='sentar' else (.02,.12,.40,.68)[i%4] if st=='queda' else 0
 guard=st in ['guarda','acao']
 lean=1.2 if k in ['atirador','arqueiro','espadachim'] else -.4
 if st=='andar':lean+=1.7+.6*sin(phase)
 if k=='atirador' and guard and eq:
  # Mira, assentamento, recuo, amortecimento, retorno à linha de mira.
  # A transferência de peso pertence ao tronco; os dois pés guardam a base.
  lean += 1.8 + ((0., .8, -3.2, -1.45, 0.)[i] if st=='acao' else 0.)
 elif guard:lean+=1.8+strike*(9 if k in ['espadachim','atirador'] else 5)
 if st=='dano':lean+=(1,-6,-1.5)[i]
 if st=='queda':lean+=(-2,-6,-9,-12)[i]
 twist=(1 if k in ['espadachim','arqueiro','atirador'] else -1)*(2 if not guard else 5)
 hipheight={'espadachim':34,'arqueiro':36,'mago':36,'acolito':36,'atirador':35}[k]
 if st=='andar' and d in (2,6):
  return _passada_axial(k,d,i,eq,hipheight)
 low=idle+(28.8 if st=='sentar' else 20.)*sit+(3.1 if guard else 0)
 if st=='acao':low+=(0,2.2,0,1.6,.6)[i]
 if st=='andar':low+=1.5*(1-abs(gait))
 sideoff=(1.3 if not guard else -1.5)-gait*1.4 if st=='andar' else (1.3 if not guard else -1.5)
 hip=(sideoff,0,hipheight-low)
 shoulder=(sideoff-.9,lean,hipheight+23-low)
 headpos=(sideoff-.6,lean+.1,hipheight+24.7-low)
 legs,arms={},{}
 for sign in (-1,1):
  sw=sign*gait
  # asymétrie en station, alternance de l’appui durant le pas
  stand=(3.2 if sign==1 else -2) if not guard else sign*(-7.0-2.0*max(0,strike))
  foot_l=sign*(6.1+(3.7 if guard else 0))+sign*1.9*sit
  foot_f=stand+sw*12+15*sit
  if guard:
   vx,vy=VECTORS[d];orient=1. if vy>0 or (vy==0 and vx>0) else -1.
   spread={'espadachim':21.0,'atirador':22.,'arqueiro':17.6,'acolito':12.8,'mago':14.4}[k]+3.1*max(0,strike)
   if k=='atirador' and eq:
    spread=22.0
   depth=(-4.6*sign if vx>=0 else 4.6*sign)
   foot_l=sign*spread*orient*vy-depth*vx
   foot_f=sign*spread*orient*vx+depth*vy
  foot_up=0 if st!='andar' else (0,0,2,5,3,0)[i if sign==1 else (i+3)%6]
  if st=='sentar':
   foot_l+=sign*sit*7.2
   foot_f+=(8.5 if sign==-1 else 4)*sit
  foot=(foot_l,foot_f,3+foot_up)
  knee=(lerp(sign*6.8,foot_l,.68)+sign*1.7,foot_f*.71+6.5+8*sit,17.6-low*.38+foot_up*.8)
  if st=='sentar':
   knee=(knee[0]+sign*2*sit,knee[1]+3*sit,lerp(knee[2],17. if sign==-1 else 12.,sit))
  legs[sign]=((hip[0]+sign*5.,hip[1],hip[2]),knee,foot)
  sh=(shoulder[0]+sign*(9.4 if k=='espadachim' else 8.8),lean+sign*twist*(.65 if VECTORS[d][0]*VECTORS[d][1]>=0 else -.65),shoulder[2]+sign*(1.15 if guard else .6))
  swing=-sw*8.5
  elbow=(sign*(12.4 if k=='espadachim' else 11.7),lean+swing*.6+1,sh[2]-12.4)
  hand=(sign*11.2,lean+swing+3.8,sh[2]-24.3)
  if st in ['dano','queda']:
   elbow=(sign*14,lean-2,sh[2]-6);hand=(sign*(15+max(i-1,0)*2),lean+8,sh[2]-7+i)
  elif st=='sentar':
   elbow=(sign*12.5,lean+2.,sh[2]-11.);hand=(sign*8.3,10+sit*4,sh[2]-16.4)
  elif st=='guarda' and k=='atirador' and not eq:
   respirar=(0., .65, 0., -.65)[i]
   elbow=(sign*14.,lean+4.+sign*respirar,sh[2]-11.)
   hand=(sign*(10. if sign==-1 else 8.),lean+10.+sign*respirar,
         sh[2]-(1. if sign==-1 else 5.)-sign*respirar)
  elif guard and not eq:
   if sign==-1:
    elbow=(-15,lean+4+max(0,strike)*8,sh[2]-11.);hand=(-10,lean+10+max(0,strike)*19,sh[2]-1+max(0,strike)*3.)
   else:
    elbow=(14,lean+1,sh[2]-12);hand=(8,lean+9.,sh[2]-5.)
  elif guard and eq:
   if k=='atirador':
    # A mão portadora continua no lado direito do corpo em todas as vistas.
    # O cotovelo recolhe antes do punho voltar à mira; a mão livre compensa um
    # quadro depois. Na guarda, a respiração move cada antebraço de leve.
    pulso = (0., .65, 0., -.65)[i] if st=='guarda' else 0.
    recuo = (0., -.08, 1., .46, 0.)[i] if st=='acao' else 0.
    resposta = (0., 0., .34, .95, 0.)[i] if st=='acao' else 0.
    if sign==-1:
     elbow=(-12.4-recuo*1.6,lean+8.5-recuo*4.2,sh[2]-6.8+recuo*1.1+pulso)
     hand=(-9.8-recuo*.8,lean+24.-recuo*5.8,sh[2]+4.2+recuo*3.3+pulso)
    else:
     elbow=(14.8+resposta*.8,lean+1.5+resposta,sh[2]-12.+pulso*.7)
     hand=(13.+resposta*1.8,lean+10.8+resposta*2.4,sh[2]-13.+resposta*2.6-pulso)
   elif k=='espadachim':
    if sign==-1:
     elbow=(-14,lean+4+strike*7,sh[2]-13+strike*3);hand=(-9,lean+13+strike*13,sh[2]-8+strike*7)
    else:
     elbow=(14,lean+3.5,sh[2]-9);hand=(10,lean+13.,sh[2]-6.3)
   elif k=='arqueiro':
    if sign==1:
     elbow=(10,lean+12+max(0,strike)*6,sh[2]-6);hand=(6,lean+23+max(0,strike)*2,sh[2]+1.8)
    else:
     elbow=(-18,lean+1-strike*4,sh[2]-3);hand=(-5.5,lean+9.-strike*8,sh[2]+1)
   else:
    if sign==1:
     elbow=(13,lean+4,sh[2]-9.7);hand=(8,lean+11,sh[2]-5.8)
    else:
     elbow=(-16,lean+4,sh[2]-7.6);hand=(-28-max(0,strike)*8,lean+2,sh[2]+4.5+max(0,strike)*7)
  elif eq and k in ['mago','arqueiro','acolito'] and sign==1:
   elbow=(13,lean+3+swing*.5,sh[2]-11);hand=(9.4,lean+7.8+swing*.3,sh[2]-(10.2 if k=='mago' else 16))
  arms[sign]=(sh,elbow,hand)
 return hip,shoulder,headpos,legs,arms,sit,strike,gait

def paint_leg(a,k,style,side,p,points,far,axial=None):
 hip,knee,foot=points
 h,kn,ankle=map(p,[hip,knee,foot]);pal=PANTS[k][style];near=not far
 # Calção franzido em cima da bota; construção larga na coxa e afunilada no tornozelo.
 gathered=k in ['atirador','espadachim','mago'] and (k!='espadachim' or style==0)
 hem3=add(mid(knee,foot,.31 if gathered else .48),(0,.5,0));hem=p(hem3)
 axis=Limb(h,hem)
 width=(8.0 if gathered else 6.15) if k!='acolito' else 4.9
 axis.tube(a,[(-.12,3.1,2.5),(.04,width*.8,width*.76),(.32,width,width*.91),(.56,width*1.04,width*.89),(.78,width*.8,width*.72),(.95,4.3,3.4),(1.03,2.4,2.2)],pal,far)
 axis.patch(a,[(.25,width*.8),(.38,width*.91),(.65,width*.47),(.82,-.7),(.72,.2),(.48,width*.31)],pal[1] if far else pal[2])
 axis.patch(a,[(.35,-width*.73),(.59,-width*.46),(.79,width*.25),(.70,width*.14),(.57,-width*.68)],pal[0] if far else pal[1])
 axis.line(a,[(.17,width*.56),(.33,width*.64),(.46,width*.45)],pal[2] if far else pal[3],.75)
 axis.line(a,[(.84,width*.62),(.92,.8),(.90,-width*.3)],pal[0],1)
 if gathered:
  axis.line(a,[(.69,width*.68),(.78,width*.40),(.84,width*.15)],pal[2] if far else pal[3],.75)
 # A small strip of stocking or bare calf separates boot and ballooned trouser.
 calf=Limb(hem,ankle);sk=SKINS[k] if k=='atirador' else pal
 calf.tube(a,[(-.15,2.6,2.6),(.12,3.1,2.7),(.43,3.,2.5),(.80,2.4,2.1),(1,2.1,1.8)],sk,far)
 top=mid(hem,ankle,.36 if k not in ['mago','acolito'] else .18)
 boot=Limb(top,ankle);boot.tube(a,[(-.12,3.7,3.4),(.06,4.1,3.7),(.25,3.4,3.1),(.77,2.9,3.),(1.,3.5,3.5)],BOOTS,far)
 boot.line(a,[(.1,3.7),(.03,.4),(.11,-3.1)],BOOTS[3] if near else BOOTS[2],1.2)
 boot.line(a,[(.52,2.7),(.40,.2),(.47,-2.4)],BOOTS[0],.8)
 # Toe and heel form distinct silhouettes in a rear or front view.
 if axial is None:
  toe=p(add(foot,(side*1.1,7.1,-.7)));back=p(add(foot,(0,-2.2,0)))
  vx=toe[0]-back[0];vy=toe[1]-back[1];l=max(1,hypot(vx,vy));nx=-vy/l;ny=vx/l
  poly=[(back[0]-nx*2.8,back[1]-ny*2.8-1),(ankle[0]-nx*3.1,ankle[1]-ny*3.1-1),(toe[0]-nx*2.6,toe[1]-ny*2.6),(toe[0]+vx/l*.75,toe[1]+vy/l*.75+1),(toe[0]+nx*2.7,toe[1]+ny*2.7+1),(back[0]+nx*3,back[1]+ny*3+.7)]
  a.polygon(cat(poly)+[poly[0]],BOOTS[1 if far else 2],BOOTS[0]);a.line([mid(ankle,toe,.35),mid(ankle,toe,.79)],BOOTS[2] if far else BOOTS[3],1)
 # A prega e o reflexo das calças seguem o eixo de cada perna do rig.
 from acabamento import paint
 if k!='acolito':
  trouser='calca-proxima' if near else 'calca-distante'
  dark_pants=None if k=='atirador' and style==0 else pal
  paint(a,trouser,h,hem,.234 if gathered else .214,dark_pants,mirror=(side>0 if near else side<0))
 if axial is not None:
  _pe_axial(a,top,ankle,axial==2,near,style)
 elif k=='atirador':
  boot_asset='bota-proxima' if near else 'bota-distante'
  toe_sole=add(toe,(0,1.5))
  paint(a,boot_asset,top,toe_sole,.20,None,mirror=(side>0 if near else side<0))
 if style:
  boot.line(a,[(.64,2.5),(.6,0),(.65,-2.5)],TIMBER[3],1)
def paint_hand(a,x,y,skin,kind,dx,dy,back,far):
 side=1 if dx>=0 else -1
 def pt(s):
  return [(x+side*px,y+py) for px,py in s]
 col=skin[1] if far else skin[2]
 if kind=='open':
  a.polygon(pt([(-2.7,-1.8),(-.7,-3),(1.2,-1.4),(4.3,-2.8),(4.8,-1.8),(2.5,.2),(4.6,.2),(4.6,1.2),(2.1,2.6),(.4,3.2),(-1.7,2.1),(-2.7,.7)]),col,skin[0])
  a.line(pt([(-1.2,-1.6),(.1,-1.8),(1.6,-.5),(3.6,-2.0)]),skin[2 if far else 3],.8)
 elif kind=='grip':
  a.polygon(pt([(-2.8,-2.0),(-1.1,-3.0),(1.2,-2.6),(3.,-1.8),(2.5,.5),(1.4,2.5),(-1.5,2.8),(-3,1.3)]),col,skin[0])
  a.line(pt([(-1.8,-1.2),(.6,-2),(2,-1.3)]),skin[2 if far else 3],1)
 else:
  a.polygon(pt([(-2.4,-2),(-.3,-2.7),(1.8,-1.3),(2.8,.2),(1.9,1.3),(1.4,3.7),(-.3,4.1),(-2.1,2.3),(-2.7,.4)]),col,skin[0])
  a.line(pt([(-1.4,-1.1),(-.4,-1.3),(.7,.3),(.4,2.5)]),skin[2 if far else 3],.85)
def paint_arm(a,k,style,side,points,p,far,d,st,armed):
 from figurinos import sleeves
 sh,e,w=map(p,points);sleeve=sleeves(k,style);skin=SKINS[k];near=not far
 upper=Limb(sh,e);fore=Limb(e,w)
 rolled=(k in ['atirador','arqueiro'] and not style) or (k=='espadachim' and style) or (k=='acolito' and style)
 # Rounded puff and shadow under armpit. The silhouette changes with the costume.
 upper.tube(a,[(-.11,2.5,2.7),(.08,4.8,3.9),(.27,5.3 if rolled else 4.6,4.4),(.54,5.1,4.4),(.80,4.2,4.3),(.98,3.8,3.3)],sleeve,far)
 upper.patch(a,[(.22,3.8),(.29,4.0),(.55,.5),(.73,.1),(.54,1.4)],sleeve[1])
 upper.line(a,[(.30,3.4),(.40,3.2),(.52,1.9)],sleeve[3 if near else 2],.85)
 upper.line(a,[(.67,-3.6),(.74,-.7),(.81,1.3)],sleeve[0 if far else 1],.85)
 if rolled:
  fore.tube(a,[(-.11,3.,2.4),(.09,3.15,2.8),(.27,2.95,2.45),(.64,2.65,2.),(.97,2.1,1.9)],skin,far)
  cuff=Limb(mid(sh,e,.78),mid(e,w,.07))
  cuff.tube(a,[(0,4.0,3.8),(.16,4.7,4.1),(.55,4.45,3.9),(1,3.75,3.5)],sleeve,far)
  cuff.line(a,[(.16,3.6),(.43,1),(.55,-2.8)],sleeve[2 if far else 3],1.1)
 else:
  fore.tube(a,[(-.12,3.8,3.1),(.15,3.9,3.4),(.46,3.5,3.3),(.71,3.2,3),(.91,3.5,3.1),(1.,2.6,2.1)],sleeve,far)
  fore.line(a,[(.83,3.1),(.85,1),(.78,-2.8)],BRASS[2] if k in ['espadachim','mago'] else sleeve[3],1.1)
  fore.line(a,[(.64,2.6),(.56,-.2),(.61,-2.6)],sleeve[1],.8)
 from acabamento import paint
 if rolled:
  sleeve_art='manga-proxima' if near else 'manga-distante'
  paint(a,sleeve_art,sh,mid(e,w,.14),.204,None if k in ['atirador','arqueiro'] and not style else sleeve,mirror=(VECTORS[d][0]<0))
 if k=='atirador' and rolled:
  paint(a,'antebraco',mid(e,w,.10),w,.20 if near else .18,None,mirror=(VECTORS[d][0]<0))
 if k=='arqueiro' and side==1:
  fore.line(a,[(.36,2.7),(.4,0),(.38,-2.3)],TIMBER[1],2.9);fore.line(a,[(.58,2.6),(.53,0),(.57,-2.3)],TIMBER[2],2.3)
 active=st in ['guarda','acao']
 handkind='grip' if (active and (not armed or not(k in ['mago','acolito','atirador'] and side==(-1 if k!='atirador' else 1)))) else 'open' if active else 'soft'
 paint_hand(a,*w,skin,handkind,*VECTORS[d],False,far)

def weapon(art,k,side,hands,p,st,n,strike,d):
 if (k in ['atirador'] and side!= -1) or (k in ['mago','acolito','arqueiro'] and side!=1):return
 hand=hands[side][2];x,y=p(hand);ax,ay=VECTORS[d]
 active=st in ['guarda','acao']
 def q(r=0,f=0,h=0):return p(add(hand,(r,f,h)))
 def diamond(x,y,size,fill,outline=BRASS[0]):
  art.polygon([(x-size,y),(x,y-size),(x+size,y),(x,y+size)],fill,outline,.55)
 if k=='espadachim' and side==-1:
  # A leve curvatura deixa a lâmina legível nos ângulos diagonais.
  f,h=(11.,-16.) if not active else (9+strike*21,22-strike*12)
  start=q(-.3,1,1);tip=q(-1.3,f,h)
  swing=1 if ax>=0 else -1
  if active: tip=(max(5,min(122,x+swing*(11+18*max(0,strike)))),y-21+strike*16)
  else: tip=(x+swing*9,y+17)
  v=Limb(start,tip)
  v.patch(art,[(-.05,1.7),(.40,2.2),(.73,1.9),(1.05,-.3),(.78,-1.),(.27,-1.6),(.02,-1.35)],STEEL[2],STEEL[0])
  v.line(art,[(.06,1.15),(.53,1.65),(.82,1.)],STEEL[3],1.2)
  v.line(art,[(-.04,-3.5),(-.08,-1.7),(-.06,1.),(.01,3.),(.09,3.6)],BRASS[0],2.6)
  v.line(art,[(-.045,-3.2),(-.075,-1.3),(-.055,1.1),(.03,2.7)],BRASS[2],1.2)
 elif k=='espadachim':
  # Escudo redondo; o perfil estreita sem crescer quando a personagem gira.
  cx,cy=q(.2,2.1,.7);rx=9.0*(.48+.50*abs(ay));ry=11.1
  art.oval(cx,cy,rx,ry,BRASS[2],BRASS[0]);art.oval(cx+.3,cy+.2,rx-.9,ry-1.1,TIMBER[1],BRASS[0])
  art.oval(cx,cy-.4,rx-2.1,ry-2.1,TIMBER[2],BRASS[2])
  art.line([(cx-rx*.58,cy-6.5),(cx-rx*.62,cy-3),(cx-rx*.50,cy+2.7),(cx-rx*.3,cy+6.1)],TIMBER[3],.85)
  for a in [-2.5,-1.4,-.4,.7,1.7,2.7]:
   art.oval(cx+rx*.78*cos(a),cy+ry*.81*sin(a),.83,.83,BRASS[3],BRASS[1])
  art.oval(cx,cy,2.8,3.3,BRASS[1],BRASS[0]);art.oval(cx-.5,cy-.5,1.5,1.5,BRASS[2]);art.oval(cx-1,cy-1,.7,.6,BRASS[3])
 elif k=='atirador':
  # O cano da garrucha acompanha a direção do disparo no chão do jogo.
  # A coronha cruza a palma. O polegar e os dedos cobrem o encontro com o metal.
  dedo = -1 if ax<0 else 1
  if active:
   eleva = (0., 0., 3.0, 1.55, 0.)[n] if st=='acao' else 0.
   dx,dy = ax*15.5, ay*5.8-1.3-eleva
   # Nas duas vistas axiais o friso da lateral continua legível em escorço.
   if abs(ax)<.01:dx = dedo*1.8
  else:
   dx,dy = ax*6.5+dedo*1.6, 8.7+ay*1.8
  base=(x+dx*.13,y-1.5+dy*.13)
  bico=(x+dx,y-1.5+dy)
  art.line([(x-1.5*dedo,y+2.4),(x,y),(base[0]+dedo*.8,base[1])],TIMBER[0],3.8)
  art.line([(x-1.4*dedo,y+2.0),(x+.3*dedo,y-.2),base],TIMBER[3],2.)
  metal=Limb(base,bico)
  metal.patch(art,[(-.07,1.25),(.28,1.5),(.94,1.15),(1.02,.9),
                   (1.01,-1.1),(.21,-1.35),(-.08,-.8)],STEEL[1],STEEL[0])
  metal.line(art,[(.10,.8),(.58,1.0),(.94,.73)],STEEL[3],.9)
  metal.line(art,[(.84,-.7),(.84,.95)],BRASS[2],1.1)
 elif k=='arqueiro':
  # Curva da madeira, corda livre e mão que a recolhe.
  ends=[q(-.7,-1.6,23),q(-.8,2.3,20),q(-.6,6.8,13),q(-.2,5.6,5.8),(x,y),q(.2,5.2,-6),q(.6,6.5,-13),q(.8,2.6,-20),q(.8,-1,-23)]
  arc=cat(ends,6);art.line(arc,TIMBER[0],2.8);art.line(arc,TIMBER[3],1.1)
  string=p(hands[-1][2]) if active else mid(ends[0],ends[-1],.5)
  art.line([ends[0],string,ends[-1]],IVORY[1],.75)
  if active:
   end=q(0,13,.5);art.line([string,end],TIMBER[3],1)
   art.oval(*end,1.2,.8,STEEL[2],STEEL[0])
 elif k=='mago':
  # As páginas se abrem num ângulo visível de cima; o lado iluminado é o esquerdo.
  w=9.5 if abs(ax)<.9 else 7.7
  art.polygon([(x-w,y-7),(x-3,y-6),(x+.4,y-3),(x+w-3,y-6.4),(x+w,y-6),(x+w-.7,y+1),(x+.4,y+5.2),(x-w+1,y+1.2)],TIMBER[1],TIMBER[0])
  art.polygon([(x-w+.7,y-7),(x-3,y-6.7),(x,y-4),(x+.4,y+2.8),(x-3,y+.8),(x-w+1,y-.3)],IVORY[3],IVORY[0],.55)
  art.polygon([(x,y-4),(x+w-2.4,y-6.6),(x+w-.1,y-5.8),(x+w-1.3,y),(x+.4,y+3)],IVORY[2],IVORY[1],.55)
  art.line([(x-w+2,y-4.2),(x-3.4,y-3.4)],TIMBER[2],.8);art.line([(x-w+2,y-2.4),(x-4.2,y-1.6)],IVORY[1],.65)
  art.line([(x+2,y-1.8),(x+w-3,y-4.)],TIMBER[2],.7)
 elif k=='acolito':
  radius=5.1;bottom=13.2
  pts=[(x-1.6,y+.4),(x-radius,y+4.5),(x-radius+.3,y+8.6),(x-1.,y+bottom),(x+2.3,y+bottom-.9),(x+radius-.3,y+6.6),(x+2.5,y+1.5)]
  art.line(cat(pts,4),TIMBER[0],1.3)
  for j,(bx,by) in enumerate(pts):
   art.oval(bx,by,1.3,1.6,TIMBER[2],TIMBER[0]);art.oval(bx-.3,by-.45,.45,.45,BRASS[3])
  diamond(x,y+bottom+2,1.6,BRASS[2])

def finger_over(art,k,sign,hands,p,st,eq,d):
 if not eq:return
 if not (k=='espadachim' or (k=='atirador' and sign==-1) or (k in ['mago','acolito','arqueiro'] and sign==1)):return
 x,y=p(hands[sign][2]);s=1 if VECTORS[d][0]>=0 else -1;skin=SKINS[k]
 art.polygon([(x-2*s,y-.3),(x-1.25*s,y-1.3),(x+s*1.2,y-1.7),(x+s*2.0,y-1.),(x+s*1.35,y+.2),(x-.75*s,y+1.1)],skin[2],skin[1],.6)
 art.line([(x-.6*s,y-.6),(x+.6*s,y-1.2),(x+1.4*s,y-1.0)],skin[3],.8)

def fx(a,k,hands,p,d,st,n,eq):
 if k!='mago' or not eq or st!='acao' or n not in [1,2,3]:return
 x,y=p(hands[-1][2]);r=(0,2.1,4.1,2.9,0)[n];y-=r+4.
 a.polygon([(x,y-r-2),(x+r*.4,y-r*.4),(x+r,y+r*.5),(x+.5,y+r),(x-r*.8,y+r*.4),(x-r,y-r*.1)],GLOW[2],GLOW[0])
 a.line([(x-1,y+r*.4),(x+1,y-.4),(x,y-r*.65)],GLOW[3],1.25);a.oval(x+r+2.2,y-2,.8,.85,GLOW[2])
def _transform(layers,st,i,dir_id):
 if st!='queda' or i==0:return layers
 # A queda usa um eixo anatômico comum para todas as camadas. O pivô segue o quadril.
 facing=1 if VECTORS[dir_id][0]>=0 else -1
 degree=(-.1,17,48,79)[i]*facing
 # Ampla área virtual conserva pontas de espada e arcos durante a rotação.
 padded=[]
 for image in layers:
  art=Image.new('RGBA',(192,192));art.alpha_composite(image,(32,32));padded.append(art.rotate(degree,resample=R.BICUBIC,center=(96,109)))
 flat=Image.new('RGBA',(192,192))
 for image in padded:flat.alpha_composite(image)
 # A sombra da borda antialias não participa da medição.
 box=flat.getchannel('A').point(lambda k: 255 if k>25 else 0).getbbox()
 center=(box[0]+box[2])*.5;ground=108 if i==3 else 107+int(i*.4)
 left=round(center-64);top=round(box[3]-ground)
 return [im.crop((left,top,left+128,top+128)) for im in padded]
@lru_cache(40)
def _body(k,d,st,i,equip,style):
 from figurinos import draw_outfit
 hip,shoulder,neck,legs,hands,sit,strike,gait=skeleton(k,d,st,i,equip);p=proj(d);dx,dy=VECTORS[d]
 near=-1 if dx>=0 else 1;far=-near
 axial=st=='andar' and d in (2,6)
 near_leg=near
 if k=='atirador' and equip and st in ('guarda','acao') and dy<0:
  # Ao mirar para o fundo, antebraço, dedos e garrucha passam à frente do
  # peito da personagem e portanto atrás da cabeça vista pela câmera.
  near,far=1,-1
 if axial:
  near_leg=max((-1,1),key=lambda side:legs[side][2][1]*dy)
  near=max((-1,1),key=lambda side:hands[side][2][1]*dy)
  far=-near
 # Even in a frontal view a different arm carries each object. Set one shared draw order.
 back_arm=Art();paint_arm(back_arm,k,style,far,hands[far],p,True,d,st,equip)
 front_arm=Art();paint_arm(front_arm,k,style,near,hands[near],p,False,d,st,equip)
 legs_art=Art()
 for side in (-near_leg,near_leg):
  paint_leg(legs_art,k,style,side,p,legs[side],side!=near_leg,d if axial else None)
 garment=blank();wind=gait*.6+strike*.75+(sin(pi*i*.5)*.20 if st=='repouso' else 0.0)
 draw_outfit(garment,k,style,d,p(shoulder),p(hip),max(-1,min(1,wind)),sit)
 fore_obj=Art();back_obj=Art();fore_fingers=Art();rear_fingers=Art()
 if equip:
  for side in (far,near):
   held_in_front=side==near or (dy>=0 and (k in ['mago','acolito','arqueiro'] or (k=='espadachim' and side==1)))
   if axial:held_in_front=side==near
   obj=fore_obj if held_in_front else back_obj
   weapon(obj,k,side,hands,p,st,i,strike,d)
   finger_over(fore_fingers if held_in_front else rear_fingers,k,side,hands,p,st,equip,d)
 fx(fore_fingers,k,hands,p,d,st,i,equip)
 rear=back_arm.finish()
 if axial:rear=_recuo(rear)
 rear.alpha_composite(back_obj.finish())
 return [rear,legs_art.finish(),rear_fingers.finish(),garment,front_arm.finish(),fore_obj.finish(),fore_fingers.finish()],p(neck),hands,p
def marcar_guarda_atiradora(dados,equipado,roupa):
 # Os pontos do rosto mantêm as proporções da cabeça em repouso do figurino.
 # Os punhos se prendem às juntas pintadas e cada sola à última linha da bota.
 campos=dados['ancoras']
 dados['modo']='articulado'
 dados['_nota']=('Atiradora em célula de 128 × 128. Guarda e disparo acompanham '
                 'as juntas de animar.py. As outras poses conservam as marcas do figurino.')
 for d in range(len(DIRS)):
  p=proj(d)
  base_quadril,base_ombro,base_nuca,*_=skeleton('atirador',d,'repouso',0,equipado)
  for estado in ('guarda','acao'):
   if estado=='acao' and not equipado:continue
   inicio=STATES['repouso'][0]+STATES['andar'][0]
   if estado=='acao':inicio+=STATES['guarda'][0]
   for i in range(STATES[estado][0]):
    hip,ombro,nuca,pernas,maos,*_=skeleton('atirador',d,estado,i,equipado)
    pontos={}
    for juntas,chaves in (((base_nuca,nuca),('cabeca','rosto','pescoco','gola','chapelaria')),
                          ((base_ombro,ombro),('costas',)),((base_quadril,hip),('quadril','cintura'))):
     origem,atual=map(p,juntas)
     # A cabeça é colada em pixels inteiros, como em layers().
     margem=(-28*.81,-50*.81-.6) if 'cabeca' in chaves else (0,0)
     delta=[round(atual[j]+margem[j])-round(origem[j]+margem[j]) for j in (0,1)]
     for chave in chaves:
      pontos[chave]=[campos[chave][d][j]+delta[j] for j in (0,1)]
    for chave,lado in (('mao_direita',-1),('mao_esquerda',1)):
     pontos[chave]=tuple(round(v) for v in p(maos[lado][2]))
    botas=_body('atirador',d,estado,i,equipado,roupa)[0][1].getchannel('A').point(lambda a:255 if a>=128 else 0)
    # Na guarda os apoios ficam bem separados. A metade da célula de cada
    # bota contém sua sola e não inclui mãos, cabelo ou equipamento.
    for chave,(esq,dir_) in (('sola_esq',(0,64)),('sola_dir',(64,128))):
     metade=botas.crop((esq,0,dir_,128));y=metade.getbbox()[3]-1
     apoio=[x for x in range(metade.width) if metade.getpixel((x,y))]
     pontos[chave]=(esq+apoio[len(apoio)//2],y)
    for chave,ponto in pontos.items():
     campos[chave][d][2*(inicio+i):2*(inicio+i)+2]=ponto

def nomes_camadas(classe):
 if classe=="atirador":return SLOTS
 if classe=="capoeirista":return ("Perna distante","Perna próxima","Braços atrás do peito","Tronco e cabeça","Braços, punhos e navalha à frente")
 from herois_inteiros import PLANOS
 return PLANOS

def layers(classe,direcao,estado,quadro,equipado=True,cabelo=0,roupa=0):
 """Camadas ordenadas para edição; cada combinação mantém profundidade e ancoragem."""
 from rostos import head
 k=classe;d=direcao;i=quadro;st=estado
 if k not in IDS or st not in STATES or not 0<=d<8 or not 0<=i<STATES[st][0]:raise ValueError((k,d,st,i))
 if cabelo not in [0,1] or roupa not in [0,1]:raise ValueError((cabelo,roupa))
 if k!="atirador":
  from herois_inteiros import camadas
  return camadas(k,d,st,i,bool(equipado),int(cabelo),int(roupa))
 body,neck,_,_= _body(k,d,st,i,bool(equipado),int(roupa))
 skin,back,fringe=head(k,d,int(cabelo),'normal')
 head_scale=.81
 delta=(0.,-.55,.65,.70,0.)[i%5] if st=='acao' else (0.,.3,.6,.2,-.4,-.5)[i%6] if st=='andar' else 0.
 pos=(round(neck[0]-28*head_scale),round(neck[1]-50*head_scale-.6))
 heads=[]
 for im in (back,skin,fringe):
  layer=blank();im=im.resize((round(im.width*head_scale),round(im.height*head_scale)),R.LANCZOS);layer.alpha_composite(im,(pos[0]+(round(delta*VECTORS[d][0]) if len(heads)!=1 else 0),pos[1]));heads.append(layer)
 out=[body[0],body[1],body[2],heads[0],body[3],heads[1],heads[2],body[4],body[5],body[6]]
 return _transform(out,st,i,d)
def render(classe,direcao,estado,quadro,equipado=True,cabelo=0,roupa=0):
 im=blank()
 for layer in layers(classe,direcao,estado,quadro,equipado,cabelo,roupa):im.alpha_composite(layer)
 return im

def exportar_classe(classe,saida):
 pasta=Path(saida)/classe;recortados=[];total=0
 for equipado in (True,False):
  for direcao,sigla in enumerate(DIRS):
   for roupa in range(2):
    grupos=[Image.new('RGBA',(768,896)) for _ in range(2)]
    for linha,(estado,(contagem,_tempo)) in enumerate(STATES.items()):
     for quadro in range(contagem):
      for cabelo,folha in enumerate(grupos):
       im=render(classe,direcao,estado,quadro,equipado,cabelo,roupa)
       limites=im.getchannel('A').point(lambda n:255 if n>24 else 0).getbbox()
       if not limites or min(limites[0],limites[1],128-limites[2],128-limites[3])<1:
        recortados.append([classe,sigla,estado,quadro,int(equipado),cabelo,roupa,limites])
       folha.paste(im,(quadro*128,linha*128));total+=1
    for cabelo,folha in enumerate(grupos):
     caminho=pasta/('equipado' if equipado else 'livre')/f'c{cabelo}-r{roupa}'
     caminho.mkdir(parents=True,exist_ok=True);folha.save(caminho/f'{sigla}.png',compress_level=6)
 print(classe,total,'quadros;',len(recortados),'tocando borda',flush=True)
 return total,recortados
def main():
 from concurrent.futures import ProcessPoolExecutor
 p=argparse.ArgumentParser(description=__doc__)
 p.add_argument('--saida',default='PNG');p.add_argument('--classe',choices=IDS)
 p.add_argument('--trabalhos',type=int,default=1,help='Número de classes renderizadas em paralelo')
 p.add_argument('--camadas',nargs=7,metavar=('CLASSE','DIRECAO','ESTADO','QUADRO','EQUIPADO','CABELO','ROUPA'),help='Exporta os dez planos de um quadro. EQUIPADO, CABELO e ROUPA aceitam 0 ou 1.')
 args=p.parse_args()
 if args.camadas:
  k,dr,st,ix,eq,hair,style=args.camadas;dest=Path(args.saida);dest.mkdir(parents=True,exist_ok=True)
  for idx,(nome,img) in enumerate(zip(nomes_camadas(k),layers(k,DIRS.index(dr),st,int(ix),bool(int(eq)),int(hair),int(style)))):
   img.save(dest/f'{idx+1:02d}-{nome}.png')
  return
 conjunto=[args.classe] if args.classe else IDS
 if args.trabalhos==1:
  resultados=[exportar_classe(k,args.saida) for k in conjunto]
 else:
  with ProcessPoolExecutor(max_workers=max(1,min(args.trabalhos,len(conjunto)))) as pool:
   tarefas=[pool.submit(exportar_classe,k,args.saida) for k in conjunto];resultados=[f.result() for f in tarefas]
 print(json.dumps({'quadros':sum(n for n,rec in resultados),'toque_no_limite':[e for n,rec in resultados for e in rec]},ensure_ascii=False),flush=True)
if __name__=='__main__':main()
