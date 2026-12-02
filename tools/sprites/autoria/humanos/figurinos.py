"""Figurinos modulares do cais. Coordenadas em pixels no quadro de autoria."""
from math import sin
from PIL import ImageDraw

# Sombra quente sobre o pano, luz do céu na parte voltada para cima.
INK = {
    'indigo': ('#272740','#36334e','#4c4968','#686685','#91859a'),
    'indigo_deep': ('#262638','#302d46','#44435e','#595b75','#797890'),
    'ivory': ('#705447','#a38573','#cab29a','#edd6b8','#ffe9ca'),
    'plum': ('#40283b','#5d354b','#774258','#975566','#b6797c'),
    'sash': ('#512638','#703144','#974350','#b95a5c','#d78076'),
    'moss': ('#373638','#50503d','#72704c','#91875c','#b8a976'),
    'fern': ('#293b3b','#38534b','#536e57','#77906c','#a2af83'),
    'ochre': ('#5c3940','#865139','#b47941','#d59b55','#efc77a'),
    'hide': ('#50333b','#74503e','#926446','#b98659','#d8ac76'),
    'darkhide': ('#3f2f39','#563b3f','#725246','#946b55','#bd946a'),
    'sand': ('#6c4841','#926b54','#b58c65','#d1ac81','#edc99a'),
    'teal': ('#293340','#354851','#48666b','#658489','#8ca2a0'),
    'metal': ('#373744','#4e525d','#717882','#9ca0a0','#c4c4b1'),
    'brass': ('#553940','#7f5741','#ab7a45','#d0a05a','#f5ce79'),
}
LABELS = {
    'espadachim': ('Dólmã da Academia','Gibão de estrada'),
    'mago': ('Casaca do Gabinete','Pelerine de pesquisador'),
    'arqueiro': ('Capa de mateiro','Jaleco de batedor'),
    'acolito': ('Hábito e estola','Sobrepeliz de romaria'),
    'atirador': ('Colete do cais','Jaqueta de viagem'),
}
SLEEVE = {
    'espadachim':('indigo','hide'), 'mago':('indigo_deep','teal'),
    'arqueiro':('ivory','fern'), 'acolito':('plum','ivory'), 'atirador':('ivory','ochre')
}
def sleeves(cls,style):
    p=INK[SLEEVE[cls][int(style)]]
    return p[0],p[1],p[3],p[4]

class Cloth:
    def __init__(self,canvas,direction,shoulder,hip,motion,crouch):
        self.d=ImageDraw.Draw(canvas)
        self.sx,self.sy=shoulder
        self.hx,self.hy=hip
        self.direction=direction
        self.left=direction in (3,4,5)
        self.back=direction in (5,6,7)
        self.side=direction in (0,4)
        self.sign=-1 if self.left else 1
        self.width=(.78 if self.side else .92 if direction in (1,3,5,7) else 1.)
        self.front=0 if direction in (2,6) else 8.2 if self.side else 4.3
        self.wind=max(-1.,min(1.,float(motion)))
        self.sit=max(0.,min(1.,float(crouch)))
    def pt(self,x,y,mirror=False):
        t=min(1.,max(0.,y/21))
        # Even when the shoulders drop, the waist keeps its own pivot.
        px=(self.sx+(self.hx-self.sx)*t)
        py=self.sy+(self.hy-self.sy)*t
        if y<0: py+=y*.88
        elif y>21:
            py+=(y-21)*(1-.66*self.sit)
            px+=self.wind*min(4.2,(y-21)*.14)
        if mirror: x*=self.sign
        return round(px+x*self.width),round(py)
    def path(self,p,c,outline=None,mirror=False):
        pts=[self.pt(x,y,mirror) for x,y in zip(p[::2],p[1::2])]
        self.d.polygon(pts,fill=c,outline=outline)
    def line(self,p,c,mirror=False):
        pts=[self.pt(x,y,mirror) for x,y in zip(p[::2],p[1::2])]
        self.d.line(pts,fill=c)
    def dot(self,x,y,col,mirror=False):
        self.d.point(self.pt(x,y,mirror),fill=col)
    def sidepath(self,p,c,o=None):self.path(p,c,o,True)
    def sideline(self,p,c):self.line(p,c,True)
    def stud(self,x,y):
        p=INK['brass'];self.dot(x,y,p[4],True);self.dot(x,y+1,p[1],True)
    def garment(self,pal):
        k=INK[pal]
        self.path([-6,-4,1,-5,8,-3,12,-1,12,4,10,8,8,14,8,18,10,22,4,23,-4,23,-10,21,-8,15,-9,10,-12,5,-12,0],k[0])
        self.path([-7,-3,0,-4,8,-2,11,0,10,5,7,13,7,18,9,21,3,22,-5,21,-9,20,-7,15,-8,9,-11,4,-11,0],k[2])
        self.path([3,-3,8,-1,10,1,9,6,7,12,6,16,8,20,5,20,2,17,3,11,6,5],k[1])
        self.path([-7,-2,-3,-3,1,-2,-1,2,-3,5,-7,6,-10,3,-10,1],k[3])
        self.path([-7,7,-5,8,-3,11,0,12,-1,15,-6,13,-7,10],k[1])
        self.line([-10,0,-7,-2,-4,-2],k[4])
        self.line([-7,16,-3,17,0,16],k[3])
        if self.back:
            self.line([-6,0,-2,2,3,3,8,1],k[1]);self.line([-4,0,0,1,3,1],k[3])
            self.line([1,5,2,10,1,14],k[1])
    def scarf(self,pal,stream=7):
        k=INK[pal];f=self.front
        self.path([-8,-4,-4,-5,0,-4,5,-5,9,-3,7,-1,4,0,-1,1,-6,0],k[1],k[0])
        self.path([-7,-4,-3,-4,1,-3,6,-4,5,-2,0,-1,-5,-2],k[3])
        self.line([-6,-4,-3,-4,0,-3],k[4])
        if not self.back:
            self.sidepath([f-2,-3,f+1,-3,f+3,-1,f+1,1,f-2,0],k[2],k[0])
            self.sidepath([f-1,0,f+1,1,f-1,stream,f-3,stream+2,f-2,4],k[3],k[1])
            self.sideline([f,-1,f+1,-2],k[4])
        elif stream>6:
            self.line([-2,-2,0,-1,4,-2],k[3])
    def lapels(self,trim,base,shirt=True):
        f=self.front; k=INK[base];t=INK[trim];iv=INK['ivory']
        if self.back:
            self.path([-5,-4,-1,-5,5,-4,7,-2,2,0,-2,-1,-6,-2],k[1]);self.line([-4,-4,0,-4,5,-3],t[2]);return
        if shirt:
            self.sidepath([f-5,-4,f+4,-4,f+3,-1,f+1,5,f,10,f-3,5],iv[2])
            self.sideline([f-2,-1,f-1,1,f,1],iv[4])
        self.sidepath([f-7,-4,f-5,-4,f-2,0,f,9,f-3,6,f-7,1,f-5,0],k[3])
        self.sideline([f-6,-3,f-5,0,f-1,6],t[3])
        if not self.side:
            self.sidepath([f+4,-4,f+6,-3,f+4,1,f+5,2,f+1,7,f-0.5,9,f+1,3],k[1])
            self.sideline([f+4,-2,f+3,1,f+4,2,f+2,4],t[2])
    def belt(self,pal='darkhide',buckle=True):
        k=INK[pal]; f=self.front
        self.path([-9,15,-4,16,3,16,8,14,9,14,9,18,4,20,-4,20,-9,18],k[0])
        self.path([-8,16,-2,17,3,17,8,15,8,17,3,19,-3,19,-8,18],k[2]);self.line([-6,16,-2,17,2,17],k[3])
        if buckle and not self.back:
            x=min(7,f+1)
            self.sidepath([x-2,16,x+1,15,x+2,16,x+1,18,x-2,19],INK['brass'][3],INK['brass'][1])
            self.dot(x,17,k[1],True);self.dot(x-1,16,INK['brass'][4],True)
    def sash(self):
        k=INK['sash']
        # Wine fabric drapes independently of the corner of the waistcoat.
        self.sidepath([-5,16,-2,17,-5,23,-7,30,-10,34,-10,30,-13,33,-10,26,-8,21],k[1],k[0])
        self.sidepath([-5,18,-4,19,-7,27,-10,31,-8,25],k[3])
        self.sidepath([-4,17,-1,18,-3,23,-3,28,-5,26,-6,29,-5,23],k[2],k[0])
        self.path([-9,15,-5,16,1,16,8,14,9,16,5,19,-2,20,-8,19],k[2],k[0])
        self.line([-7,17,-3,18,2,17,5,16],k[3])
    def holster(self):
        k=INK['hide']; b=INK['brass']
        self.sidepath([-10,17,-7,16,-4,17,-4,21,-6,25,-9,27,-10,26,-11,22],k[2],k[0])
        self.sidepath([-10,19,-8,18,-6,18,-6,20,-8,22,-10,22],k[3])
        self.sideline([-8,24,-6,22,-5,20],k[1]);self.stud(-8,19)
    def tails(self,pal,end,trim=None,split=True):
        k=INK[pal];t=INK[trim] if trim else k
        splitpoint=(8 if self.side else self.front) if not self.back else -2
        # Outer windward hem and two turned folds.
        self.path([-7,10,4,9,9,12,8,18,10,25,13,end-4,15,end-1,9,end+1,3,end-1,0,end-5,-5,end,-11,end+2,-16,end,-13,end-7,-10,23],k[0])
        self.path([-6,13,4,11,7,13,7,20,9,26,12,end-4,13,end-1,9,end,3,end-2,-1,end-6,-6,end-1,-11,end+1,-14,end,-11,end-7,-8,23],k[2])
        self.path([-6,14,-2,13,-4,24,-8,end-4,-11,end,-13,end+0,-10,end-6,-8,24],k[3])
        self.path([4,16,7,16,7,22,9,30,12,end-2,9,end-1,5,end-5,2,25],k[1])
        self.line([-13,end-1,-11,end,-6,end-2],t[3])
        self.line([8,end-2,11,end-1,13,end-2],t[2])
        if split and not self.back:
            self.sideline([splitpoint,17,splitpoint-1,23,splitpoint-3,29],k[0])
        if self.back:
            self.line([0,22,-1,end-8,-4,end-2],k[1])
    def panels(self,base,trim,long=False):
        b=INK[base];t=INK[trim];end=32 if long else 28
        self.sidepath([-8,15,-3,15,-4,21,-5,end-2,-9,end,-12,end-2,-11,22],b[2],b[0])
        self.sidepath([-8,17,-5,17,-6,23,-9,end-1,-10,end-2],b[3])
        self.sideline([-11,end-3,-9,end-2,-6,end-4],t[2])
        self.sidepath([5,14,8,14,9,18,12,end-3,8,end-2,5,23],b[1],b[0])
        self.sideline([8,end-4,11,end-4],t[2])
    def capelet(self,base,trim,long=False):
        b=INK[base];t=INK[trim]
        end=29 if long else 16
        self.sidepath([-4,-5,2,-6,7,-4,10,-1,8,2,5,5,1,8,-4,13,-9,end-2,-15,end,-13,end-4,-17,end-1,-15,11,-14,3,-10,-2],b[2],b[0])
        self.sidepath([-5,-4,1,-4,5,-3,8,-1,6,0,1,0,-5,3,-11,8,-13,11,-12,4,-9,0],b[3])
        self.sideline([-11,0,-7,-3,-4,-4],b[4])
        self.sidepath([-12,8,-7,4,-5,4,-10,12,-13,end-3,-14,end-1,-14,14],b[1])
        self.sideline([-14,end-2,-10,end-4,-5,12,-1,9],t[2])
        if not self.back:self.stud(2,0)
        else:self.sideline([-9,1,-4,0,0,-1,4,-1],b[1])
    def epaulette(self,x,bright=True):
        b=INK['brass'];m=INK['indigo']
        self.path([x-4,-1,x-1,-3,x+3,-3,x+4,-1,x+3,1,x-2,2,x-4,1],b[2],m[0])
        self.line([x-3,-1,x,-2,x+2,-2],b[4 if bright else 3])
        self.line([x-2,2,x-2,4],b[1]);self.dot(x,3,b[2])
    def stole(self):
        iv=INK['ivory'];gold=INK['brass']
        self.path([-7,-4,-3,-4,1,-3,6,-4,7,-1,3,1,-2,1,-6,0],iv[2],iv[0])
        if not self.back:
            for off,lit in [(-6,True),(5,False)]:
                x=off+self.front*.38
                self.sidepath([x-1,-3,x+2,-2,x+2,6,x+1,16,x+3,29,x+3,35,x-1,36,x-3,34,x-2,25,x-3,14],iv[3 if lit else 2],iv[0])
                self.sideline([x,1,x,8,x-1,12],iv[4 if lit else 3])
                self.sideline([x-2,32,x+2,32],gold[2]);self.sideline([x,24,x+1,22,x+2,24,x+1,26,x,24],gold[2])
        else:
            self.path([-5,-1,4,-1,4,8,1,12,-3,9],iv[2],iv[0])
            self.line([-2,7,0,5,2,7,0,9,-2,7],gold[2])

def _uniform(g):
    g.panels('indigo','brass')
    g.garment('indigo')
    g.lapels('brass','indigo')
    if not g.back:
        f=g.front
        for y in (6,9,12):
            g.stud(f-2,y)
            if not g.side:g.stud(f+2,y-1)
        g.sideline([f-8,5,f-5,7,f-3,7],INK['brass'][2])
    g.epaulette(-9)
    if not g.side:g.epaulette(8,False)
    g.belt()
def _road_garment(g):
    h=INK['hide'];iv=INK['ivory'];dark=INK['darkhide']
    g.panels('hide','sand',True)
    g.garment('hide')
    g.scarf('ivory',5)
    if not g.back:
        g.lapels('sand','hide',False)
        f=g.front
        for y in (7,10,13):
            g.sideline([f-2,y-1,f+1,y,f-2,y+1],dark[0])
            g.dot(f-1,y,h[4],True)
    else:
        g.path([-8,1,-4,-1,3,-1,8,0,5,4,-1,7,-7,4],h[1])
        g.line([-7,1,-4,3,0,4,5,2],h[3])
    g.path([-10,2,-9,0,-5,-1,-4,1,-7,3,-11,5],dark[2],dark[0]);g.line([-9,2,-6,1],h[4])
    g.belt()
def _coat(g):
    b=INK['indigo_deep'];gold=INK['brass'];iv=INK['ivory']
    g.tails('indigo_deep',40,'brass')
    g.garment('indigo_deep')
    g.lapels('brass','indigo_deep')
    if not g.back:
        f=g.front
        g.sidepath([f-3,-3,f+1,-3,f+3,-1,f+1,1,f-1,2,f-3,1],iv[3],iv[1])
        g.sidepath([f-1,1,f+1,1,f+2,3,f,6,f-2,5],iv[2]);g.dot(f-1,0,iv[4],True)
        for j in (9,12,15):g.stud(f+1,j)
        for i in (-1,1):
            x=6*i
            g.sideline([x,23,x+i,27,x+3*i,31],gold[2])
            g.sideline([x+2*i,34,x+4*i,33,x+3*i,36],gold[2])
    else:g.line([-6,3,-2,5,2,5,6,3],gold[1])
def _mantle(g):
    b=INK['teal'];trim=INK['brass']
    g.tails('teal',33,'moss')
    g.garment('teal')
    g.belt()
    g.capelet('teal','brass',False)
    if not g.back:
        f=g.front;g.sidepath([f-1,0,f+2,-1,f+3,1,f+2,4,f,4,f-2,2],trim[2],trim[0]);g.dot(f,1,trim[4],True)
    g.sidepath([-8,16,-4,15,-2,16,-3,22,-8,22,-9,20],INK['darkhide'][2],INK['darkhide'][0])
    g.sideline([-8,17,-6,18,-3,17],INK['hide'][3])
def _fieldcape(g):
    g.garment('ochre')
    # A short green hunting cape wraps towards the bow shoulder.
    g.capelet('moss','ochre',True)
    g.scarf('ochre',6)
    if g.back:
        g.sidepath([1,-3,6,-2,6,0,-4,15,-7,18,-9,18,-10,15],INK['darkhide'][3],INK['darkhide'][0])
        g.sideline([4,-1,-3,10,-7,16],INK['hide'][3])
    g.belt()
def _scout(g):
    t=INK['fern'];h=INK['hide'];iv=INK['ivory']
    g.panels('fern','hide')
    g.garment('fern')
    g.lapels('ivory','fern')
    g.sidepath([-8,-4,-6,-4,-3,2,2,7,7,12,7,16,4,16,0,10,-4,6,-8,0],h[2],h[0])
    g.sideline([-7,-3,-4,2,1,8,6,14],h[3]);g.stud(-1,6)
    if not g.back:
        g.sidepath([-8,7,-4,8,-1,8,-2,12,-4,14,-8,12],t[1],t[0]);g.sideline([-7,9,-4,10,-2,9],t[3])
    g.belt()
def _habit(g):
    g.tails('plum',39,'plum')
    g.garment('plum')
    g.stole()
def _pilgrim(g):
    iv=INK['ivory'];h=INK['sand'];t=INK['plum']
    g.tails('plum',38,'plum');g.tails('ivory',30,'sand')
    g.garment('ivory')
    # Broad shoulder yoke with a curved seam and less fabric at the waist.
    g.path([-10,-1,-7,-4,-3,-3,1,-3,6,-3,10,-1,12,2,8,4,3,6,-2,7,-8,5,-12,2],iv[3],iv[1])
    g.line([-10,2,-6,4,-1,5,3,4,6,3],h[3])
    if not g.back:
        f=g.front
        g.sidepath([f-4,-4,f-2,-4,f,-1,f+3,-4,f+4,-3,f+2,1,f,3,f-3,0],t[2],t[0]);g.dot(f,3,INK['brass'][4],True)
        for i in (-1,1):
            x=7*i;g.sideline([x,25,x+i,26,x+2*i,24],h[2])
    else:g.path([-4,-4,0,-3,4,-4,3,-1,-1,1,-4,-1],t[2])
    g.line([-8,17,-4,18,0,17,4,17,8,15],h[3])
def _waistcoat(g):
    b=INK['indigo'];iv=INK['ivory']
    # The pale shirt under the armhole reads even at the scale of the map.
    g.garment('indigo')
    g.path([-11,-1,-9,-3,-7,-3,-8,0,-9,3,-9,5,-10,6,-12,4],iv[2],iv[0])
    g.line([-10,-1,-9,-2,-8,-2],iv[4])
    g.lapels('indigo','indigo')
    if not g.back:
        f=g.front
        g.sideline([f,5,f+1,9,f+1,13,f,15],b[0])
        for y in (6,10,14):g.stud(f-1,y)
        g.sideline([-7,8,-4,10,-2,9],b[3])
    else:g.line([-6,12,-2,14,4,12],b[1])
    g.scarf('ochre')
    g.sash()
    g.holster()
def _travel_jacket(g):
    scene=INK['ochre'];iv=INK['ivory']
    g.panels('ochre','darkhide',True)
    g.garment('ochre')
    g.lapels('sand','ochre')
    if not g.back:
        f=g.front
        g.sidepath([f-3,1,f-1,2,f+1,1,f+2,6,f,13,f-3,13],iv[3],iv[1])
        for y in (5,9,13):g.stud(f+2,y)
        g.sideline([-8,8,-5,9,-2,8],scene[1])
    else:
        g.path([-9,1,-5,1,0,4,5,2,8,0,7,4,2,7,-3,7,-7,4],scene[1])
        g.line([-8,2,-3,5,0,6,5,3],scene[3])
    g.scarf('ochre',6);g.belt();g.holster()

DRAW={
    'espadachim':(_uniform,_road_garment),'mago':(_coat,_mantle),
    'arqueiro':(_fieldcape,_scout),'acolito':(_habit,_pilgrim),
    'atirador':(_waistcoat,_travel_jacket),
}
# The cut swatches retain thread, embroidery and the turning edges of the approved
# hand-painted clothes. Front, profile and back share one sewn construction.
from functools import lru_cache
from pathlib import Path
from PIL import Image
from math import ceil,floor

@lru_cache(maxsize=32)
def _model_swatch(cls, direction):
    im=Image.open(Path(__file__).with_name('matrizes-trajes')/(cls+'.png')).convert('RGBA')
    im=im.resize((54,72),Image.Resampling.LANCZOS)
    if direction in (3,4):
        im=im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        # Mirror the cutting pattern while keeping upper-left world illumination.
        pixels=im.load()
        for y in range(72):
            for x in range(54):
                r,g,b,a=pixels[x,y]
                if a:
                    value=1.02-(x-13)*.0016
                    pixels[x,y]=(min(255,round(r*value)), min(255,round(g*value)), min(255,round(b*value)),a)
    return im

def _apply_swatch(canvas, cls, g):
    if g.direction in (5,6,7):
        # Little groups of warm reflected light reveal the folds of the back.
        pal=INK[{'atirador':'indigo','espadachim':'indigo','mago':'indigo_deep','arqueiro':'moss','acolito':'plum'}[cls]]
        g.line([-7,4,-5,6,-3,6],pal[3]);g.dot(-6,5,pal[4])
        g.line([-6,11,-4,11,-2,12],pal[1]);g.line([-5,13,-2,14,0,14],pal[3])
        g.sideline([-7,19,-5,20,-1,19],INK['hide'][3])
        if cls in ('espadachim','mago','acolito'):
            g.sideline([-9,25,-7,27,-6,30],pal[3])
            g.sideline([-11,30,-9,29,-8,30],INK['brass'][2])
        if cls=='atirador':
            g.sideline([-5,19,-7,22,-7,24],INK['sash'][3]);g.stud(-6,19)
        return
    t=_model_swatch(cls,g.direction)
    # Warp two fabric sections about their own pivots. The standing bodice can
    # lean independently of the hip, and the hem swings/compresses while seated.
    sx,sy,hx,hy=g.sx,g.sy,g.hx,g.hy
    top=8;waist=29
    xscale=.79 if g.side else .99 if g.direction in (1,3) else 1.
    if g.direction==2:xshift=-1.5
    elif g.side:xshift=2*g.sign
    else:xshift=0
    center=26 if g.direction in (3,4) else 27
    k=(hy-sy)/21
    if k<=.1:return
    yfirst=floor(sy-8*k);ylast=ceil(hy+40*(1.-.66*g.sit))
    xfirst=floor(min(sx,hx)-30);width=ceil(max(sx,hx)+33)-xfirst
    for lower in (False,True):
        first=round(hy) if lower else yfirst
        last=ylast if lower else round(hy)
        if last<=first:continue
        if lower:
            cx=hx;cy=hy; slope=g.wind*.14/(1.-.66*g.sit); ky=1.-.66*g.sit; source_y=waist
        else:
            cx=sx;cy=sy; slope=(hx-sx)/(hy-sy);ky=k;source_y=top
        a=1./xscale;b=-slope/xscale
        c=center+(xfirst-cx-xshift)/xscale+(first-cy)*b
        e=1./ky;f=source_y+(first-cy)*e
        out=t.transform((width,last-first),Image.Transform.AFFINE,(a,b,c,0,e,f),Image.Resampling.NEAREST)
        canvas.alpha_composite(out,(xfirst,first))

def draw_outfit(canvas, cls, style, direction, shoulder_center, hip_center, motion=0., crouch=0.):
    """Pinta a camada têxtil em RGBA. Ombro e cintura têm pivôs independentes."""
    cloth=Cloth(canvas,direction,shoulder_center,hip_center,motion,crouch)
    index=int(style)
    DRAW[cls][index](cloth)
    if index==0:_apply_swatch(canvas,cls,cloth)
    return canvas
