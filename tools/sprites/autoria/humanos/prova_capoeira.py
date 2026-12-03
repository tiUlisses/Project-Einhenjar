"""Confere os quadros publicados e gera a prova de movimento da Roda da Estiva."""
from functools import lru_cache
from itertools import product
from pathlib import Path
import hashlib
import json
from PIL import Image, ImageDraw, ImageFont
from capoeira import FOLHAS, GINGA, quadro, estrutura, usa_articulacao
from animar import STATES
from herois_inteiros import box_art, juntar

DOCS=FOLHAS.parents[1]/'docs/arte/anime-compacto'
DIRECOES=('L','SE','S','SO','O','NO','N','NE')
GRUPOS=(('','Caminhada',4,6),('','Ginga no lugar',10,4),('_ginga','Avançar',0,6),
        ('_ginga','Recuar',6,6),('_ginga','Passo à esquerda',12,6),
        ('_ginga','Passo à direita',18,6),('','Chute',14,5),('','Navalha',14,5))
FUNDO='#213e3a'
TINTA='#f9ebce'
CHAO='#a7b5a6'
SOMBRA='#889b8c'
ESCURA='#1d3934'

@lru_cache(16)
def imagens(c,r,armado,grupo):
    nome=f"capoeirista_c{c}_r{r}{grupo}_{'equipado' if armado else 'livre'}"
    with Image.open(FOLHAS/(nome+'.png')) as arquivo:
        tex=arquivo.convert('RGBA')
    marks=json.loads((FOLHAS/'ancoras'/(nome+'.json')).read_text())['ancoras']
    return tex,marks

def cel(tex,d,f):
    return tex.crop((128*f,128*d,128*(f+1),128*(d+1)))

def fonte(tamanho,negrito=False):
    arquivos=(('/System/Library/Fonts/Supplemental/Trebuchet MS Bold.ttf','DejaVuSans-Bold.ttf')
              if negrito else ('/System/Library/Fonts/Supplemental/Trebuchet MS.ttf','DejaVuSans.ttf'))
    for nome in arquivos:
        try:return ImageFont.truetype(nome,tamanho)
        except OSError:pass
    return ImageFont.load_default()

def provas():
    # As duas metades do ciclo são vistas na ordem em que o jogo as exibe.
    title=fonte(30,True); mini=fonte(14,True); texto=fonte(16)
    cenas=[]
    for t in range(12):
        tela=Image.new('RGB',(1100,868),FUNDO);dz=ImageDraw.Draw(tela)
        dz.text((24,13),'Roda da Estiva',font=title,fill=TINTA)
        dz.text((24,52),'Oito vistas da caminhada, da troca de base e do combate',font=texto,fill='#d0be94')
        for d,sigla in enumerate(DIRECOES):
            dz.text((172+d*115+56,89),sigla,font=mini,anchor='ms',fill=TINTA)
        for j,(grupo,rotulo,inicio,n) in enumerate(GRUPOS):
            y=97+j*94
            dz.text((22,y+44),rotulo,font=texto,fill=TINTA)
            for d in range(8):
                x=172+d*115
                dz.rectangle((x,y,x+111,y+90),fill=CHAO)
                dy=y+77
                dz.ellipse((x+44,dy-2,x+68,dy+1),fill=SOMBRA)
                # Cada uma das quatro combinações aparece nas vistas e nos ciclos.
                c=(d//2)%2;r=d%2; arm=j==7 or (j!=6 and d%4 in (0,3))
                tex,_=imagens(c,r,arm,grupo)
                im=cel(tex,d,inicio+t%n).crop((13,13,115,111)).resize((92,89),Image.Resampling.NEAREST)
                tela.paste(im,(x+10,y-6),im)
        cenas.append(tela)
    cenas[0].save(DOCS/'Capoeirista-caminhada-e-ginga.gif',save_all=True,append_images=cenas[1:],duration=150,loop=0,optimize=True,disposal=1)
    # O detalhe em tamanho dobrado possibilita percorrer cada momento sem pausar o GIF.
    tela=Image.new('RGB',(1132,832),FUNDO);dz=ImageDraw.Draw(tela)
    dz.text((25,16),'Apoio, mãos e navalha',font=title,fill=TINTA)
    dz.text((25,61),'Seis instantes do mesmo ciclo. O traço sob a figura marca o apoio no cais.',font=texto,fill='#d0be94')
    linhas=((0,'','Andar para leste',4,False),(4,'','Andar para oeste',4,False),
            (1,'_ginga','Avançar em guarda',0,True),(6,'_ginga','Recuar em guarda',6,True),
            (2,'_ginga','Esquerda, de frente',12,True),(7,'_ginga','Direita, de costas',18,True))
    for j,(d,g,rotulo,start,arm) in enumerate(linhas):
        y=100+j*119
        dz.text((22,y+44),rotulo,font=texto,fill=TINTA)
        tex,_=imagens(j%2,(j//2)%2,arm,g)
        for t in range(6):
            x=184+t*155
            dz.rectangle((x,y,x+149,y+112),fill=CHAO)
            dz.line((x+22,y+105,x+126,y+105),fill=SOMBRA)
            im=cel(tex,d,start+t).crop((12,15,116,110)).resize((130,119),Image.Resampling.NEAREST)
            tela.paste(im,(x+9,y-9),im)
    tela.save(DOCS/'Capoeirista-apoio-e-maos.png',optimize=True)

def conferir():
    normais=ginga=articulados=palmas=0
    margem=128
    for c,r,armado in product(range(2),range(2),(False,True)):
        for grupo,estados in (('',[(e,n) for e,(n,_) in STATES.items()]),('_ginga',[(e,6) for e in GINGA])):
            tex,anc=imagens(c,r,armado,grupo)
            for d in range(8):
                f=0
                for estado,n in estados:
                    assinaturas=set()
                    for i in range(n):
                        im=cel(tex,d,f)
                        bb=box_art(im)
                        assert bb is not None and bb[3]==107,(c,r,d,estado,i,'apoio',bb)
                        margem=min(margem,bb[0],bb[1],128-bb[2],128-bb[3])
                        assert margem>=2
                        assinaturas.add(hashlib.sha256(im.tobytes()).digest())
                        if usa_articulacao(estado,i,armado):
                            camadas,pontos=quadro(d,estado,i,armado,c,r)
                            assert len(camadas)==5 and box_art(camadas[0]) and box_art(camadas[1])
                            assert im.tobytes()==juntar(camadas).tobytes(),(estado,i,'arte divergente')
                            for k in ('sola_esq','sola_dir','mao_direita','mao_esquerda'):
                                assert list(pontos[k])==anc[k][d][f*2:f*2+2],(estado,i,k)
                            if estado in ('andar','guarda') or estado in GINGA:
                                alpha=im.getchannel('A')
                                for parte in ('sola_esq','sola_dir','mao_direita','mao_esquerda'):
                                    x,y=pontos[parte]
                                    assert alpha.crop((x-3,y-3,x+4,y+4)).getextrema()[1]>160,(estado,i,d,parte)
                                if armado:palmas+=1
                            articulados+=1
                        if grupo:ginga+=1
                        else:normais+=1
                        f+=1
                    assert len(assinaturas)>1,(c,r,d,estado,'clipe imóvel')
    # Um passo exige o contrabalanço do braço oposto na mesma projeção dos oito perfis.
    for i in range(6):
        *_,pernas,bracos=estrutura('andar',i,False)
        for lado in (-1,1):
            pe=pernas[lado][-1][1]-pernas[-lado][-1][1]
            punho=bracos[lado][-1][1]-bracos[-lado][-1][1]
            assert pe*punho<0,(i,lado,'braço na mesma fase do pé')
    for estado in ('guarda',*GINGA):
        n=4 if estado=='guarda' else 6
        for i in (0,n//2):
            hip,corpo,_,_,bracos=estrutura(estado,i,True)
            assert (corpo[0]-hip[0])*hip[0]>0
            for _,cot,pun in bracos.values():
                assert pun[2]-cot[2]>4.,(estado,i,'guarda caída')
    print(f'{normais} quadros normais, {ginga} de ginga, {articulados} com duas pernas independentes, {palmas} poses de movimento armado com palma e solas sobre a arte. Margem mínima {margem} px.')

if __name__=='__main__':
    conferir()
    provas()
