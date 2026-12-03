"""Publica as folhas de classe, as juntas da caminhada e as cinco camadas do editável SE."""
import argparse
from concurrent.futures import ProcessPoolExecutor
import json
from pathlib import Path
import sys

from PIL import Image

from animar import DIRS, STATES, layers, nomes_camadas
from herois_inteiros import juntar

HUMANOS = Path(__file__).resolve().parent
RAIZ = HUMANOS.parents[3]
VISUAIS = RAIZ / 'assets/visuais'
ESCOLAS_PINTADAS = ('espadachim', 'arqueiro', 'mago', 'acolito')
sys.path.insert(0, str(HUMANOS.parent / 'piskel'))
sys.path.insert(0, str(RAIZ / 'tools/sprites'))
from exportar_piskel import escritor
from ancoras import gravar


def publicar_marcas(classe, cabelo, roupa, nome):
    from passada_pintada import marcas

    arquivo = VISUAIS / 'ancoras' / (nome + '.json')
    # As marcas das seis poses aprovadas permanecem na ficha do figurino. A
    # caminhada substitui suas seis colunas com as juntas usadas para pintá-la.
    dados = json.loads(arquivo.read_text())
    dados['modo'] = 'articulado'
    dados['_nota'] = ('Caminhada com juntas da pintura em passada_pintada.py. '
                      'Outras poses usam as marcas de referência do figurino. '
                      'Valores em pixels da célula de 128 × 128, por direção e coluna.')
    for direcao in range(len(DIRS)):
        for indice in range(STATES['andar'][0]):
            pontos = marcas(classe, direcao, indice, cabelo, roupa)
            coluna = STATES['repouso'][0] + indice
            for chave, linhas in dados['ancoras'].items():
                pontos_da_direcao = linhas[direcao]
                if chave in pontos:
                    x, y = pontos[chave]
                else:
                    origem_x, origem_y = pontos_da_direcao[:2]
                    regiao = 'cintura' if chave in ('quadril', 'cintura', 'costas') else 'cabeca'
                    dx, dy = pontos['deslocamento_' + regiao]
                    x, y = origem_x + dx, origem_y + dy
                pontos_da_direcao[2 * coluna:2 * coluna + 2] = [round(x), round(y)]
    gravar(dados, arquivo)


def publicar(classe, cabelo, roupa, modo='equipado'):
    atlas = Image.new('RGBA', (sum(n for n, _ in STATES.values()) * 128, 8 * 128))
    sudeste = {}
    for direcao, orientacao in enumerate(DIRS):
        coluna = 0
        for estado, (quadros, _) in STATES.items():
            for indice in range(quadros):
                planos = layers(classe, direcao, estado, indice, modo == 'equipado', cabelo, roupa)
                figura = juntar(planos)
                caixa = figura.getchannel('A').point(lambda a: 255 if a > 45 else 0).getbbox()
                if not caixa or min(caixa[0], caixa[1], 128 - caixa[2], 128 - caixa[3]) < 1:
                    raise ValueError((classe, cabelo, roupa, orientacao, estado, indice, caixa))
                atlas.paste(figura, (coluna * 128, direcao * 128))
                if orientacao == 'SE':
                    sudeste[estado, indice] = planos
                coluna += 1
    nome = f'{classe}_c{cabelo}_r{roupa}_{modo}'
    atlas.save(VISUAIS / (nome + '.png'), compress_level=7)
    rel = Path(classe, modo, f'c{cabelo}-r{roupa}', 'SE.piskel')
    escritor(HUMANOS.parent / 'piskel/projetos' / rel, STATES, nomes_camadas(classe),
             lambda estado, i: sudeste[estado, i], ' · '.join(rel.with_suffix('').parts))
    if classe in ESCOLAS_PINTADAS:
        publicar_marcas(classe, cabelo, roupa, nome)
    elif classe == 'atirador':
        from animar import marcar_guarda_atiradora
        arquivo = VISUAIS / 'ancoras' / (nome + '.json')
        dados = json.loads(arquivo.read_text())
        marcar_guarda_atiradora(dados, modo == 'equipado', roupa)
        gravar(dados, arquivo)
    print(nome, flush=True)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('classes', nargs='+', choices=ESCOLAS_PINTADAS + ('atirador',))
    parser.add_argument('--modo', choices=('livre', 'equipado', 'ambos'), default='equipado')
    args = parser.parse_args()
    modos = ('livre', 'equipado') if args.modo == 'ambos' else (args.modo,)
    with ProcessPoolExecutor(4) as pool:
        tarefas = [pool.submit(publicar, classe, cabelo, roupa, modo) for classe in args.classes
                   for cabelo in range(2) for roupa in range(2) for modo in modos]
        for tarefa in tarefas:
            tarefa.result()
