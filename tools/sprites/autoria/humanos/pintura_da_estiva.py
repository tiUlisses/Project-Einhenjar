"""Peças pintadas da Estiva; as marcas são tomadas em cada matriz normalizada a 100 × 200."""
from functools import lru_cache
from math import hypot
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageOps
from herois_inteiros import VISTAS

ORIGEM = Path(__file__).resolve().parent / 'matrizes-corpo' / 'capoeirista'
VIRADAS = (3, 4, 5)
R = Image.Resampling

# Pescoço, quadril e contorno do tecido por altura (y, esquerda, direita).
TRONCO = {
    'S': ((50,48),(50,108),[(47,40,60),(53,34,67),(60,27,73),(72,27,74),(84,29,72),(95,26,74),(105,25,75),(110,29,71)]),
    'SE':((55,49),(53,108),[(46,46,62),(53,36,72),(59,29,79),(73,31,78),(84,33,77),(96,27,80),(106,29,78),(110,34,74)]),
    'L': ((53,48),(50,108),[(46,42,60),(52,29,67),(59,25,77),(69,27,86),(80,29,84),(94,32,84),(106,29,79),(110,34,72)]),
    'NE':((54,48),(51,108),[(46,42,60),(53,33,67),(59,21,76),(73,23,78),(86,28,74),(97,28,72),(107,26,74),(110,32,70)]),
    'N': ((50,48),(50,108),[(47,39,62),(54,32,69),(60,25,74),(72,25,75),(85,29,73),(98,27,75),(105,25,76),(110,29,72)]),
}
# Ombro, cotovelo e centro dos dedos em cada lado da matriz.
BRACOS = {
    'S': (((23,66),(14,90),(9,122)),((77,66),(86,90),(91,122))),
    'SE':(((23,65),(15,90),(17,123)),((76,66),(85,91),(93,120))),
    'L': (((39,64),(37,92),(57,124)),((39,64),(37,92),(57,124))),
    'NE':(((19,66),(14,89),(18,114)),((67,64),(66,91),(87,122))),
    'N': (((22,67),(13,92),(8,122)),((78,66),(87,92),(92,122))),
}
# Quadril, joelho, tornozelo e sola. Em perfil as duas pernas se sobrepõem parcialmente.
PERNAS = {
    'S': (((36,107),(29,145),(24,174),(19,197)),((62,107),(71,145),(75,173),(82,197))),
    'SE':(((35,106),(32,144),(28,174),(24,197)),((62,106),(68,143),(72,170),(77,191))),
    'L': (((43,107),(30,147),(27,174),(33,198)),((62,106),(58,144),(59,169),(66,190))),
    'NE':(((32,106),(30,141),(22,168),(23,190)),((58,106),(63,145),(68,173),(75,197))),
    'N': (((37,107),(29,144),(23,174),(19,197)),((63,107),(72,144),(77,174),(82,197))),
}


@lru_cache(16)
def cabeca(d,cabelo):
    vista=VISTAS[d]
    with Image.open(ORIGEM/'rostos-pintados.webp') as m:
        j=('S','SE','L','NE','N').index(vista); w,h=m.size
        img=m.crop((round(j*w/5),cabelo*h//2,round((j+1)*w/5),(cabelo+1)*h//2))
    img=img.crop(img.getchannel('A').point(lambda a:255 if a>20 else 0).getbbox())
    altura=32 if cabelo==0 else 30
    img=img.resize((round(img.width*altura/img.height),altura),R.LANCZOS)
    nuca={'S':.50,'SE':.45,'L':.43,'NE':.52,'N':.5}[vista]
    ax=round((img.width-1)*nuca)
    if d in VIRADAS:
        img=ImageOps.mirror(img); ax=img.width-1-ax
    return img,(ax,img.height-2)


@lru_cache(12)
def matriz(vista,roupa):
    with Image.open(ORIGEM/f'c0-r{roupa}'/'livre'/(vista+'.png')) as f:
        return f.convert('RGBA')


@lru_cache(2)
def calca_de_perfil(roupa):
    # A mão original esconde parte da calça na matriz lateral. A dobra atrás
    # do punho vem da face visível da mesma perna, seguindo a altura da barra.
    calca=matriz('L',roupa).copy()
    w,h=calca.size
    px=calca.load()
    for y in range(round(h*.502),round(h*.654)):
        for x in range(round(w*.20),round(w*.65)):
            r,g,b,a=px[x,y]
            if a and r>b*1.19 and r>g*1.10:
                amostra=px[round(w*.66)+(x%3),y]
                px[x,y]=(*amostra[:3],a)
    return calca


def inter(a,b,t):
    return (a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t)


def faixas(a,b,largura,especificacao):
    linhas=[]
    for t,raio in especificacao:
        x,y=inter(a,b,t)
        linhas.append((y,x-raio*100/largura,x+raio*100/largura))
    return linhas


@lru_cache(380)
def segmento(vista,roupa,membro,lado,sombra):
    img=matriz(vista,roupa)
    if membro=='peito':
        a,b,linhas=TRONCO[vista]
    elif membro in ('manga','punho'):
        a,b,c=BRACOS[vista][lado]
        if membro=='manga':
            perfis=[(-.22,3.3),(.08,7.4),(.55,8.1),(.88,7.85),(1.06,6.2)]
        else:
            a,b=b,c
            perfis=[(-.06,4.9),(.12,6),(.5,5.7),(.73,4.4),(.84,5.7),(1.03,6.4),(1.22,4.8)]
        linhas=faixas(a,b,img.width,perfis)
    else:
        a,b,c,sola=PERNAS[vista][lado]
        if membro=='coxa':
            perfis=[(-.12,9.1),(.1,10.4),(.48,12),(.77,12),(1.13,10.8)]
        elif membro=='canela':
            a,b=b,c
            perfis=[(-.16,10.3),(.11,12.4),(.53,12.3),(.8,10.5),(1.09,7.3)]
        else:
            a,b=c,sola
            perfis=[(-.1,5.5),(.14,6),(.62,6.7),(.87,9.5),(1.03,11.6)]
        linhas=faixas(a,b,img.width,perfis)
    if vista=='L' and membro=='coxa':
        img=calca_de_perfil(roupa)
    pol=[(l,y) for y,l,r in linhas]+[(r,y) for y,l,r in reversed(linhas)]
    def pixels(pt):
        return pt[0]*img.width/100.,pt[1]*img.height/200.
    mask=Image.new('L',img.size)
    ImageDraw.Draw(mask).polygon([pixels(q) for q in pol],fill=255)
    parte=ImageEnhance.Brightness(img).enhance(.84) if sombra else img.copy()
    parte.putalpha(ImageChops.multiply(img.getchannel('A'),mask))
    return parte,pixels(a),pixels(b)


def pintar(d,roupa,membro,indice,destino,fim,escala,longe=False):
    parte,a,b=segmento(VISTAS[d],roupa,membro,indice,longe)
    u,v=b[0]-a[0],b[1]-a[1]
    n=hypot(u,v);u,v=u/n,v/n
    dx,dy=fim[0]-destino[0],fim[1]-destino[1]
    m=hypot(dx,dy)
    e,f=(dx/m,dy/m) if m>.001 else (0.,1.)
    # O membro encurta na direção da câmera, preservando a largura pintada.
    eixo=max(.15,m/n)
    trans=(-1 if d in VIRADAS else 1)/escala
    xx=u*e/eixo+v*f*trans;xy=u*f/eixo-v*e*trans
    yx=v*e/eixo-u*f*trans;yy=v*f/eixo+u*e*trans
    ox=a[0]-xx*destino[0]-xy*destino[1]
    oy=a[1]-yx*destino[0]-yy*destino[1]
    return parte.transform((128,128),Image.Transform.AFFINE,(xx,xy,ox,yx,yy,oy),R.BICUBIC)


def indice_lado(d,lado):
    lado=-lado if d in VIRADAS else lado
    return int(lado>0) if VISTAS[d] in ('N','NE') else int(lado<0)


def perna(d,roupa,p,lado,juntas,longe,chute,vetor):
    indice=indice_lado(d,lado)
    a,b,c=map(p,juntas)
    fx,fy=vetor
    tornozelo=(c[0]-fx*.8,c[1]-6.7)
    if chute:
        tornozelo=(c[0]-fx*5.5,c[1]+1.5-fy*2)
    sola=(c[0]+fx*2.4,c[1]+2.6+fy*.7)
    fim=pintar(d,roupa,'pe',indice,tornozelo,sola,.55,longe)
    fim.alpha_composite(pintar(d,roupa,'canela',indice,b,tornozelo,.50,longe))
    fim.alpha_composite(pintar(d,roupa,'coxa',indice,a,b,.52,longe))
    return fim,sola


def braco(d,roupa,p,lado,juntas,longe,guarda):
    indice=indice_lado(d,lado)
    a,b,c=map(p,juntas)
    mao=pintar(d,roupa,'punho',indice,b,c,.56,longe)
    manga=pintar(d,roupa,'manga',indice,a,b,.51,longe)
    # A mão sobe diante da manga quando o cotovelo dobra para a guarda.
    fundo,frente=(manga,mao) if guarda else (mao,manga)
    fundo.alpha_composite(frente)
    return fundo,c
