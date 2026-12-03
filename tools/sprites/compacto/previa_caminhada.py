"""Monta a prancha animada de revisão usando os atlas do porto."""
from functools import lru_cache
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

RAIZ = Path(__file__).resolve().parents[3]
ATLAS = RAIZ / 'assets/visuais'
SAIDA = RAIZ / 'docs/arte/anime-compacto/Passadas-e-personagens.webp'
PAPEL, TINTA, FUNDO = '#f4efe4', '#243d38', '#d4d8ca'
ELENCO = (('atirador_c0_r0_livre', 'Atiradora'), ('capanga', 'Capanga dos Studart'), ('devedor', 'Devedor'))
CIVIS = (('dragao', 'Dragão do Mar'), ('tia_simoa', 'Tia Simoa'), ('joana', 'Joana Quitéria'), ('jangadeiro', 'Jangadeiro'))


@lru_cache(None)
def fonte(tamanho, titulo=False):
    mac = Path('/System/Library/Fonts/Supplemental')
    nomes = [mac / 'Georgia.ttf', 'DejaVuSerif.ttf'] if titulo else [mac / 'Arial Bold.ttf', 'DejaVuSans-Bold.ttf']
    for nome in nomes:
        try:
            return ImageFont.truetype(str(nome), tamanho)
        except OSError:
            continue
    return ImageFont.load_default(size=tamanho)


@lru_cache(None)
def atlas(nome):
    with Image.open(ATLAS / (nome + '.png')) as im:
        return im.convert('RGBA')


def celula(im, nome, direcao, coluna, x, y, escala):
    origem = atlas(nome)
    lado = origem.height // 8
    quadro = origem.crop((coluna * lado, direcao * lado, (coluna + 1) * lado, (direcao + 1) * lado))
    if quadro.getbbox() is None:
        raise ValueError(f'Quadro vazio de {nome}: {direcao}, {coluna}')
    tam = round(lado * escala)
    quadro = quadro.resize((tam, tam), Image.Resampling.NEAREST)
    im.paste(quadro, (x - round(64 * escala), y - round(107 * escala)), quadro)


def desenhar(fase):
    im = Image.new('RGB', (960, 887), PAPEL)
    d = ImageDraw.Draw(im)
    d.text((26, 18), 'Passadas no cais', font=fonte(40, True), fill=TINTA)
    d.text((933, 43), 'Einhenhar Saga', font=fonte(15), anchor='rm', fill='#7a4a36')
    d.line((26, 78, 934, 78), fill='#bcc4b6', width=2)
    centros = (288, 544, 800)
    for cx, titulo in zip(centros, ('Frente', 'Costas', 'Perfil')):
        d.text((cx, 105), titulo, fill=TINTA, font=fonte(20), anchor='mm')
    for linha, (nome, titulo) in enumerate(ELENCO):
        topo = 127 + linha * 155
        d.rounded_rectangle((26, topo, 934, topo + 148), 8, fill=FUNDO)
        rotulo = titulo.replace(' dos ', '\ndos ')
        d.multiline_text((42, topo + 70), rotulo, fill=TINTA, font=fonte(16), anchor='lm', spacing=3)
        for cx, direcao in zip(centros, (2, 6, 0)):
            pe = topo + 126
            d.ellipse((cx - 24, pe - 3, cx + 24, pe + 3), fill='#b6bcae')
            celula(im, nome, direcao, 4 + fase, cx, pe, 1.29)
    d.text((26, 611), 'Gente do porto', font=fonte(31, True), fill=TINTA)
    d.rounded_rectangle((26, 660, 934, 858), 8, fill=FUNDO)
    for i, (nome, titulo) in enumerate(CIVIS):
        cx, pe = 140 + i * 226, 808
        d.ellipse((cx - 25, pe - 3, cx + 25, pe + 3), fill='#b6bcae')
        direcao = (2, 6, 0, 1)[i]
        celula(im, nome, direcao, 4 + fase, cx, pe, 1.48)
        d.text((cx, 835), titulo, font=fonte(17), fill=TINTA, anchor='mm')
    return im


if __name__ == '__main__':
    frames = [desenhar(i) for i in range(6)]
    frames[0].save(SAIDA, format='WEBP', save_all=True, append_images=frames[1:], duration=120, loop=0, lossless=True, method=5)
