"""Punhos da Academia e da Trilha, medidos nas pinturas em células de 128 px."""
from functools import lru_cache
from animar import Art, Limb, cat

VISTAS = ('S', 'SE', 'L', 'NE', 'N')
# Ordem c0-r0, c0-r1, c1-r0, c1-r1. Sabre e broquel pertencem a braços opostos.
# Em perfil a mão distante fica atrás do flanco e o broquel mostra a borda.
ACADEMIA = (
    (((49,75),(79,75)),((52,75),(78,75)),((64,75),(59,74)),((76,75),(50,75)),((81,75),(54,75))),
    (((47,75),(76,75)),((52,75),(78,75)),((64,75),(59,74)),((75,75),(48,75)),((76,75),(48,75))),
    (((48,74),(80,74)),((54,74),(81,74)),((63,74),(58,73)),((77,74),(48,73)),((79,74),(49,74))),
    (((48,73),(79,73)),((54,73),(81,73)),((63,73),(58,72)),((77,73),(49,73)),((83,72),(51,72))),
)
TRILHA = (
    ((76,75),(80,75),(65,75),(50,75),(49,75)),
    ((76,74),(80,74),(65,74),(50,74),(49,74)),
    ((78,75),(80,75),(65,75),(50,75),(49,75)),
    ((78,74),(80,74),(65,74),(50,74),(49,74)),
)

def dedos(art, p, pele, lado):
    x, y = p
    r,g,b = pele
    linha = tuple(round(v*.60) for v in pele)
    luz = (min(255,r+35), min(255,g+23), min(255,b+11))
    art.line([(x-1.5*lado,y-1.4),(x+1.1*lado,y-1.1),(x+1.6*lado,y+.2)],linha,2.2)
    art.line([(x-1.35*lado,y-1.4),(x+.7*lado,y-1.0),(x+1.1*lado,y-.2)],pele,1.5)
    art.line([(x-1.1*lado,y-.1),(x+.65*lado,y+.55)],luz,.8)

def sabre(p, vista, pele):
    x,y = p
    # Inclina para o exterior no repouso, com o punho no eixo do gume.
    dx = {'S':-14,'SE':-10,'L':12,'NE':16,'N':14}[vista]
    fio = Limb(p,(x+dx,y+19))
    art = Art()
    fio.patch(art,[(.17,-1.3),(.42,-1.6),(.71,-2.6),(.89,-3.1),(1.02,-4.0),
                   (.88,-1.3),(.63,.7),(.36,1.15),(.18,1.15)],'#a3aaae','#3a4248')
    fio.line(art,[(.21,.8),(.55,.45),(.82,-1.0),(.98,-3.4)],'#f6e4cb',1.0)
    fio.line(art,[(-.12,0),(.18,0)],'#49302c',2.6)
    fio.line(art,[(.15,-2.6),(.20,-1.5),(.17,2.5),(.09,2.7)],'#d59c4d',1.5)
    fio.line(art,[(-.15,-1.2),(-.15,1)],'#d4a159',1.1)
    dedos(art,p,pele,-1 if dx<0 else 1)
    return art.finish()

def broquel(p,vista):
    x,y=p
    dx = {'S':2,'SE':2,'L':-5,'NE':-2,'N':-2}[vista]
    cx,cy=x+dx,y-1
    rx={'S':7.9,'SE':6.5,'L':4.3,'NE':5.9,'N':7.3}[vista]
    art=Art()
    art.oval(cx,cy,rx+1.,11.,'#ad7945','#432e31')
    art.oval(cx,cy,rx,9.85,'#704832','#f0bc6c')
    art.oval(cx,cy,rx*.76,8.1,'#89603d','#533b35')
    art.line([(cx-rx*.47,cy-5.7),(cx-rx*.54,cy-.2),(cx-rx*.33,cy+5.7)],'#c18c57',.8)
    art.oval(cx,cy,rx*.30,3.15,'#be9051','#55423b')
    art.oval(cx-.55,cy-.8,.75,.85,'#ecbe73')
    return art.finish()

def arco(p,vista,pele):
    x,y = p
    s = -1 if vista in ('N','NE') else 1
    # Mesmo arco recurvo das poses de tiro, baixado para fora da perna.
    # A extremidade inferior inclina em direção ao plano do chão e não o atravessa.
    def q(u,v):
        return (x+s*u,y+v)
    vareta=[q(12,-28),q(13,-25),q(13,-21),q(11,-15),q(7,-9),
            q(2,-3),p,q(-2,3),q(-4,10),q(-9,16),q(-16,21),q(-23,24),q(-27,24)]
    art=Art()
    art.line([vareta[0],vareta[-1]],'#342f2e',1.1)
    art.line([vareta[0],vareta[-1]],'#bda37e',.6)
    art.line(cat(vareta,5),'#462e29',2.8)
    art.line(cat(vareta[:7],5),'#b47b4e',1.1)
    art.line(cat(vareta[7:],5),'#a16d44',1.1)
    art.line([q(.4,-2.6),q(-.35,3)],'#594131',2.5)
    dedos(art,p,pele,s)
    return art.finish()

@lru_cache(40)
def equipamento(classe,vista,cabelo,roupa):
    from herois_inteiros import base, vazia
    imagem,_=base(classe,vista,cabelo,roupa,'livre')
    indice=2*cabelo+roupa
    j=VISTAS.index(vista)
    fundo,frente=vazia(),vazia()
    if classe=='arqueiro':
        p=TRILHA[indice][j]
        frente=arco(p,vista,imagem.getpixel(p)[:3])
    else:
        p,b=ACADEMIA[indice][j]
        escudo=broquel(b,vista)
        if vista in ('L','SE','NE'):
            fundo=escudo
        else:
            frente=escudo
        frente.alpha_composite(sabre(p,vista,imagem.getpixel(p)[:3]))
    return fundo,frente
