"""Exporta oito exposições de cada golpe a partir das duas pranchas de pintura.

Os primeiros três desenhos compõem o aviso. A coluna 3 inicia o contato e a
coluna 7 encerra o movimento. O gerador preserva o espaço livre entre os traços
ao trabalhar com alpha pré-multiplicado durante as reduções.
"""
from functools import lru_cache
from math import atan2, cos, hypot, pi, sin
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageOps

FONTES = Path(__file__).resolve().parent
SAIDA = FONTES.parents[2] / 'assets/visuais/efeitos_anime.png'
LADO = 144
# Recortes individuais das pinturas de cada escola, por Q, E e F.
ESCOLAS = [
    (0, 89, 329, 275), (358, 0, 620, 330), (637, 76, 971, 281),
    (0, 395, 324, 589), (326, 345, 648, 617), (651, 304, 971, 641),
    (0, 696, 323, 887), (325, 656, 648, 917), (647, 643, 971, 937),
    (6, 926, 302, 1248), (315, 935, 639, 1237), (639, 926, 971, 1226),
    (0, 1269, 318, 1542), (321, 1262, 644, 1539), (646, 1232, 971, 1541),
]
ADVERSARIOS = [(x*418, y*418, (x+1)*418, (y+1)*418) for y in range(3) for x in range(3)]
# Movimento e cor de tinta de cada técnica. Os golpes radiais têm centro vazado.
MOTIVOS = [
    ('linha','#ffde87'), ('escudo','#ffdf95'), ('anel','#ffd777'),
    ('linha','#70ffe4'), ('anel','#48e5db'), ('coluna','#76efdf'),
    ('linha','#d9f7a9'), ('leque','#c6e6a5'), ('queda','#b8d88c'),
    ('coluna','#ffe4a4'), ('leque','#fff3b9'), ('anel','#ffd78a'),
    ('curva','#dbc7a4'), ('leque','#ffcf6a'), ('coluna','#6cedd6'),
    ('curva','#ff9f63'), ('linha','#ffac65'), ('curva','#e5adff'),
    ('curva','#679aff'), ('linha','#e4dbbd'), ('anel','#ee83bf'),
    ('anel','#f9ca74'), ('linha','#e37ba8'), ('coluna','#c09dee'),
]
# Tamanho e deslocamento das formas entre a compressão e a dissipação.
LARGURA = [.25, .42, .61, .90, 1.0, .98, .91, .86]
ALTURA = [.32, .54, .70, .97, 1., .93, .81, .70]
OPACIDADE = [.72, .85, .97, 1., 1., .89, .70, .48]

def preparar(pintura, recorte):
    corpo = pintura.crop(recorte).convert('RGBA')
    alpha = corpo.getchannel('A').point(lambda x: 0 if x <= 28 else min(255, round((x-28)*255/204)))
    corpo.putalpha(alpha)
    caixa = alpha.getbbox()
    if not caixa:
        raise ValueError(recorte)
    return ImageOps.contain(corpo.crop(caixa), (130,124), Image.Resampling.LANCZOS)

def coordenada(familia, x, y):
    if familia == 'linha':
        return x
    if familia == 'leque':
        return x * .82 + .36 * abs(y-.5)
    if familia == 'curva':
        return ((atan2(y-.52, x-.49) + 1.04*pi) % (2*pi))/(2*pi)
    if familia == 'anel':
        angulo = (atan2((y-.53)*1.6, x-.5) + pi)/(2*pi)
        return (angulo*2) % 1
    if familia == 'queda':
        return .72*y + .28*x
    if familia == 'escudo':
        return .23 * abs(2*y-1) + .77*x
    return 1.-y

@lru_cache(None)
def mascara(familia, f):
    # Formas crescem a partir da arma ou do solo. A cauda desaparece primeiro.
    frente = [.58, .71, .86, .997, 1.04, 1.05, 1.05, 1.05][f]
    cauda = [-.2, -.2, -.2, -.2, -.2, .08, .30, .57][f]
    dados = bytearray()
    for y in range(LADO):
        for x in range(LADO):
            linha = coordenada(familia, x/(LADO-1), y/(LADO-1))
            k = max(0., min(1., (frente-linha)*15, (linha-cauda)*15))
            dados.append(round(k*255*OPACIDADE[f]))
    return Image.frombytes('L',(LADO,LADO),bytes(dados))

def quadro(mestre, familia, cor, f):
    tela = Image.new('RGBA', (LADO,LADO))
    sx,sy = LARGURA[f], ALTURA[f]
    x,y = 72.,72.
    if familia in ('linha','leque'):
        x += (-43, -38, -28, -7, 0, 3, 8, 13)[f]
        sy *= (.56, .63, .85, 1.02, 1., .84, .67, .54)[f]
    elif familia == 'coluna':
        y += (29, 21, 13, 4, 0, -4, -8, -13)[f]
        sy *= (.58,.73,.88,1.,1.,1.,1.10,1.15)[f]
    elif familia == 'queda':
        y += (-26,-17,-10,-4,0,7,10,15)[f]
    elif familia in ('curva','anel'):
        sy *= (.60,.70,.82,1.,1.,1.03,1.08,1.13)[f]
    elif familia == 'escudo':
        sx *= (.40,.58,.65, .92, 1.,.95,.82,.62)[f]
    largura, altura = max(1,round(mestre.width*sx)), max(1,round(mestre.height*sy))
    fonte = mestre.resize((largura,altura), Image.Resampling.LANCZOS)
    tela.alpha_composite(fonte,(round(x-largura/2),round(y-altura/2)))
    tela.putalpha(ImageChops.multiply(tela.getchannel('A'), mascara(familia,f)))
    # Marcas de tinta no contato e faíscas que se separam da forma na recuperação.
    if f in (2,3,5,6,7):
        pincel = ImageDraw.Draw(tela)
        fase = f-2
        for i in range(3 if f<5 else 5):
            angulo = ((i*1.24-.42) if familia in ('linha','leque') else (i*1.27-.94)) + .11*f
            raio = (28 if f<5 else 42) + fase * 3 + i%2*6
            px = round(x+cos(angulo)*raio)
            py = round(y+sin(angulo)*raio*.52)
            largura = 2 if f in (3,5) else 1
            pincel.polygon([(px-largura,py),(px,py-2*largura),(px+largura,py),(px,py+2*largura)],fill=cor)
    return tela

def projeteis():
    # Recortes da luz e da flecha que já aparecem no gesto do lançador.
    with Image.open(FONTES/'escolas.png') as escola, Image.open(FONTES/'adversarios.png') as inimigos:
        originais = [
            preparar(inimigos,(614,201,822,232)), preparar(escola,ESCOLAS[6]),
            preparar(escola,ESCOLAS[3]), preparar(escola,(138,950,174,1000)),
            preparar(inimigos,(315,1051,365,1117)),
        ]
    folha = Image.new('RGBA',(64*4,32*5))
    for linha,origem in enumerate(originais):
        for f in range(4):
            img = Image.new('RGBA',(64,32))
            if linha == 4:
                largura = [23,15,6,16][f]
                objeto = origem.resize((largura,22),Image.Resampling.LANCZOS)
                if f > 1:
                    objeto = ImageOps.mirror(objeto)
                img.alpha_composite(objeto,((64-largura)//2,5))
            else:
                largura = (53,55,51,22)[linha]
                alto = (13,20,23,25)[linha]
                ativo = [1.,.94,.86,.96][f]
                objeto = origem.resize((round(largura*ativo),alto),Image.Resampling.LANCZOS)
                x = 58-objeto.width
                img.alpha_composite(objeto,(x,(32-alto)//2))
                if linha in (0,2,3):
                    pincel = ImageDraw.Draw(img)
                    cor = ['#ffcc75',None,'#8df8e9','#ffe6a0'][linha]
                    for i in range(3):
                        k = (f + 2*i) % 5
                        px,py = 4+k*3, 11+i*4+k%2
                        pincel.line((px,py,px+3+i,py),fill=cor,width=1)
            folha.paste(img,(f*64,linha*32))
    folha.save(FONTES.parents[2]/'assets/sprites/projeteis_anime.png',optimize=True)

def main():
    mestres = []
    for nome, recortes in [('escolas',ESCOLAS),('adversarios',ADVERSARIOS)]:
        with Image.open(FONTES/(nome+'.png')) as pintura:
            mestres.extend(preparar(pintura,r) for r in recortes)
    atlas = Image.new('RGBA',(8*LADO,LADO*len(MOTIVOS)))
    for linha,(mestre,(familia,cor)) in enumerate(zip(mestres,MOTIVOS)):
        for f in range(8):
            arte = quadro(mestre,familia,cor,f)
            assert arte.getbbox(),(linha,f)
            atlas.paste(arte,(f*LADO,linha*LADO))
    atlas.save(SAIDA,optimize=True)
    projeteis()

if __name__ == '__main__':
    main()
