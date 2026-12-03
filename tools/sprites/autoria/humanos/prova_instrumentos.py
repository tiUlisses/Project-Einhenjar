"""Confere o corpo, a empunhadura, os instrumentos alternativos e a preparação para exportar."""
from hashlib import md5, sha256
from pathlib import Path
import json
from PIL import Image, ImageChops
from instrumentos_do_gabinete_e_da_matriz import ITENS, ROOT, VISUAIS

def verificar():
    pasta=VISUAIS/'equipamentos'/'instrumentos'
    catalogo={it['id']:it for it in json.loads((ROOT/'data/catalogo/equipamentos.json').read_text())['itens']}
    quadros=0
    for classe,itens in ITENS.items():
        for cabelo in range(2):
            for roupa in range(2):
                prefixo=f'{classe}_c{cabelo}_r{roupa}'
                livre=Image.open(VISUAIS/f'{prefixo}_livre.png').convert('RGBA')
                armado=Image.open(VISUAIS/f'{prefixo}_equipado.png').convert('RGBA')
                marcas=set()
                for item in itens:
                    assert item in catalogo,item
                    p=pasta/f'{prefixo}_{item}.png'
                    metadados=p.with_suffix('.png.import').read_text()
                    uri='res://'+p.relative_to(ROOT).as_posix()
                    assert uri in metadados and md5(uri.encode()).hexdigest() in metadados,p
                    marcas.add(sha256(p.read_bytes()).digest())
                    img=Image.open(p).convert('RGBA')
                    assert img.size==livre.size==(3840,1024),p
                    if item==itens[0]:
                        composto=Image.alpha_composite(livre,img)
                        erro=ImageChops.difference(composto,armado)
                        assert not any(banda.getbbox() for banda in erro.split()), (prefixo,'diferença entre preview e item vestido')
                    alfa=img.getchannel('A')
                    for vista in range(8):
                        for coluna in range(26):
                            x,y=coluna*128,vista*128
                            limites=alfa.crop((x,y,x+128,y+128)).point(lambda n:255 if n>48 else 0).getbbox()
                            assert limites and min(limites[0],limites[1],128-limites[2],128-limites[3])>=1,(p,vista,coluna,limites)
                            quadros+=1
                assert len(marcas)==len(itens),(prefixo,'dois instrumentos idênticos')
                def ancoras(sufixo):
                    return json.loads((VISUAIS/'ancoras'/f'{prefixo}_{sufixo}.json').read_text())['ancoras']
                assert ancoras('livre')==ancoras('equipado'),prefixo
    print('instrumentos ok:',len(ITENS['mago'])+len(ITENS['acolito']),'itens, 56 folhas,',quadros,'recortes e oito figuras recompostas')

if __name__=='__main__':
    verificar()
