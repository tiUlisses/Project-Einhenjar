"""Produção de projetos de animação do elenco no formato aberto Piskel v2."""
import argparse
import base64
from collections import OrderedDict
import io
import json
from pathlib import Path
import sys
from PIL import Image

SIZE = 128
DIRECOES = ['L','SE','S','SO','O','NO','N','NE']
CLASSES = ['espadachim','mago','arqueiro','acolito','atirador','capoeirista']
INIMIGOS = {'devedor':'dev','fuliginoso':'ful','automato-de-lume':'aut',
            'o-cobrador':'cob','capanga-dos-studart':'cap','atirador-de-aluguel':'rif'}

def linha_json(objeto):
    return json.dumps(objeto, ensure_ascii=False, separators=(',',':'))

def destinos(classe, direcao, humanos, inimigos):
    if classe in CLASSES:
        import animar
        for modo in ['livre','equipado']:
            for roupa in range(2):
                for cabelo in range(2):
                    caminho = Path(classe,modo,f'c{cabelo}-r{roupa}',direcao+'.piskel')
                    folhas = humanos/'PNG'/caminho.with_suffix('.png')
                    def pintar(estado,quadro,modo=modo,cabelo=cabelo,roupa=roupa):
                        return animar.layers(classe,DIRECOES.index(direcao),estado,quadro,
                                             modo=='equipado',cabelo,roupa)
                    yield caminho, folhas, animar.STATES, animar.nomes_camadas(classe), pintar
    else:
        estados = OrderedDict(zip(('repouso','andar','guarda','acao','dano','queda'),
                                 [(4,200),(6,120),(4,170),(5,115),(3,130),(4,155)]))
        fonte = Path(classe+'_padrao',direcao+'.piskel')
        folhas = inimigos/'PNG'/fonte.with_suffix('.png')
        with Image.open(folhas) as file:
            sheet = file.convert('RGBA')
        linhas = {estado:i for i,estado in enumerate(estados)}
        def pintar(estado, quadro):
            x, y = quadro * SIZE, linhas[estado] * SIZE
            return [sheet.crop((x, y, x + SIZE, y + SIZE))]
        yield Path('inimigos')/fonte, folhas, estados, ['Figura inteira'], pintar

def escritor(caminho,estados,nomes,pintar,nome_projeto):
    quadros=sum(n for n,_dur in estados.values())
    bandas=[Image.new('RGBA',(SIZE*quadros,SIZE)) for _ in nomes]
    i=0
    for estado,(n,_dur) in estados.items():
        for quadro in range(n):
            camadas=pintar(estado,quadro)
            assert len(camadas)==len(bandas)
            for banda,cel in zip(bandas,camadas):
                assert cel.size==(SIZE,SIZE) and cel.mode=='RGBA'
                banda.paste(cel,(i*SIZE,0))
            i+=1
    sequencia=[[indice] for indice in range(quadros)]
    planos=[]
    for nome,imagem in zip(nomes,bandas):
        buf=io.BytesIO()
        imagem.save(buf,'PNG',compress_level=6)
        dados=base64.b64encode(buf.getvalue()).decode('ascii')
        parte={'layout':sequencia,'base64PNG':'data:image/png;base64,'+dados}
        planos.append(linha_json({'name':nome,'opacity':1,'frameCount':quadros,'chunks':[parte]}))
    intervalos=[];inicio=1
    for estado,(n,ms) in estados.items():
        intervalos.append(f'{estado} {inicio}–{inicio+n-1} ({ms} ms)')
        inicio+=n
    dados={'name':nome_projeto,'description':'; '.join(intervalos),
           'fps':8,'width':SIZE,'height':SIZE,'layers':planos,'hiddenFrames':[]}
    caminho.parent.mkdir(exist_ok=True,parents=True)
    temporario=caminho.with_suffix('.parcial')
    temporario.write_text(linha_json({'modelVersion':2,'piskel':dados}),encoding='utf-8')
    temporario.replace(caminho)

def verificar(caminho,folhas,estados,nomes):
    """Lê o arquivo final a partir do disco e recompõe os PNGs das camadas na ordem de pintura."""
    if not folhas.is_file():raise FileNotFoundError(folhas)
    com=json.loads(caminho.read_text(encoding='utf-8'))
    if com['modelVersion']!=2:raise ValueError('Modelo Piskel inválido')
    p=com['piskel'];quadros=sum(n for n,_ in estados.values())
    assert p['width']==SIZE and p['height']==SIZE and len(p['layers'])==len(nomes)
    fundo=Image.new('RGBA',(SIZE*quadros,SIZE))
    for nome,dados in zip(nomes,p['layers']):
        plano=json.loads(dados)
        assert plano['name']==nome and plano['frameCount']==quadros and plano['opacity']==1
        assert len(plano['chunks'])==1
        chunk=plano['chunks'][0]
        assert chunk['layout']==[[i] for i in range(quadros)]
        im=Image.open(io.BytesIO(base64.b64decode(chunk['base64PNG'].split(',',1)[1],validate=True)))
        assert im.size==fundo.size and im.mode=='RGBA'
        fundo.alpha_composite(im)
    atlas=Image.open(folhas).convert('RGBA');indice=0
    for row,(estado,(n,_dur)) in enumerate(estados.items()):
        for col in range(n):
            composto=fundo.crop((SIZE*indice,0,SIZE*(indice+1),SIZE))
            esperado=atlas.crop((SIZE*col,SIZE*row,SIZE*(col+1),SIZE*(row+1)))
            # A composição RGBA não conserva tinta em um pixel completamente transparente.
            esperado = Image.alpha_composite(Image.new('RGBA', esperado.size), esperado)
            if composto.tobytes()!=esperado.tobytes():
                raise ValueError(f'Divergência RGBA no projeto {caminho.name}, {estado}, quadro {col+1}')
            indice+=1
    return quadros

def main():
    ar=argparse.ArgumentParser(description=__doc__)
    ar.add_argument('--humanos',type=Path,required=True,help='Pasta de animar.py, figurinos.py e rostos.py')
    ar.add_argument('--inimigos',type=Path,required=True,help='Pasta de fontes/ e PNG/ dos inimigos')
    ar.add_argument('--saida',type=Path,required=True)
    ar.add_argument('--direcao',default='SE',choices=DIRECOES+['todas'])
    ar.add_argument('--classe',default='todos',choices=CLASSES+list(INIMIGOS)+['todos','classes','inimigos'])
    ar.add_argument('--etapa',default='completa',choices=['escrever','verificar','completa'])
    args=ar.parse_args()
    sys.path[:0]=[str(args.humanos.resolve()),str((args.inimigos/'fontes').resolve())]
    if args.classe=='todos':selecao=CLASSES+list(INIMIGOS)
    elif args.classe=='classes':selecao=CLASSES
    elif args.classe=='inimigos':selecao=list(INIMIGOS)
    else:selecao=[args.classe]
    total=0;arquivos=0
    for slug in selecao:
        for direcao in DIRECOES if args.direcao=='todas' else [args.direcao]:
            for rel,folhas,estados,nomes,pintar in destinos(slug,direcao,args.humanos,args.inimigos):
                caminho=args.saida/rel
                if args.etapa!='verificar':escritor(caminho,estados,nomes,pintar,' · '.join(rel.with_suffix('').parts))
                if args.etapa!='escrever':total+=verificar(caminho,folhas,estados,nomes)
                arquivos+=1
        print(slug,arquivos,flush=True)
    print('Projetos:',arquivos,'Quadros comparados:',total,flush=True)
if __name__=='__main__':main()
