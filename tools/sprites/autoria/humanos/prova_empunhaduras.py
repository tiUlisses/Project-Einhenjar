"""Confronta os punhos, a arte das folhas e as camadas dos editáveis do jogo."""
import argparse
import base64
import json
from io import BytesIO
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw, ImageFont
from animar import Art, STATES, finger_over, layers, proj, skeleton, weapon
from empunhaduras import ACADEMIA, TRILHA, VISTAS
from herois_inteiros import juntar, VISTAS as VISTAS_ATLAS
from passada_pintada import marcas as juntas_do_passo

RAIZ = Path(__file__).resolve().parents[4]
VISUAIS = RAIZ/'assets/visuais'
CLASSES = ('espadachim','arqueiro','atirador')

def foto(tex,d,f):
    return tex.crop((128*f,128*d,128*(f+1),128*(d+1)))

def intersecao(a,b,regiao):
    tinta = ImageChops.darker(a.getchannel('A'),b.getchannel('A')).crop(regiao)
    return sum(tinta.histogram()[128:])

def conferir():
    quadros=punhos=piskels=0
    for classe in CLASSES:
        for c in range(2):
            for r in range(2):
                atlas=Image.open(VISUAIS/f'{classe}_c{c}_r{r}_equipado.png').convert('RGBA')
                projeto=RAIZ/f'tools/sprites/autoria/piskel/projetos/{classe}/equipado/c{c}-r{r}/SE.piskel'
                preview=Image.new('RGBA',(atlas.width,128))
                for layer in json.loads(projeto.read_text())['piskel']['layers']:
                    uri=json.loads(layer)['chunks'][0]['base64PNG']
                    preview.alpha_composite(Image.open(BytesIO(base64.b64decode(uri.split(',')[1]))))
                if preview.tobytes()!=atlas.crop((0,128,atlas.width,256)).tobytes():
                    raise ValueError((classe,c,r,'editável SE'))
                piskels+=1
                for d in range(8):
                    vista=VISTAS_ATLAS[d]
                    col=0
                    for estado,(n,_) in STATES.items():
                        for i in range(n):
                            planos=layers(classe,d,estado,i,True,c,r)
                            atual=foto(atlas,d,col);fonte=juntar(planos)
                            if atual.tobytes()!=fonte.tobytes():
                                raise ValueError((classe,c,r,d,estado,i,'atlas divergente'))
                            col+=1;quadros+=1
                            if classe=='atirador':
                                hip,ombro,nuca,pernas,maos,senta,golpe,passo=skeleton(classe,d,estado,i,True)
                                p=proj(d);x,y=p(maos[-1][2])
                                obj=Art();dedos=Art()
                                weapon(obj,classe,-1,maos,p,estado,i,golpe,d)
                                finger_over(dedos,classe,-1,maos,p,estado,True,d)
                                # Os dedos e a coronha precisam efetivamente ocupar pixels comuns.
                                if not intersecao(obj.finish(),dedos.finish(),(int(x)-4,int(y)-4,int(x)+5,int(y)+5)):
                                    raise ValueError((classe,c,r,d,estado,i,'coronha'))
                                punhos+=1
                            elif estado in ('repouso','andar','dano'):
                                if estado == 'andar':
                                    juntas = juntas_do_passo(classe,d,i,c,r)
                                    if classe == 'espadachim':
                                        marcas = (juntas['mao_direita'], juntas['mao_esquerda'])
                                    else:
                                        marcas = (juntas['mao_direita' if vista == 'L' else 'mao_esquerda'],)
                                else:
                                    j=VISTAS.index(vista)
                                    if classe=='espadachim':
                                        marcas=ACADEMIA[c*2+r][j]
                                    else:
                                        marcas=(TRILHA[c*2+r][j],)
                                    if d in (3,4,5):
                                        marcas=tuple((127-x,y) for x,y in marcas)
                                corpo=juntar(planos[1:4]);itens=juntar([planos[0],planos[4]])
                                for x,y in marcas:
                                    regiao=(x-8,y-8,x+9,y+9)
                                    if intersecao(corpo,itens,regiao)<3:
                                        raise ValueError((classe,c,r,d,estado,i,'punho',x,y))
                                    punhos+=1
    print(f'{quadros} quadros das folhas finais, {punhos} contatos entre palma e peça, {piskels} editáveis SE íntegros.')

def fonte(tamanho):
    for caminho in ('/System/Library/Fonts/Supplemental/Trebuchet MS.ttf','DejaVuSans.ttf'):
        try:return ImageFont.truetype(caminho,tamanho)
        except OSError:pass
    return ImageFont.load_default()

def prancha(destino):
    out=Image.new('RGB',(1112,668),'#203c3a');draw=ImageDraw.Draw(out)
    titulo=fonte(28);linha=fonte(20);pequena=fonte(14)
    draw.text((24,13),'Punhos e armas do cais',fill='#f2dfb0',font=titulo)
    draw.text((25,53),'As mesmas folhas usadas na criação e no cais. Impacto dos ataques básicos visto pelos dois lados.',fill='#d9dbc4',font=pequena)
    for i,rotulo in enumerate(('Em repouso','Caminhando','Em guarda','Impacto')):
        draw.text((201+i*226,81),rotulo,fill='#f2dfb0',font=linha)
    for j,(cl,nome,arma) in enumerate(zip(CLASSES,('Espadachim','Arqueira','Atiradora'),('Sabre e broquel','Arco recurvo','Garrucha'))):
        tex=Image.open(VISUAIS/f'{cl}_c0_r0_equipado.png').convert('RGBA')
        y=113+j*180
        draw.text((24,y+58),nome,font=linha,fill='#f2dfb0')
        draw.text((24,y+87),arma,font=pequena,fill='#cfd6c0')
        for f,col in enumerate((0,6,10,16)):
            for face,d in enumerate((0,4)):
                x=184+226*f+110*face
                draw.rectangle((x,y,x+108,y+148),fill='#aebaab')
                frame=foto(tex,d,col)
                bb=frame.getchannel('A').getbbox()
                im=frame.crop(bb)
                escala=min(1.22,104/im.width,118/im.height)
                im=im.resize((round(im.width*escala),round(im.height*escala)),Image.Resampling.NEAREST)
                out.paste(im,(x+(109-im.width)//2,y+126-im.height),im)
                draw.text((x+30,y+128),('Leste','Oeste')[face],font=pequena,fill='#283c37')
    out.save(destino,optimize=True)

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--prancha',type=Path)
    args=parser.parse_args()
    conferir()
    if args.prancha:prancha(args.prancha)
