"""Reconstrói as quatro folhas armadas e os editáveis SE das escolas selecionadas."""
import argparse
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import sys
from PIL import Image
from animar import DIRS, STATES, layers, nomes_camadas
from herois_inteiros import juntar

HUMANOS=Path(__file__).resolve().parent
RAIZ=HUMANOS.parents[3]
sys.path.insert(0,str(HUMANOS.parent/'piskel'))
from exportar_piskel import escritor

def publicar(classe,cabelo,roupa):
    atlas=Image.new('RGBA',(sum(n for n,_ in STATES.values())*128,8*128))
    se={}
    for d in range(8):
        col=0
        for estado,(n,_) in STATES.items():
            for i in range(n):
                planos=layers(classe,d,estado,i,True,cabelo,roupa)
                im=juntar(planos)
                limites=im.getchannel('A').point(lambda a:255 if a>45 else 0).getbbox()
                if not limites or min(limites[0],limites[1],128-limites[2],128-limites[3])<1:
                    raise ValueError((classe,cabelo,roupa,DIRS[d],estado,i,limites))
                atlas.paste(im,(col*128,d*128))
                if d==1:se[estado,i]=planos
                col+=1
    nome=f'{classe}_c{cabelo}_r{roupa}_equipado'
    atlas.save(RAIZ/'assets/visuais'/(nome+'.png'),compress_level=7)
    rel=Path(classe,'equipado',f'c{cabelo}-r{roupa}','SE.piskel')
    escritor(HUMANOS.parent/'piskel/projetos'/rel,STATES,nomes_camadas(classe),
             lambda st,i:se[st,i],' · '.join(rel.with_suffix('').parts))
    print(nome,flush=True)

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('classes',nargs='+',choices=('espadachim','arqueiro','atirador','mago','acolito'))
    args=parser.parse_args()
    with ProcessPoolExecutor(4) as pool:
        tarefas=[pool.submit(publicar,k,c,r) for k in args.classes for c in range(2) for r in range(2)]
        for tarefa in tarefas:tarefa.result()
