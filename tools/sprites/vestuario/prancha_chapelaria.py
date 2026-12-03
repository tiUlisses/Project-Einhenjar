"""Publica a prancha usando a mesma escala, ordem de camadas e corte de cabelo do jogo."""
import json
from pathlib import Path
from functools import lru_cache
from PIL import Image, ImageDraw, ImageFont
from conferir_chapeus import forma, pecas
from modelar_chapeus import DESTINO, PALHA, ROOT, VISUAIS, girar

ESCOLAS = (("atirador", "Atiradora"), ("capoeirista", "Capoeirista"), ("arqueiro", "Arqueira"),
           ("espadachim", "Espadachim"), ("mago", "Mago"), ("acolito", "Acólito"))
VISTAS = ("Leste","Sudeste","Sul","Sudoeste","Oeste","Noroeste","Norte","Nordeste")
SAIDA = ROOT/"docs/arte/anime-compacto/Chapelaria-piloto.webp"


@lru_cache(maxsize=10)
def atlas(nome):
    with Image.open(VISUAIS/(nome+".png")) as im:
        return im.convert("RGBA")


def compor(dados, artes, nome, modelo, d, c):
    base = atlas(nome).crop((128*c,128*d,128*c+128,128*d+128))
    if modelo is None:
        return base
    x,y,g,s,u,v = forma(dados,nome,modelo,d,c)
    cos, sin = girar(1,0,g)
    a,b,c0,d0 = cos/s, sin/s, -sin/s, cos/s
    matriz = a,b,u-a*x-b*y,c0,d0,v-c0*x-d0*y
    projecao = artes[modelo][d].transform((128,128), Image.Transform.AFFINE, matriz, Image.Resampling.NEAREST)
    if modelo == PALHA:
        w,h = dados["corpos"]["_".join(nome.split("_")[:3])][d]
        pixels = base.load()
        for py in range(max(0,y-50), min(128,y+50)):
            for px in range(max(0,x-50),min(128,x+50)):
                dx,dy = px+.5-x,py+.5-y
                lx,ly = cos*dx+sin*dy,-sin*dx+cos*dy
                t = max(0,min(1,(abs(lx)/(w*.78)-.38)/.62))
                curva = -1.8-2.5*t*t*(3-2*t)
                if abs(lx)<=w*.78 and -h*1.04<ly<curva:
                    pixels[px,py] = (0,0,0,0)
    if modelo == "flor" and d in (3,4,5):
        return Image.alpha_composite(projecao,base)
    return Image.alpha_composite(base,projecao)


def fonte(tamanho, estilo):
    opcoes = {"titulo": ("Georgia.ttf","DejaVuSerif.ttf"), "normal": ("Arial.ttf","DejaVuSans.ttf"),
              "negrito": ("Arial Bold.ttf","DejaVuSans-Bold.ttf")}
    mac, livre = opcoes[estilo]
    for caminho in (Path("/System/Library/Fonts/Supplemental")/mac,livre):
        try:
            return ImageFont.truetype(str(caminho),tamanho)
        except OSError:
            pass
    return ImageFont.load_default(size=tamanho)


def ampliar(tela, imagem, retangulo, centro, escala):
    img = imagem.crop(retangulo)
    img = img.resize((img.width*escala,img.height*escala),Image.Resampling.NEAREST)
    tela.paste(img,(centro[0]-img.width//2,centro[1]-img.height//2),img)


def publicar():
    dados = json.loads(DESTINO.read_text())
    artes = pecas()
    tela = Image.new("RGB",(1260,1236),"#f6f0e1")
    p = ImageDraw.Draw(tela)
    def texto(x,y,msg,tam=16,estilo="normal",cor="#213f3a",ancora="la"):
        p.text((x,y),msg,font=fonte(tam,estilo),fill=cor,anchor=ancora)
    p.rectangle((0,0,1260,108),fill="#173d3f")
    texto(30,12,"A palha e a flor",45,"titulo","#fff1d3")
    texto(32,76,"Estudo de encaixe   /   Figurinos de classe a 2× e detalhes da cabeça a 3×",17,cor="#e4d6bb")
    zero, passo = 146,179
    for i,(_,nome) in enumerate(ESCOLAS):
        texto(zero+i*passo+passo//2,139,nome,18,"negrito",ancora="mm")
    for linha,(item,rotulo,legenda) in enumerate(((None,"Figurino","de base"),(PALHA,"Palha","de carnaúba"),("flor","Flor","na têmpora"))):
        y = 162+linha*224
        p.rectangle((20,y,1240,y+220),fill=("#dce3d5","#e7e8db","#dce3d5")[linha])
        texto(33,y+93,rotulo,21,"negrito")
        texto(34,y+122,legenda,16)
        for i,(classe,_) in enumerate(ESCOLAS):
            nome = f"{classe}_c{i%2}_r{(i//2)%2}_livre"
            img = compor(dados,artes,nome,item,1,0)
            ampliar(tela,img,(26,7,105,117),(zero+i*passo+passo//2,y+110),2)
    texto(30,853,"A costura acompanha o giro",30,"titulo")
    texto(31,897,"A faixa assenta sobre a franja. A flor percorre a têmpora direita e passa para trás da cabeça no lado oposto.",17)
    for d,rotulo in enumerate(VISTAS):
        texto(195+d*140,946,rotulo,15,"negrito",ancora="mm")
    for i,(nome,item,c,rotulo,acao) in enumerate((("atirador_c1_r1_equipado",PALHA,7,"Atiradora","em passo"),
                                                   ("capoeirista_c0_r1_ginga_equipado","flor",9,"Capoeirista","em ginga"))):
        y = 960+128*i
        p.rectangle((20,y,1240,y+124),fill=("#dce3d5","#e7e8db")[i])
        texto(33,y+52,rotulo,16,"negrito")
        texto(33,y+75,acao,15)
        for d in range(8):
            x,t,_,_,_ = dados["apoios"][nome][d][5*c:5*c+5]
            img = compor(dados,artes,nome,item,d,c)
            ampliar(tela,img,(x-22,t-16,x+22,t+24),(195+d*140,y+62),3)
    tela.save(SAIDA, lossless=True, method=6)
    print(SAIDA.relative_to(ROOT))


if __name__ == "__main__":
    publicar()
