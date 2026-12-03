"""Anima os desenhos integrais das ameaças em células RGBA de 128 px.

O metatarso da perna plantada fica em (64,107) no cais. Cada ator possui
cinco rotações originais, cinco preparos, cinco golpes e cinco quedas.
Os quadros de contato da marcha podem ser pintados como passo-a e passo-b.
"""
import argparse
import sys
from functools import lru_cache
from pathlib import Path

from PIL import Image, ImageFilter, ImageOps

FONTES = Path(__file__).resolve().parent
sys.path.insert(0, str(FONTES.parent / 'compacto'))
import exportar

# Altura na câmera de jogo, antes do zoom, e pesos do gesto de contato.
ALTURAS = {'o-cobrador': 98, 'capanga-dos-studart': 89, 'atirador-de-aluguel': 94,
           'devedor': 80, 'fuliginoso': 85, 'automato-de-lume': 99}
VISTA = {'L': 'L', 'SE': 'SE', 'S': 'S', 'SO': 'SE', 'O': 'L', 'NO': 'NE', 'N': 'N', 'NE': 'NE'}
SENTIDO = {'S': (0, 1), 'SE': (.707, .707), 'L': (1, 0), 'NE': (.707, -.707), 'N': (0, -1)}
SEQUENCIAS = (
    (('base', 0), ('base', .60), ('base', 1), ('base', .35)),
    (('passo-a', .90), ('passo-a', .36), ('base', .16), ('passo-b', -.90), ('passo-b', -.36), ('base', -.16)),
    (('preparo', 0), ('preparo', .45), ('preparo', 1), ('preparo', .25)),
    (('preparo', -.56), ('preparo', -.95), ('acao', .90), ('acao', .38), ('preparo', -.12)),
    (('base', -.86), ('base', -.48), ('base', -.12)),
    (('base', -.28), ('preparo', -.92), ('queda', .88), ('queda', .10)),
)
LADO = 128
SOLO = 107
SUPER = 2


@lru_cache(None)
def original(ator, vista, pose):
    pasta = FONTES / ator
    nome = vista + '.png' if pose == 'base' else pose + '-' + vista + '.png'
    if pose.startswith('passo-') and not (pasta / nome).is_file():
        return original(ator, vista, 'base')
    with Image.open(pasta / nome) as arquivo:
        im = arquivo.convert('RGBA')
    bbox = im.getchannel('A').getbbox()
    if not bbox:
        raise ValueError(f'Matriz vazia em {pasta/nome}')
    return im.crop(bbox)


def limitar(valor, menor, maior):
    return max(menor, min(valor, maior))


def centro_pernas(im):
    """O eixo passa pelo terço inferior do tronco, mesmo com uma arma longa."""
    baixo = im.crop((0, round(im.height*.68), im.width, round(im.height*.92)))
    bbox = baixo.getchannel('A').point(lambda a: 255 if a > 127 else 0).getbbox()
    return im.width/2 if not bbox else (bbox[0]+bbox[2])/2


@lru_cache(None)
def registrar(ator, vista, pose):
    im = original(ator, vista, pose)
    base = original(ator, vista, 'base')
    altura = ALTURAS[ator]
    if pose == 'queda':
        # Em escorço a figura de frente permanece mais curta do que em perfil.
        largura = altura*(.89 if vista in ('S','N') else 1.05)
        escala = min(largura/im.width, altura*.60/im.height)
        eixo = im.width/2
    else:
        fracao = 1
        if pose in ('preparo','acao'):
            fracao = limitar(im.height/base.height, .76, 1.04)
        if pose.startswith('passo-'):
            fracao = .985
        eixo = centro_pernas(im)
        escala = min(altura*fracao/im.height, 57/max(eixo,1), 57/max(im.width-eixo,1))
    w,h = max(1,round(im.width*escala*SUPER)), max(1,round(im.height*escala*SUPER))
    fig = im.resize((w,h),Image.Resampling.LANCZOS)
    tela = Image.new('RGBA',(LADO*SUPER,LADO*SUPER))
    tela.alpha_composite(fig, (int(round(64*SUPER-eixo*w/im.width)), SOLO*SUPER-h))
    if ator == 'o-cobrador' and pose.startswith('passo-'):
        # O livro fechado fica junto ao peito durante a caminhada. O painel
        # superior da casaca acompanha as passadas a partir da costura na anca.
        colete = registrar(ator, vista, 'base')
        anca = int((SOLO-altura*.375)*SUPER)
        mascara = Image.new('L', tela.size)
        for y in range(anca+4):
            mistura = round(255*limitar((anca+4-y)/7, 0, 1))
            mascara.paste(mistura, (0,y,tela.width,y+1))
        tela = Image.composite(colete,tela,mascara)
    return tela


def malha(altura, vista, estado, pose, chave, desenhado):
    """Deformação contínua em toda a figura, com o pé de apoio fixo no piso."""
    lateral, frontal = SENTIDO[vista]
    def amostra(x, y):
        corpo = limitar((SOLO-y)/altura, 0, 1)
        perna = limitar((.54-corpo)/.51, 0, 1)
        ombros = limitar((corpo-.15)/.57, 0, 1)
        lado = limitar((x-64)/6,-1,1)
        dx = dy = 0.
        if estado == 0:
            dy = -1.35*chave*ombros
            dx = .45*chave*ombros*lateral
        elif estado == 1:
            # Vistas frontais avançam em profundidade e o pé suspenso encurta.
            amplitude = .34 if desenhado else 1.
            dx = (5.4*lateral*lado*perna - 1.55*lateral*ombros)*chave*amplitude
            dy = (-max(0.,lado*chave)*5.8*perna*(.50+.50*abs(frontal))
                  - abs(chave)*1.65*ombros)*amplitude
        elif estado == 2:
            dy = 1.75*chave*ombros
            dx = -.95*lateral*chave*ombros
        elif estado == 3:
            dx = 4.0*lateral*chave*ombros
            dy = 2.7*frontal*chave*ombros
        elif estado == 4:
            dx = 5.5*lateral*chave*ombros
            dy = (2.1*frontal+1.5)*chave*ombros
        elif pose == 'queda':
            dy = -1.7*chave*ombros
            dx = 1.2*lateral*chave*ombros
        else:
            dy = -4.5*chave*ombros
            dx = 3.2*lateral*chave*ombros
        return ((x-dx)*SUPER,(y-dy)*SUPER)
    pontos = range(0,LADO+1,8)
    cantos = {(x,y):amostra(x,y) for y in pontos for x in pontos}
    quadrilateros = []
    for y in range(0,LADO,8):
        for x in range(0,LADO,8):
            origem = cantos[x,y] + cantos[x,y+8] + cantos[x+8,y+8] + cantos[x+8,y]
            quadrilateros.append(((x*SUPER,y*SUPER,(x+8)*SUPER,(y+8)*SUPER),origem))
    return quadrilateros


# Contato, transferência de peso e passagem. Cada tempo usa uma só pintura
# para conservar nítidos os dedos da mão, a lombada do livro e a coronha.
PASSOS_HUMANOS = {'o-cobrador','capanga-dos-studart','atirador-de-aluguel','devedor'}
INTERMEDIOS = {
    ('passo-a',.36): ('base',.45), ('base',.16): ('passo-b',.30),
    ('passo-b',-.36): ('base',.45), ('base',-.16): ('passo-a',.30),
}


@lru_cache(None)
def contornos(ator,vista,pose):
    """Contorno, centro e quartos de cada fileira da pintura a duas vezes o tamanho."""
    a=registrar(ator,vista,pose).getchannel('A')
    linhas=[]
    for y in range(0,a.height,2):
        faixa=list(a.crop((0,y,a.width,y+1)).getdata())
        xs=[x for x,v in enumerate(faixa) if v>=100]
        if len(xs)<5:
            linhas.append(None)
        else:
            linhas.append(tuple(xs[round((len(xs)-1)*t)] for t in (0,.2,.4,.6,.8,1.)))
    return linhas


@lru_cache(144)
def passagem(ator,vista,pose,outra,fracao):
    """Aproxima a passada da pose vizinha sem misturar a textura de duas mãos."""
    pintura=registrar(ator,vista,pose)
    origem=contornos(ator,vista,pose)
    vizinha=contornos(ator,vista,outra)
    w,h=pintura.size
    malha=[]
    topo=SOLO-ALTURAS[ator]
    for y,(atual,proxima) in enumerate(zip(origem,vizinha)):
        a,b=2*y,2*y+2
        inicio,fim=(0,w),(0,w)
        if atual and proxima:
            # A cartola e o rosto permanecem íntegros. A manga começa a
            # acompanhar a passagem logo abaixo da linha dos ombros.
            peso=fracao*limitar((y-topo-ALTURAS[ator]*.29)/12,0,1)
            inicio=(0,)+atual+(w,)
            deslocados=[x+(z-x)*peso for x,z in zip(atual,proxima)]
            if y>SOLO-12:
                # Uma ponta de bota chega antes da outra. O espaço vazio entre
                # as botas pode crescer sem esticar o couro da sola no contato.
                centro=(deslocados[0]+deslocados[-1])*.5
                centro_original=(atual[0]+atual[-1])*.5
                inteiros=sum(1 for a,b in zip(atual,atual[1:]) if b-a>=9*SUPER)
                rigidez=.25 if inteiros else .80
                deslocados=[x*(1-rigidez)+(centro+u-centro_original)*rigidez
                            for x,u in zip(deslocados,atual)]
            fim=(0,)+tuple(round(x) for x in deslocados)+(w,)
        for xa,xb,u,v in zip(inicio,inicio[1:],fim,fim[1:]):
            if u<v:
                malha.append(((u,a,v,b),(xa,a,xa,b,xb,b,xb,a)))
    return pintura.transform((w,h),Image.Transform.MESH,malha,Image.Resampling.BICUBIC)

def quadro(ator, direcao, estado, pose, chave):
    vista = VISTA[direcao]
    origem = registrar(ator,vista,pose)
    par = INTERMEDIOS.get((pose,chave)) if estado==1 and ator in PASSOS_HUMANOS else None
    if par:
        origem = passagem(ator,vista,pose,*par)
    desenhado = pose.startswith('passo-') and (FONTES/ator/(pose+'-'+vista+'.png')).is_file()
    im = origem.transform(origem.size, Image.Transform.MESH, malha(ALTURAS[ator],vista,estado,pose,chave,desenhado), Image.Resampling.BICUBIC)
    im = im.resize((LADO,LADO), Image.Resampling.LANCZOS)
    # Conserva o detalhe de rosto e punho à escala nativa sem halo transparente.
    alpha = im.getchannel('A').point(lambda a: 0 if a<18 else a)
    im = im.filter(ImageFilter.UnsharpMask(radius=.65,percent=75,threshold=3))
    im.putalpha(alpha)
    if direcao in ('O','SO','NO'):
        im = ImageOps.mirror(im)
    bbox = im.getchannel('A').getbbox()
    if not bbox or min(bbox[:2])<2 or max(bbox[2:])>126:
        raise ValueError(f'Recorte de {ator}, {direcao}, estado {estado}, {pose}: {bbox}')
    # A interpolação antialias só deve alcançar a linha de contato; repõe
    # essa linha depois do impulso para evitar um ressalto da figura no mapa.
    if bbox[3] != SOLO:
        assentado = Image.new('RGBA',im.size)
        assentado.paste(im,(0,SOLO-bbox[3]))
        im = assentado
    return im


def construir(ator, galeria, jogo):
    pasta = galeria / (ator+'_padrao')
    pasta.mkdir(parents=True,exist_ok=True)
    for direcao in exportar.DIRECOES:
        folha = Image.new('RGBA',(6*LADO,6*LADO))
        for estado, frames in enumerate(SEQUENCIAS):
            for i,(pose,chave) in enumerate(frames):
                celula = quadro(ator,direcao,estado,pose,chave)
                folha.paste(celula,(i*LADO,estado*LADO))
        folha.save(pasta/(direcao+'.png'))
    atlas = exportar.ler(pasta,6)
    slug = exportar.INIMIGOS[ator]
    exportar.jogo(jogo,atlas,slug,slug)
    print(f'{ator}: 208 células (8 vistas e 6 estados) com apoio em y={SOLO}.')


if __name__ == '__main__':
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--ator', action='append', choices=tuple(ALTURAS), required=True)
    cli.add_argument('--galeria', type=Path, required=True, help='Pasta PNG do acervo de inimigos')
    cli.add_argument('--jogo', type=Path, required=True, help='Pasta de project.godot')
    args = cli.parse_args()
    for ator in args.ator:
        construir(ator,args.galeria,args.jogo)
