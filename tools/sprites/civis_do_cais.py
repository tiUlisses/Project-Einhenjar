"""Monta os civis a partir dos desenhos integrais em civis/<nome>/figura.

Execute na raiz do projeto com Python 3 e Pillow:
    python3 tools/sprites/civis_do_cais.py

Cada PNG-mestre contém cabelo, rosto, pescoço, gola, tronco e membros da
mesma figura. Pinte sobre essas matrizes para trocar o figurino. S, SE, E,
NE e N correspondem às cinco vistas originais. O gerador deriva as três
restantes por simetria, mantendo o registro dos pés em (64, 107).
"""
import argparse
from functools import lru_cache
from math import cos, pi
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageOps

ROOT = Path(__file__).resolve().parents[2]
MATRIZES = Path(__file__).with_name("civis")
# Altura da sola ao topo da cabeça/chapéu. A Atiradora mede 91 px em repouso.
PEOPLE = {"dragao": 94, "tia_simoa": 91, "joana": 90, "jangadeiro": 93}
VISTAS = ("E", "SE", "S", "SE", "E", "NE", "N", "NE")
FRENTE = {"S": (0., 1.), "SE": (.7071, .7071), "E": (1., 0.),
          "NE": (.7071, -.7071), "N": (0., -1.)}
# Em cada vista, este é o ponto entre as pernas abaixo do joelho.
ENTREPERNAS = {"dragao": (.50, .50, .44, .405, .52),
               "tia_simoa": (.52, .47, .48, .422, .52),
               "joana": (.49, .51, .47, .454, .50),
               "jangadeiro": (.53, .47, .55, .47, .50)}
ORDEM_FONTE = ("S", "SE", "E", "NE", "N")
SOLA = 107
CELULA = 128
ESCALA = 2

def limitar(v):
    return max(0., min(1., v))

def transicao(a, b, x):
    t = limitar((x-a)/(b-a))
    return t*t*(3.-2.*t)

@lru_cache(None)
def original(nome, vista):
    with Image.open(MATRIZES / nome / "figura" / (vista + ".png")) as imagem:
        return imagem.convert("RGBA")

@lru_cache(None)
def figura(nome, vista):
    original_rgba = original(nome, vista)
    altura = PEOPLE[nome]
    largura = round(original_rgba.width * altura / original_rgba.height)
    esquerda = 64 - largura // 2
    topo = SOLA - altura
    tela = Image.new("RGBA", (CELULA*ESCALA, CELULA*ESCALA))
    textura = original_rgba.resize((largura*ESCALA, altura*ESCALA), Image.Resampling.LANCZOS)
    tela.paste(textura, (esquerda*ESCALA, topo*ESCALA))
    return tela, esquerda, largura, topo

def suavizar_matriz(imagem):
    reduzida = imagem.resize((CELULA, CELULA), Image.Resampling.LANCZOS)
    reduzida.putalpha(reduzida.getchannel("A").point(lambda a: 0 if a<4 else a))
    return reduzida

def curvar(im, campo):
    """Remapeia uma malha contínua; o mesmo ponto serve às células vizinhas."""
    malha = []
    grade = range(0, CELULA+1, 4)
    pares = {}
    for y in grade:
        for x in grade:
            dx, dy = campo(x,y)
            pares[x,y] = ((x-dx)*ESCALA, (y-dy)*ESCALA)
    for y in range(0,CELULA,4):
        for x in range(0,CELULA,4):
            cantos = (pares[x,y], pares[x,y+4], pares[x+4,y+4], pares[x+4,y])
            coordenadas = tuple(numero for ponto in cantos for numero in ponto)
            malha.append(((x*ESCALA,y*ESCALA,(x+4)*ESCALA,(y+4)*ESCALA),coordenadas))
    return im.transform(im.size, Image.Transform.MESH, malha, Image.Resampling.BICUBIC)

@lru_cache(None)
def planos(nome, vista):
    base, esquerda, largura, topo = figura(nome,vista)
    altura = PEOPLE[nome]
    saia = nome in {"tia_simoa","joana"}
    divisao = topo + altura*(.77 if saia else .63)
    tronco = base.copy()
    # A região de união inclui quadril, bainha e parte superior das pernas.
    # Os dois membros se movem a partir desse ponto coberto pelo traje.
    ImageDraw.Draw(tronco).rectangle((0,round((divisao+3)*ESCALA),base.width,base.height),fill=0)
    costura = esquerda + largura*ENTREPERNAS[nome][ORDEM_FONTE.index(vista)]
    perna1 = base.copy()
    perna2 = base.copy()
    if vista=="E":
        # A perna traseira está quase toda encoberta em perfil. Reconstrói-se
        # a panturrilha que o desenho de repouso só revela parcialmente.
        mascara = Image.new("L",base.size)
        frente_pe = [(esquerda+largura*frac,topo+altura*prof) for frac,prof in
                     ((0.,.52),(.87,.52),(.80,.81),(.64,.86),(.55,.895),
                      (1.,.947),(1.,1.02),(0.,1.02))]
        ImageDraw.Draw(mascara).polygon([(round(x*ESCALA),round(y*ESCALA)) for x,y in frente_pe],fill=255)
        perna1.putalpha(ImageChops.multiply(base.getchannel("A"),mascara))
        perna2 = ImageEnhance.Color(perna1).enhance(.91)
        perna2 = ImageEnhance.Brightness(perna2).enhance(.84)
        perna2.putalpha(perna1.getchannel("A"))
    else:
        # Entre as duas solas em diagonal, a ponta da bota mais próxima
        # continua depois do fim da outra. A máscara acompanha esse contorno.
        mascara = Image.new("L",base.size)
        borda = ImageDraw.Draw(mascara)
        for y in range(base.height):
            altura_relativa = (y/ESCALA-topo)/altura
            desvio = transicao(.925,.974,altura_relativa)*largura*.20
            deslocamento = desvio if vista=="SE" else -desvio if vista=="NE" else 0.
            separador = round((costura+deslocamento)*ESCALA)
            borda.line((0,y,separador-1,y),fill=255)
        perna1.putalpha(ImageChops.multiply(base.getchannel("A"),mascara))
        perna2.putalpha(ImageChops.multiply(base.getchannel("A"),ImageOps.invert(mascara)))
    for perna in (perna1,perna2):
        ImageDraw.Draw(perna).rectangle((0,0,base.width,round((divisao-4)*ESCALA)),fill=0)
    return tronco, perna1, perna2, divisao, costura

def frame(nome,direcao,indice):
    vista = VISTAS[direcao]
    base, esquerda, largura, topo = figura(nome,vista)
    altura = PEOPLE[nome]
    if indice < 4:
        respiracao = (0.,-.64,-1.,-.36)[indice]
        def respirar(x,y):
            return 0., respiracao * (1.-transicao(topo+altura*.46, SOLA-7,y))
        quadro = base if indice==0 else curvar(base,respirar)
    else:
        tronco, perna1, perna2, divisao, costura = planos(nome,vista)
        fase = indice-4
        passada = cos(fase*pi/3)
        elevacao = (0.,0.,.9,3.2,5.0,1.8)
        lateral, profundidade = FRENTE[vista]
        baixa = (0.,-.58,-.94,0.,-.58,-.94)[fase]
        balanco = .35 * passada * profundidade
        # A mesma deformação acima do peito move a cabeça, nuca, gola e ombros.
        def corpo(x,y):
            braco = transicao(topo+altura*.33,topo+altura*.65,y)
            braco *= 1.-transicao(topo+altura*.68,topo+altura*.79,y)
            borda = limitar((x-esquerda)/largura)
            lado = (2*borda-1)*transicao(.17,.45,abs(borda-.5))
            return (balanco-lateral*lado*braco*3.6*passada,
                    baixa-profundidade*lado*braco*2.2*passada)
        quadro = Image.new("RGBA",base.size)
        pares = [(perna1,1,0),(perna2,-1,3)]
        # No perfil, a primeira bota é a mais próxima da câmera.
        if vista in ("E","SE"):
            pares.reverse()
        for perna,sinal,atraso in pares:
            def passo(x,y):
                t = transicao(divisao+1,SOLA-2,y)
                vai = sinal*passada
                dx = lateral*vai*11.5
                dy = profundidade*vai*4.1-elevacao[(fase+atraso)%6]
                if vista=="E" and sinal==-1:
                    dx += 2.
                    dy -= 1.7
                joelho = 4*t*(1-t)*elevacao[(fase+atraso)%6]*.70
                return balanco*(1-t)+dx*t+lateral*joelho, baixa*(1-t)+dy*t
            quadro.alpha_composite(curvar(perna,passo))
        quadro.alpha_composite(curvar(tronco,corpo))
    if direcao in (3,4,5):
        quadro = ImageOps.mirror(quadro)
    return suavizar_matriz(quadro)

def retrato(nome):
    """O busto amplia a mesma vista SE usada no cenário até a altura do peito."""
    mestre = original(nome,"SE")
    altura = round(mestre.height*.50)
    centro = round(mestre.width*.48)
    ret = mestre.crop((centro-altura//2,0,centro-altura//2+altura,altura))
    lado = 192
    ret = ret.resize((lado,lado),Image.Resampling.LANCZOS)
    placa = Image.new('RGBA',(lado,lado),'#25444a')
    placa.alpha_composite(ret)
    aro = ImageDraw.Draw(placa)
    for margem,cor in ((2,'#392e37'),(4,'#b59367'),(6,'#d0b082')):
        aro.ellipse((margem,margem,lado-1-margem,lado-1-margem),outline=cor,width=2)
    mascara = Image.new('L',(lado*2,lado*2))
    ImageDraw.Draw(mascara).ellipse((4,4,lado*2-5,lado*2-5),fill=255)
    placa.putalpha(mascara.resize(placa.size,Image.Resampling.LANCZOS))
    return placa

def build(saida,legado,retratos=None):
    for pasta in [saida,legado,retratos]:
        if pasta is not None:
            pasta.mkdir(exist_ok=True,parents=True)
    for nome in PEOPLE:
        atlas = Image.new('RGBA',(1280,1024))
        compat = Image.new('RGBA',(512,768))
        for direcao in range(8):
            quadros = [frame(nome,direcao,i) for i in range(10)]
            for i,im in enumerate(quadros):
                bb = im.getbbox()
                if not bb or min(bb[:2])<=0 or bb[2]>=128 or bb[3]>=128:
                    raise ValueError((nome,direcao,i,bb))
                atlas.paste(im,(128*i,128*direcao))
            for i,fonte in enumerate((0,4,5,7,8,1,2,3)):
                im=quadros[fonte].resize((96,96),Image.Resampling.LANCZOS)
                celula=Image.new('RGBA',(64,96))
                celula.paste(im,(-16,86-round(SOLA*.75)))
                compat.paste(celula,(64*i,96*direcao))
        atlas.save(saida/(nome+'.png'))
        if legado is not None:
            compat.save(legado/(nome+'.png'))
        if retratos is not None:
            retrato(nome).save(retratos/(nome+'.png'))
        print(nome,flush=True)

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--saida',type=Path,default=ROOT/'assets/visuais')
    parser.add_argument('--legado',type=Path,default=ROOT/'assets/sprites')
    parser.add_argument('--retratos',type=Path,help='Diretório de retratos de diálogo. Por padrão acompanha a exportação do jogo.')
    args=parser.parse_args()
    retratos = args.retratos
    if retratos is None and args.saida == ROOT/'assets/visuais':
        retratos = ROOT/'assets/interface'
    build(args.saida,args.legado,retratos)
