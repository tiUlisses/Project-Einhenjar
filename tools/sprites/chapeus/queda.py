"""Localiza o topo do crânio nos três quadros inclinados das pinturas de queda.

Lê o giro aplicado em herois_inteiros.py e animar.py. Compara uma amostra da
cabeça em guarda com o desenho já inclinado e encontra a posição que mantém
as mesmas mechas, olhos e contorno. Só cabeças das folhas de classe entram.
"""
import json
import math
from pathlib import Path

from PIL import Image, ImageChops

RAIZ = Path(__file__).resolve().parents[3]
VISUAIS = RAIZ / "assets/visuais"
CONFIG = RAIZ / "data/visual_equipamentos.json"
CLASSES = ("atirador", "acolito", "arqueiro", "espadachim", "mago", "capoeirista")
TABELA = [bytes(min(5, abs(v - tom) // 16) for v in range(256)) for tom in range(256)]


def luminancia(imagem):
    fundo = Image.new("L", imagem.size, 225)
    fundo.paste(imagem.convert("L"), mask=imagem.getchannel("A"))
    return fundo


def detectar(referencia, cabeca, caido, graus):
    # Cada pixel do mapa de erro representa uma possível posição do topo do crânio.
    # A margem mantém os recortes válidos quando a cabeça se aproxima da borda.
    margem = 40
    campo = Image.new("L", (208, 208), 225)
    campo.paste(luminancia(caido), (margem, margem))
    modelo = luminancia(referencia)
    custo = Image.new("L", (128, 128))
    rad = math.radians(graus)
    for y in range(-3, 23, 4):
        for x in range(-12, 13, 4):
            dx = round(x * math.cos(rad) + y * math.sin(rad))
            dy = round(-x * math.sin(rad) + y * math.cos(rad))
            rec = campo.crop((margem + dx, margem + dy, margem + dx + 128, margem + dy + 128))
            tom = modelo.getpixel((cabeca[0] + x, cabeca[1] + y))
            custo = ImageChops.add(custo, rec.point(TABELA[tom]))
    min_custo = custo.getextrema()[0]
    pontos = [i for i, v in enumerate(custo.tobytes()) if v == min_custo]
    return [round(sum(i % 128 for i in pontos) / len(pontos)), round(sum(i // 128 for i in pontos) / len(pontos)), -graus]


def calcular(folha):
    # O Mago e o Acólito recebem seu instrumento como uma camada sobre
    # a mesma pintura corporal. A queda precisa reencontrar o cabelo, e
    # não a extremidade de um cajado avançando sobre a silhueta.
    if folha.stem.startswith(("mago_", "acolito_")) and folha.stem.endswith("_equipado"):
        folha = folha.with_name(folha.name.replace("_equipado.png", "_livre.png"))
    ancora = json.loads((VISUAIS / "ancoras" / (folha.stem + ".json")).read_text())["ancoras"]["cabeca"]
    if folha.stem.startswith("capoeirista_"):
        return [[[ancora[d][2*c], ancora[d][2*c + 1], angulo]
                 for c,angulo in zip((23,24,25), (-15,-47,-81))] for d in range(8)]
    atirador = folha.stem.startswith("atirador_")
    angulos = (17, 48, 79) if atirador else (15, 47, 81)
    linhas = []
    with Image.open(folha) as im:
        for d in range(8):
            sentido = -1 if d in (3, 4, 5) else 1
            y = d * 128
            guarda = im.crop((10 * 128, y, 11 * 128, y + 128))
            cabeca = ancora[d][20:22]
            quadros = []
            for col, grau in enumerate(angulos, 23):
                caido = im.crop((col * 128, y, (col + 1) * 128, y + 128))
                quadros.append(detectar(guarda, cabeca, caido, sentido * grau))
            linhas.append(quadros)
    return linhas


if __name__ == "__main__":
    origem = CONFIG.read_text()
    chave = '"chapeus_na_queda"'
    saida = []
    for classe in CLASSES:
        for folha in sorted(VISUAIS.glob(classe + "_c?_r?_[el]*.png")):
            if folha.stem.rsplit("_", 1)[-1] not in ("equipado", "livre"):
                continue
            dados = json.dumps(calcular(folha), separators=(",", ":"))
            saida.append('\t\t' + json.dumps(folha.stem) + ": " + dados)
    bloco = "{\n" + ",\n".join(saida) + "\n\t}"
    if chave in origem:
        inicio = origem.index("{", origem.index(chave) + len(chave))
        _, tamanho = json.JSONDecoder().raw_decode(origem[inicio:])
        texto = origem[:inicio] + bloco + origem[inicio + tamanho:]
    else:
        fim = origem.rindex("}")
        texto = origem[:fim].rstrip() + ",\n\t" + chave + ": " + bloco + "\n" + origem[fim:]
    CONFIG.write_text(texto)
