"""Reúne fontes editáveis e folhas por direção do elenco em um arquivo de trabalho."""
import argparse
from io import BytesIO
from pathlib import Path
from tempfile import NamedTemporaryFile, TemporaryDirectory
from zipfile import ZIP_DEFLATED, ZipFile

from PIL import Image
from exportar import CLASSES, DIRECOES, QUADROS, intercambio, variantes


RAIZ = Path(__file__).resolve().parents[3]
MORADORES = ('dragao', 'tia_simoa', 'joana', 'jangadeiro')


def elenco(raiz):
    visuais = raiz / 'assets/visuais'
    atores = [(nome, pasta, estados, ator) for nome, pasta, estados, ator, _ in
              variantes(Path('humanos/PNG'), Path('inimigos/PNG'))]
    atores.extend((ator, Path('moradores/PNG') / ator, 2, ator) for ator in MORADORES)
    for cabelo in range(2):
        for roupa in range(2):
            for modo in ('livre','equipado'):
                nome = f'capoeirista_c{cabelo}_r{roupa}_ginga_{modo}'
                pasta = Path('humanos/PNG/capoeirista/ginga') / modo / f'c{cabelo}-r{roupa}'
                atores.append((nome,pasta,4,nome))
    for nome, pasta, estados, ator in atores:
        with Image.open(visuais / (ator + '.png')) as arquivo:
            atlas = arquivo.convert('RGBA')
        comprimentos = (6,6,6,6) if "_ginga_" in nome else QUADROS[:estados]
        if atlas.size != (128 * sum(comprimentos), 128 * len(DIRECOES)):
            raise ValueError(f'Dimensão inesperada para o atlas de {ator}: {atlas.size}')
        yield nome, pasta, atlas, comprimentos


def folhas_direcionais(pacote, raiz):
    for _, pasta, atlas, comprimentos in elenco(raiz):
        for indice, direcao in enumerate(DIRECOES):
            folha = Image.new('RGBA', (128 * max(comprimentos), 128 * len(comprimentos)))
            inicio = 0
            y = indice * 128
            for linha, comprimento in enumerate(comprimentos):
                fim = inicio + comprimento * 128
                folha.paste(atlas.crop((inicio, y, fim, y + 128)), (0, linha * 128))
                inicio = fim
            png = BytesIO()
            folha.save(png, format='PNG')
            pacote.writestr((pasta / (direcao + '.png')).as_posix(), png.getvalue())


def pares_ro(pacote, raiz):
    pacote.write(raiz / 'tools/sprites/compacto/Intercambio-SPR-ACT.md', 'LEIA-ME.md')
    with TemporaryDirectory() as pasta:
        for nome, _, atlas, comprimentos in elenco(raiz):
            direcoes = []
            for linha in range(len(DIRECOES)):
                inicio = 0
                y = 128 * linha
                estados = []
                for comprimento in comprimentos:
                    fim = inicio + 128 * comprimento
                    estados.append([atlas.crop((x, y, x + 128, y + 128)) for x in range(inicio, fim, 128)])
                    inicio = fim
                direcoes.append(estados)
            intercambio(Path(pasta), nome, direcoes)
            for sufixo in ('.act', '.spr'):
                arquivo = Path(pasta) / (nome + sufixo)
                pacote.write(arquivo, arquivo.name)
                arquivo.unlink()


def fontes(pacote, raiz):
    ferramentas = raiz / 'tools/sprites'
    autoria = ferramentas / 'autoria'
    for grupo, destino, extensoes in [
        (autoria, '', ('.md', '.py', '.json', '.png', '.piskel')),
        (ferramentas / 'ameacas_anime', 'inimigos/ameacas_anime', ('.md', '.py', '.png')),
        (ferramentas / 'efeitos', 'efeitos/fontes', ('.py', '.png')),
    ]:
        for arquivo in sorted(grupo.rglob('*')):
            if arquivo.is_file() and arquivo.suffix in extensoes:
                pacote.write(arquivo, (Path(destino) / arquivo.relative_to(grupo)).as_posix())
    exportador = ferramentas / 'compacto/exportar.py'
    pacote.write(exportador, 'exportar.py')
    pacote.write(exportador, 'inimigos/compacto/exportar.py')
    pacote.write(ferramentas / 'civis_do_cais.py', 'moradores/fontes/civis_do_cais.py')
    pacote.write(ferramentas / 'civis/passada.py', 'moradores/fontes/civis/passada.py')
    assets = raiz / 'assets'
    for classe in CLASSES:
        for cabelo in range(2):
            for roupa in range(2):
                rosto = f'{classe}_c{cabelo}_r{roupa}_rosto.png'
                pacote.write(assets / 'visuais' / rosto, 'retratos/' + rosto)
    for ator in MORADORES:
        for vista in ('E', 'SE', 'S', 'NE', 'N'):
            figura = Path('civis') / ator / 'figura' / (vista + '.png')
            pacote.write(ferramentas / figura, (Path('moradores/fontes') / figura).as_posix())
        pacote.write(assets / 'interface' / (ator + '.png'), f'retratos/moradores/{ator}.png')
    for origem, destino in [
        ('visuais/efeitos_anime.png', 'efeitos/efeitos_anime.png'),
        ('sprites/projeteis_anime.png', 'efeitos/projeteis_anime.png'),
        ('interface/cobrador.png', 'retratos/interlocutores/cobrador.png'),
        ('interface/tecnicas_anime.png', 'interface/tecnicas_anime.png'),
        ('interface/esquiva_anime.png', 'interface/esquiva_anime.png'),
        ('sprites/livro_caixa.png', 'itens/livro_caixa.png'),
        ('sprites/pagina_cobrador.png', 'itens/pagina_cobrador.png'),
        ('sprites/polvora_fina.png', 'itens/polvora_fina.png'),
    ]:
        pacote.write(assets / origem, destino)


def montar(raiz, destino, ro=False):
    destino.parent.mkdir(parents=True, exist_ok=True)
    with NamedTemporaryFile(dir=destino.parent, delete=False) as temporario:
        caminho = Path(temporario.name)
    try:
        with ZipFile(caminho, 'w', ZIP_DEFLATED, compresslevel=4) as pacote:
            if ro:
                pares_ro(pacote, raiz)
            else:
                fontes(pacote, raiz)
                folhas_direcionais(pacote, raiz)
        caminho.replace(destino)
    finally:
        caminho.unlink(missing_ok=True)
    print(destino)


if __name__ == '__main__':
    opcoes = argparse.ArgumentParser(description=__doc__)
    opcoes.add_argument('--ro', action='store_true', help='gerar os pares de intercâmbio SPR e ACT')
    opcoes.add_argument('saida', type=Path, nargs='?', help='caminho do arquivo ZIP')
    args = opcoes.parse_args()
    nome = 'Intercambio-SPR-ACT.zip' if args.ro else 'Elenco-anime-compacto.zip'
    destino = args.saida or RAIZ / 'docs/arte/anime-compacto' / nome
    montar(RAIZ, destino, args.ro)
