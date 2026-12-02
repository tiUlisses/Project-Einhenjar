"""Projeta os painéis de tecido pintados sobre a roupa dos moradores em coordenadas locais."""
from functools import lru_cache
from math import pi, sin, cos, sqrt
from pathlib import Path
from PIL import Image, ImageEnhance

@lru_cache(maxsize=32)
def tecido(pessoa, peca, frente):
    lado = 'frente' if frente else 'costas'
    path = Path(__file__).parent / pessoa / f'{peca}-{lado}.png'
    img = Image.open(path).convert('RGB')
    # The small source atlas is antialiased before projection to keep individual cloth folds coherent.
    return ImageEnhance.Contrast(img.resize((96,104),Image.Resampling.LANCZOS)).enhance(1.07)

def curvatura(perfil,altura):
    for a,b in zip(perfil,perfil[1:]):
        if altura<=b[0]:
            f=(altura-a[0])/(b[0]-a[0])
            return tuple(a[i]+(b[i]-a[i])*f for i in (1,2,3))
    return perfil[-1][1:]

def painel(pintor,pessoa,peca,perfil,deslocamento_x,oscilacao_z):
    # Map both painted sides continuously around the cylinder. The seam at the flanks is short and stays in shade.
    topo=perfil[-1][0]
    base=perfil[0][0]
    linhas=max(10,round((topo-base)*1.35))
    segmentos=64
    tex={frente:tecido(pessoa,peca,frente).load() for frente in [False,True]}
    curvas=[]
    for j in range(linhas+1):
        z=base+(topo-base)*j/linhas
        curvas.append((z,*curvatura(perfil,z)))
    angulos=[(sin(2*pi*i/segmentos),cos(2*pi*i/segmentos)) for i in range(segmentos+1)]
    for i in range(segmentos):
        seno,cosseno=angulos[i]
        sn2,cs2=angulos[i+1]
        sn=(seno+sn2)*.5
        cs=(cosseno+cs2)*.5
        vis=cs*pintor.dy-sn*pintor.dx
        if vis<-.035:continue
        frente=cs>=0
        u=max(0,min(95,round(47.5+46*sn*(1 if frente else -1))))
        luz=0.90+.11*max(0,vis)-.07*max(0,sn*pintor.dy+cs*pintor.dx)
        for j,((z,larg,prof,av),(z2,larg2,prof2,av2)) in enumerate(zip(curvas,curvas[1:])):
            v=round(103*(1-(j+.5)/linhas))
            c=tex[frente][u,v]
            cor=tuple(round(min(255,max(0,q*luz))) for q in c)
            pts=[(deslocamento_x+seno*larg,av+cosseno*prof,z+oscilacao_z),
                 (deslocamento_x+sn2*larg,av+cs2*prof,z+oscilacao_z),
                 (deslocamento_x+sn2*larg2,av2+cs2*prof2,z2+oscilacao_z),
                 (deslocamento_x+seno*larg2,av2+cosseno*prof2,z2+oscilacao_z)]
            pintor.surface(pts,cor,2.55)

def pintar_tecidos(pintor,pessoa,largura,cintura,pescoco,x,bob,passo):
    w=largura
    tronco=[(cintura-2,w*.955,7.5,0),(cintura+2,w*.88,7.1,0),
            (pescoco-10,w*1.05,8.4,.5),(pescoco-6,w*1.10,8.1,.4),(pescoco-2,w*.87,6.6,.3),(pescoco+.5,5.8,5.2,.3)]
    painel(pintor,pessoa,'casaco',tronco,x,bob)
    if pessoa in ('tia_simoa','joana'):
        hem,width=(8,17) if pessoa=='tia_simoa' else (12,15)
        saia=[(hem,width*1.047,11.5,passo),(hem+5,width*1.02,11.2,passo),
              (cintura-7,w*1.04,8.1,0),(cintura-2.4,w*.91,7.1,0)]
        painel(pintor,pessoa,'saia',saia,x,bob, )

def membro(pintor,pessoa,peca,a,b,r0,r1,t0,t1):
    """Dobra o tecido no cotovelo ou joelho conservando o sentido do fio e a faixa de bainha."""
    comprimento=sqrt(sum((x-y)**2 for x,y in zip(a,b))) or 1
    vx,vy,vz=((y-x)/comprimento for x,y in zip(a,b))
    h=sqrt(vx*vx+vz*vz) or 1
    u=(-vz/h,0,vx/h)
    v=(vy*u[2],vz*u[0]-vx*u[2],-vy*u[0])
    if v[1]<0:v=tuple(-q for q in v)
    rows=max(6,round(comprimento));cols=32
    tex={side:tecido(pessoa,peca,side).load() for side in [True,False]}
    def local(angle,f):
        sn=sin(angle); cs=cos(angle);rad=(r0+(r1-r0)*f)*1.025
        return tuple(x+(y-x)*f+rad*(sn*uu+cs*vv) for x,y,uu,vv in zip(a,b,u,v))
    for i in range(cols):
        t=(i+.5)*2*pi/cols
        normal=tuple(sin(t)*uu+cos(t)*vv for uu,vv in zip(u,v))
        fac=normal[1]*pintor.dy-normal[0]*pintor.dx
        if fac<-.03:continue
        front=cos(t)>=0
        ix=max(0,min(95,round(47.5+45*sin(t)*(1 if front else -1))))
        lum=.87+.12*max(0,fac)-.05*(normal[0]*pintor.dy+normal[1]*pintor.dx)
        for j in range(rows):
            yy=max(0,min(103,round(103*(t0+(t1-t0)*(j+.5)/rows))))
            col=tuple(min(255,round(n*lum)) for n in tex[front][ix,yy])
            pintor.surface([local(i*2*pi/cols,j/rows),local((i+1)*2*pi/cols,j/rows),local((i+1)*2*pi/cols,(j+1)/rows),local(i*2*pi/cols,(j+1)/rows)],col,1.1)
