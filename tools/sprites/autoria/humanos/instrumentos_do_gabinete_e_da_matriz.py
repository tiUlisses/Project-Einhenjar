"""Instrumentos da Escola e da Matriz. Os pontos são medidos nas palmas das pinturas.

As marcas percorrem a mesma malha, espelhamento e registro de chão da figura. A
haste de duas mãos passa pelos dois pontos. O polegar cobre a madeira por último.
"""
from concurrent.futures import ProcessPoolExecutor
from functools import lru_cache
from math import hypot
from pathlib import Path
import hashlib
from PIL import Image, ImageChops, ImageDraw

from animar import Art, STATES
import herois_inteiros as herois

ROOT = Path(__file__).resolve().parents[4]
VISUAIS = ROOT / 'assets/visuais'
ORIG_BASE = herois.base
ORIG_PASSO = herois.planos_passo
VISTAS = ('L', 'SE', 'S', 'NE', 'N')
# Frações da caixa da pintura original: punho dianteiro e palma de apoio.
GUARDA = {
    'mago': ((.93,.35,.40,.47),(.93,.35,.32,.45),(.31,.45,.67,.38),(.93,.35,.22,.45),(.93,.35,.24,.45)),
    'acolito': ((.93,.37,.36,.47),(.93,.39,.32,.45),(.23,.40,.68,.47),(.93,.36,.20,.49),(.93,.36,.22,.48)),
}
LIVRE = {
    'mago': ((.47,.63,.67,.62),(.20,.65,.88,.64),(.14,.64,.91,.64),(.88,.64,.21,.60),(.91,.64,.12,.63)),
    'acolito': ((.48,.65,.69,.64),(.18,.65,.92,.64),(.12,.65,.88,.65),(.87,.66,.19,.62),(.90,.64,.13,.64)),
}
SENTAR = ((.68,.61,.55,.64),(.55,.59,.70,.61),(.31,.60,.68,.60),(.71,.63,.49,.60),(.72,.65,.35,.65))
ITENS = {
    'mago': ('cajado_de_aprendiz','cajado_de_poste','cajado_de_veio_azul','cajado_de_manometro',
             'diapasao_de_aprendiz','diapasao_de_afinador','caderno_de_formulas','memorias_do_gabinete'),
    'acolito': ('bordao_de_romeiro','bordao_de_pau_ferro','bordao_do_sineiro','bordao_da_procissao',
               'terco_de_coquinho','terco_de_contas_de_lagrima'),
}
MARCAS = ((255,0,250,255),(0,255,255,255))
MADEIRA = ('#372c33','#664531','#9a6c44','#cf9860')
LATAO = ('#544137','#81593e','#c18d51','#f5ce85')
AÇO = ('#363d4a','#586475','#8da2a2','#c9d3c2')
PELES = {'mago':('#804e38','#c27d49','#e9ab69','#f3c18b'),
         'acolito':('#674138','#a3633f','#cb8856','#e9ad70')}

def matriz_de_pontos(classe,vista,box,banco):
    x,y,w,h=box
    tabela = GUARDA[classe] if banco in ('guarda','combate') else SENTAR if banco=='sentar' else LIVRE[classe]
    a,b,c,d=tabela[VISTAS.index(vista)]
    return ((x+a*w,y+b*h),(x+c*w,y+d*h))

@lru_cache(180)
def base_marcada(classe,vista,cabelo,roupa,banco):
    im,box=ORIG_BASE(classe,vista,cabelo,roupa,banco)
    copia=im.copy()
    draw=ImageDraw.Draw(copia)
    for (x,y),cor in zip(matriz_de_pontos(classe,vista,box,banco),MARCAS):
        x,y=round(x),round(y)
        draw.rectangle((x-2,y-2,x+2,y+2),fill=cor)
    return copia,box

@lru_cache(160)
def passo_marcado(classe,vista,cabelo,roupa):
    return ORIG_PASSO.__wrapped__(classe,vista,cabelo,roupa)

@lru_cache(450)
def palmas(classe,d,estado,i,cabelo,roupa):
    if estado == 'andar':
        from passada_pintada import marcas
        juntas=marcas(classe,d,i,cabelo,roupa)
        return juntas['mao_direita'], juntas['mao_esquerda']
    # A injeção é exclusiva ao processo de autoria; o PNG publicado recebe a pintura limpa.
    herois.base,herois.planos_passo=base_marcada,passo_marcado
    try:
        im=herois.juntar(herois.camadas(classe,d,estado,i,False,cabelo,roupa))
    finally:
        herois.base,herois.planos_passo=ORIG_BASE,ORIG_PASSO
    rgba=im.load()
    candidatos=[[],[]]
    for y in range(4,111):
        for x in range(4,124):
            r,g,b,a=rgba[x,y]
            if a<140 or b<165: continue
            if r>185 and g<80: candidatos[0].append((x,y))
            elif g>180 and r<75: candidatos[1].append((x,y))
    if any(not c for c in candidatos):
        raise ValueError(('palma ausente',classe,d,estado,i,cabelo,roupa))
    return tuple((sum(x for x,_ in c)/len(c),sum(y for _,y in c)/len(c)) for c in candidatos)

def normal(dx,dy):
    tamanho=hypot(dx,dy)
    return dx/tamanho,dy/tamanho

def alcance(x,y,dx,dy,alvo):
    # Folga para a tala de latão, fita ou cristal no topo da vara.
    for pos,delta,limbaixo,limalto in ((x,dx,9,118),(y,dy,9,100)):
        if delta>1.e-5: alvo=min(alvo,(limalto-pos)/delta)
        if delta<-1.e-5: alvo=min(alvo,(limbaixo-pos)/delta)
    return max(0,alvo)

def dedos(a,classe,p,espelho):
    x,y=p
    s=-1 if espelho else 1
    pele=PELES[classe]
    a.polygon([(x-2*s,y-.8),(x-.4*s,y-2.1),(x+2.1*s,y-1.2),(x+1.5*s,y+.7),(x-.7*s,y+1.3)],
              pele[2],pele[0],.65)
    a.line([(x-1.4*s,y-.9),(x-.35*s,y-1.3),(x+.8*s,y-1.2)],pele[3],.8)
    a.line([(x-.5*s,y+.65),(x+.8*s,y+.15)],pele[1],.7)

def instrumento(item,classe,d,estado,p,apoio):
    a=Art()
    x,y=p
    oeste=d in (3,4,5)
    frente=(1, .707, 0, -.707, -1,-.707,0,.707)[d]
    ativo=estado in ('guarda','acao','queda')
    if item in ('caderno_de_formulas','memorias_do_gabinete'):
        x,y=apoio
        s=-1 if oeste else 1
        tamanho=7.6 if abs(frente)>.95 else 9.
        def pr(u,v): return x+s*u,y+v
        def plano(poly,cor,borda):
            a.polygon([pr(u,v) for u,v in poly],cor,borda,.75)
        couro='#714733' if item=='caderno_de_formulas' else '#383f57'
        plano([(-tamanho,-6),(-2,-4),(0,-3),(tamanho-1,-7),(tamanho,-1),(1,5),(-tamanho+1,1)],couro,'#3f3235')
        plano([(-tamanho+.7,-6),(-3,-5),(0,-3),(.2,3),(-tamanho+1,.3)],'#efd7a1','#a18260')
        plano([(0,-3),(tamanho-1,-7),(tamanho-.4,-1),(1,3.2)],'#d8bc8c','#a18260')
        for altura in (-3.1,-1.4):
            a.line([pr(-tamanho+2,altura),pr(-3,altura+1)],'#92704e',.7)
        a.line([pr(1,-2),pr(tamanho-2,-4)],'#92704e',.7)
        dedos(a,classe,apoio,oeste)
        return a.finish()
    if item.startswith('terco_'):
        x,y=apoio
        roca='#795335' if item.endswith('coquinho') else '#829795'
        contas=[(-1,0),(-3,3),(-4,6),(-3,9),(0,11.5),(3,9.3),(4,6),(3,3)]
        pts=[(x+u,y+v) for u,v in contas]
        a.line(pts+[pts[0]],'#533b35',1.1)
        for px,py in pts:
            a.oval(px,py,1.1,1.2,roca,'#533b35')
            a.oval(px-.25,py-.35,.32,.35,'#e4c48e')
        a.line([(x,y+12),(x,y+15)],LATAO[2],1.3)
        a.line([(x-1.3,y+13),(x+1.3,y+13)],LATAO[2],1.2)
        dedos(a,classe,apoio,oeste)
        return a.finish()

    cajado=item.startswith('cajado_')
    garfo=item.startswith('diapasao_')
    duas_maos=cajado and ativo
    if duas_maos:
        ax,ay=apoio
        dx,dy=normal(x-ax,y-ay)
    else:
        inclina=(.23+.18*abs(frente)) * (1 if x>=apoio[0] else -1)
        # Nas duas laterais, um braço estendido ainda deixa o bordão em pé por inteiro.
        inclina=min(inclina,(117-x)/40.) if inclina>0 else max(inclina,(10-x)/40.)
        dx,dy=normal(inclina,-1)
    nx,ny=-dy,dx
    dist=hypot(x-apoio[0],y-apoio[1]) if duas_maos else 0
    ponta=alcance(x,y,dx,dy,23 if duas_maos else 25 if garfo else 40)
    cabo=alcance(x,y,-dx,-dy,dist+13 if duas_maos else 15 if garfo else 28)
    def q(t,v=0):return (x+t*dx+v*nx,y+t*dy+v*ny)
    madeira=('#30292c','#524238','#745740','#a07a51') if 'pau_ferro' in item else MADEIRA
    a.line([q(-cabo),q(ponta)],madeira[0],3.6)
    a.line([q(-cabo+.5,-.35),q(ponta,-.35)],madeira[2],2.05)
    a.line([q(-cabo+3,-.8),q(ponta-2,-.8)],madeira[3],.60)
    a.line([q(-cabo),q(-cabo+2)],AÇO[2],2.15)
    a.line([q(-3),q(3)],madeira[1],2.8)
    a.line([q(ponta-3),q(ponta)],LATAO[2],3.1)
    if garfo:
        altura=7.0 if 'afinador' in item else 5.3
        if 'afinador' in item:
            a.line([q(ponta-6,-1.4),q(ponta-6,1.4)],LATAO[3],1.3)
        a.line([q(ponta+.4,-2.6),q(ponta,-2.6),q(ponta,2.6),q(ponta+altura,2.6)],AÇO[0],2)
        for lado in (-1,1):
            a.line([q(ponta,lado*2.5),q(ponta+altura,lado*2.5)],AÇO[3] if lado==-1 else AÇO[2],1.3)
    elif cajado:
        luz='#8098cc' if 'azul' in item else '#72c2bc'
        if 'manometro' in item:
            cx,cy=q(ponta+1);a.oval(cx,cy,3.4,3.7,LATAO[2],LATAO[0]);a.oval(cx,cy,2.7,2.8,'#eadbb3')
            a.line([(cx,cy),(cx+1.5,cy-1.3)],'#853f3b',1)
        elif 'poste' in item:
            a.polygon([q(ponta-3,-2),q(ponta+3,-2.4),q(ponta+4,2),q(ponta-3,2.2)],'#80b8a0','#49645c',.85)
            a.line([q(ponta+3,-2.5),q(ponta+3,2.4)],LATAO[3],1.4)
            a.line([q(ponta-2,-.8),q(ponta+1,-1)],'#dfefd4',.8)
        else:
            a.polygon([q(ponta-1,-2.7),q(ponta+2,-2.9),q(ponta+5.9,-.3),q(ponta+2.2,2.5),q(ponta-1,2)],luz,'#39525b',.8)
            a.line([q(ponta+.4,-1.6),q(ponta+3.7,-.3)],'#d6eee0',.85)
    elif 'romeiro' in item:
        a.polygon([q(ponta-1,1),q(ponta-3,3.5),q(ponta-10,5.1),q(ponta-7,2),q(ponta-4,1)],'#b85745','#714039',.65)
        a.line([q(ponta-1,-1.5),q(ponta-1,1.5)],'#e4b173',1)
    elif 'sineiro' in item:
        cx,cy=q(ponta+1);a.oval(cx,cy,2.6,2.6,LATAO[2],LATAO[0])
    elif 'procissao' in item:
        a.polygon([q(ponta,2),q(ponta+4),q(ponta,-2)],AÇO[2],AÇO[0])
    if duas_maos: dedos(a,classe,apoio,not oeste)
    dedos(a,classe,p,oeste)
    return a.finish()

def objeto_visivel(item,classe,d,estado,pts,corpo):
    arte=instrumento(item,classe,d,estado,*pts)
    if d in (5,6,7):
        # Em vista posterior, a madeira e as páginas passam por trás do ombro.
        mascara=corpo.getchannel('A').copy()
        draw=ImageDraw.Draw(mascara)
        for x,y in pts:
            draw.ellipse((x-3.2,y-3,x+3.2,y+3),fill=0)
        arte.putalpha(ImageChops.multiply(arte.getchannel('A'),ImageChops.invert(mascara)))
    return arte

def camadas_equipadas(classe,d,estado,i,cabelo,roupa):
    planos=herois.camadas(classe,d,estado,i,False,cabelo,roupa)
    if estado!='sentar':
        pts=palmas(classe,d,estado,i,cabelo,roupa)
        planos[4]=objeto_visivel(ITENS[classe][0],classe,d,estado,pts,herois.juntar(planos))
    return planos

def publicar_objetos(classe,cabelo,roupa):
    folhas={item:Image.new('RGBA',(3840,1024)) for item in ITENS[classe]}
    prefixo=f'{classe}_c{cabelo}_r{roupa}'
    for d in range(8):
        coluna=0
        for estado,(n,_) in STATES.items():
            for i in range(n):
                if estado!='sentar':
                    pts=palmas(classe,d,estado,i,cabelo,roupa)
                    corpo=herois.juntar(herois.camadas(classe,d,estado,i,False,cabelo,roupa))
                    for item,atlas in folhas.items():
                        efeito=objeto_visivel(item,classe,d,estado,pts,corpo)
                        atlas.paste(efeito,(coluna*128,d*128))
                coluna+=1
    pasta=VISUAIS/'equipamentos'/'instrumentos'
    pasta.mkdir(parents=True,exist_ok=True)
    for item,atlas in folhas.items():
        destino=pasta/f'{prefixo}_{item}.png'
        atlas.save(destino,compress_level=7)
        modelo=VISUAIS/'equipamentos'/'chapeu_mago.png'
        antigo='res://'+modelo.relative_to(ROOT).as_posix()
        novo='res://'+destino.relative_to(ROOT).as_posix()
        meta=modelo.with_suffix('.png.import').read_text()
        origem=f'{modelo.name}-{hashlib.md5(antigo.encode()).hexdigest()}'
        cache=f'{destino.name}-{hashlib.md5(novo.encode()).hexdigest()}'
        destino.with_suffix('.png.import').write_text(meta.replace(antigo,novo).replace(origem,cache))
    # O corpo armado usa a mesma silhueta da pintura livre. As duas referências
    # conservam o próprio nome para o provador e os cabelos durante a queda.
    base_ancora=VISUAIS/'ancoras'/f'{prefixo}_livre.json'
    armada=VISUAIS/'ancoras'/f'{prefixo}_equipado.json'
    armada.write_text(base_ancora.read_text().replace(prefixo+'_livre',prefixo+'_equipado'))
    print(prefixo,len(folhas),'instrumentos',flush=True)

if __name__=='__main__':
    with ProcessPoolExecutor(4) as pool:
        trabalhos=[pool.submit(publicar_objetos,classe,c,r) for classe in ITENS for c in range(2) for r in range(2)]
        for trabalho in trabalhos:trabalho.result()
