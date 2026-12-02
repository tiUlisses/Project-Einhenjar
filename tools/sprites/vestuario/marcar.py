"""Registra a gola e os dois pontos de sola no quadro, em coordenadas da célula de corpo.

Rode após regenerar um figurino. A queda inclinada é composta no jogo a partir das
marcas da guarda e da transformação de cabeça medida por chapeus/queda.py.
"""
from pathlib import Path
from statistics import median
import argparse
import json
import sys
from PIL import Image

PASTA = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(PASTA))
import ancoras
VISUAIS=ancoras.PASTA_VISUAIS


def pes(mask, pescoco, sentada):
    # Altura inferior da silhueta em cada x. As duas bacias encontram cada pé
    # mesmo com um deles acima da linha de chão durante a passada e a guarda.
    caixa=mask.getbbox()
    if not caixa: return (57,107),(71,107)
    left,top,right,bottom=caixa
    linha=mask.load(); altura=max(18,bottom-top)
    piso=bottom-1
    faixa=max(8,round(altura*(.16 if sentada else .24)))
    base={}
    for x in range(left,right):
        for y in range(piso,max(top,piso-faixa),-1):
            if linha[x,y] and (linha[x,max(0,y-1)] or (x+1<right and linha[x+1,y])):
                base[x]=y;break
    if not base:return (pescoco[0]-5,piso),(pescoco[0]+5,piso)
    centro=int(median(base))
    for _ in range(3):
        lados=([x for x in base if x <= centro],[x for x in base if x > centro])
        if min(map(len,lados))==0:break
        centros=[median(xs) for xs in lados];centro=round(sum(centros)*.5)
    saida=[]
    for xs in ([x for x in base if x<=centro],[x for x in base if x>centro]):
        if not xs:xs=list(base)
        altura_max=max(base[x] for x in xs)
        chao=sorted(x for x in xs if base[x]>=altura_max-3)
        saida.append((round(median(chao)),altura_max))
    return saida


def marcar(caminho,recalcular=False):
    arquivo=VISUAIS/'ancoras'/(caminho.stem+'.json')
    dados = json.loads(arquivo.read_text()) if arquivo.exists() else {}
    if dados.get('modo') == 'articulado':
        return  # O artista exporta as juntas junto com o PNG.
    with Image.open(caminho) as src:
        im=src.convert('RGBA')
        if recalcular or not dados:
            dados=ancoras.auto(im,caminho.stem)
        a=dados['ancoras']
        novo={k:[[] for _ in range(8)] for k in ('gola','quadril','chapelaria','sola_esq','sola_dir')}
        for d in range(8):
            for c in range(30):
                mask=im.crop((128*c,128*d,128*c+128,128*d+128)).getchannel('A').point(lambda v:255 if v>110 else 0)
                x,y=a['pescoco'][d][2*c:2*c+2]
                # O centro da gola segue o peito: em ataque, o queixo inclina
                # para a frente do tórax. Armas e mãos afastadas não entram.
                y=max(1,min(124,y+2))
                perto=mask.crop((max(0,x-12),y,min(128,x+13),min(128,y+8)))
                faixa=perto.getbbox()
                dx=0 if not faixa else round((faixa[0]+faixa[2]-1)*.5)-12
                gola=(x+dx,y)
                novo['gola'][d].extend(gola)
                # Mede o eixo da pelve sem incluir a espada ou o arco afastados do peito.
                qy=min(120,y+(17 if c>=27 else 26))
                lo=max(0,gola[0]-24);hi=min(128,gola[0]+25)
                tira=mask.crop((lo,qy-1,hi,qy+2))
                ocupados=[lo+px for px in range(tira.width) if tira.crop((px,0,px+1,3)).getbbox()]
                qx=round(median(ocupados)) if ocupados else gola[0]
                qx=max(gola[0]-15,min(gola[0]+15,qx))
                novo['quadril'][d].extend((qx,qy))
                rx,ry=a['rosto'][d][2*c:2*c+2]
                hx,hy=a['cabeca'][d][2*c:2*c+2]
                # O apoio é a testa; um coque ou o topo de um arco não levanta a aba.
                novo['chapelaria'][d].extend((round(.78*rx+.22*hx),max(hy,min(hy+10,ry-10))))
                e,r=pes(mask,(x,y),c>=26)
                if caminho.stem.startswith('capoeirista') and caminho.stem.endswith('_livre') and c in (16,17):
                    # O pé de ataque sobe acima do joelho. Marcas do desenho de chute
                    # são relativas à cabeça e acompanham a pequena retração do gesto.
                    ox,oy=((42,39),(42,41),(4,39),(-42,41),(-42,39),(-39,36),(26,37),(39,36))[d]
                    ex,ey=hx+ox,hy+oy
                    rgba=im.crop((c*128,d*128,c*128+128,d*128+128)).load()
                    pele=[]
                    for yy in range(max(0,ey-7),min(128,ey+8)):
                        for xx in range(max(0,ex-7),min(128,ex+8)):
                            vr,vg,vb,alfa=rgba[xx,yy]
                            if alfa>160 and vr>70 and vr>vg*1.18 and vg>vb*1.07:
                                pele.append((xx,yy))
                    chute=(round(median(px for px,py in pele)),round(median(py for px,py in pele))+2) if pele else (ex,ey)
                    apoio=max((e,r),key=lambda par:par[1])
                    e,r=sorted((chute,apoio))
                novo['sola_esq'][d].extend(e);novo['sola_dir'][d].extend(r)
        a.update(novo);ancoras.gravar(dados,arquivo)


if __name__=='__main__':
    pa=argparse.ArgumentParser(description=__doc__)
    pa.add_argument('classes',nargs='*',help='Rodar só para as classes indicadas')
    pa.add_argument('--recalcular',action='store_true',help='Ler as novas pinturas para remontar também as sete marcas originais')
    pa.add_argument('--processos',type=int,default=3)
    a=pa.parse_args()
    tarefas=[(f,a.recalcular) for f in sorted(VISUAIS.glob('*_c*_r*_*.png'))
             if ancoras.PADRAO_FOLHA.match(f.stem) and (not a.classes or f.name.split('_')[0] in a.classes)]
    from multiprocessing import Pool
    with Pool(a.processos) as p:p.starmap(marcar,tarefas)
    print(f'{len(tarefas)} folhas × 8 direções × 30 quadros conferidas.')
