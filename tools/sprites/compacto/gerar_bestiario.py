"""Monta o bestiário offline com as fichas de lore e quadros dos atlas reais."""
from base64 import b64encode
from html import escape
from io import BytesIO
from pathlib import Path
from exportar import QUADROS, TEMPOS_MS

from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
ART = ROOT / 'docs/arte'
BIBLE = ROOT / 'docs/lore/mundo-e-classes-v0.2.md'
ATLAS = ROOT / 'docs/lore/atlas-do-ceara.md'
REGIONS = ('Fortaleza', 'Sertão Central', 'Litoral Leste', 'Serra de Baturité', 'Cariri', 'Inhamuns', 'Norte')
HOUSES = dict(zip(('Studart', 'Queiroz', 'Caminha', 'Barroso', 'Alencar', 'Feitosa', 'Frota'), REGIONS))
FILES = {
    'Capanga dos Studart': 'capanga', 'Atirador de aluguel': 'capanga_rifle',
    'Devedor': 'devedor', 'O Cobrador': 'cobrador',
    'Fuliginoso': 'fuliginoso', 'Autômato de Lume': 'automato_de_lume'
}
DEMO = 'Na missão'
LORE = 'Previsto na bíblia'
PITCH = 'Proposta do atlas'


def table(path, header):
    lines = path.read_text().splitlines()
    start = next(i for i, line in enumerate(lines) if line.startswith(header))
    for line in lines[start + 2:]:
        if not line.startswith('|'):
            break
        yield [cell.strip() for cell in line.strip('|').split('|')]


def entries():
    result = [
        ('Capanga dos Studart', 'Fortaleza', 'Peixeira em guarda e cotovelo recolhido junto à barricada.', 'Fecha a distância, recolhe a peixeira e corta à frente. Aparece desde a primeira leva do cais.', DEMO, 'Greve do porto'),
        ('Atirador de aluguel', 'Fortaleza', 'O comprimento do rifle e o braço dianteiro sustentam a mira.', 'Põe a carabina no ombro e marca uma linha antes do disparo. Aparece no bloqueio e na guarda do armazém.', DEMO, 'Greve do porto'),
        ('Devedor', 'Fortaleza', 'Figura encapuzada. As tiras de papel acompanham a investida.', 'Ataca de perto na guarda do armazém e entre os Credores chamados pelo chefe.', DEMO, 'Greve do porto')
    ]
    for name, region, shape, action in table(BIBLE, '| Criatura | Região |'):
        state = DEMO if name in FILES else LORE
        region = 'Litoral Leste' if region == 'Litoral' else region
        if name == 'Fuliginoso':
            action = 'Ataca em grupo nas levas do cais. Abaixa o tronco e varre um arco curto com o punho de carvão.'
        elif name == 'Autômato de Lume':
            action = 'Elite da terceira leva e da guarda do armazém. Aquece a caldeira durante 1,15 s antes de liberar um jato de vapor na faixa marcada.'
        result.append((name, region, shape, action, state, 'Bestiário regional'))
    for name, sin, house, shape in table(BIBLE, '| Faminto | Pecado |'):
        state = DEMO if name == 'O Cobrador' else LORE
        role = f'Representa a {sin.lower()} e ronda a Casa {house}.'
        if state == DEMO:
            role += ' Confronto do armazém. Convoca os Devedores.'
        result.append((name, HOUSES[house], shape, role, state, 'Sete Famintos'))
    for name, shape, action in table(ATLAS, '| Criatura | Silhueta e lugar |'):
        result.append((name, 'Norte', shape, action, PITCH, 'Proposta regional'))
    return result


def sprite_viewer(name):
    path = ROOT / 'assets/visuais' / (FILES[name] + '.png')
    with Image.open(path) as file:
        sheet = file.convert('RGBA')
    if sheet.size != (26 * 128, 8 * 128):
        raise ValueError(f'Atlas de combate inválido: {path}')
    encoded = BytesIO()
    sheet.save(encoded, 'WEBP', lossless=True, method=4)
    data = b64encode(encoded.getvalue()).decode('ascii')
    offset = 0
    poses = []
    for label, length, timing in zip(('Repouso', 'Caminhada', 'Guarda', 'Ataque', 'Dano', 'Queda'), QUADROS, TEMPOS_MS):
        poses.append(f'<option value="{offset}" data-length="{length}" data-ms="{timing}">{label}</option>')
        offset += length
    directions = ('Leste', 'Sudeste', 'Sul', 'Sudoeste', 'Oeste', 'Noroeste', 'Norte', 'Nordeste')
    views = ''.join(f'<option value="{i}" {"selected" if i == 1 else ""}>{d}</option>' for i, d in enumerate(directions))
    return f'''<figure class="animation">
<div class="stage"><span role="img" aria-label="{escape(name)} em repouso, vista sudeste" class="sprite" style="background-image:url(data:image/webp;base64,{data})"></span></div>
<figcaption hidden><label>Pose<select class="pose">{"".join(poses)}</select></label><label>Vista<select class="view">{views}</select></label>
<div class="transport"><button type="button" class="play">Reproduzir</button><button type="button" class="next">Próximo quadro</button></div></figcaption></figure>'''


def card(entry):
    name, region, shape, role, status, family = entry
    art = sprite_viewer(name) if name in FILES else ''
    dialogue = ''
    if name == 'O Cobrador':
        with Image.open(ROOT / 'assets/interface/cobrador.png') as file:
            portrait = file.convert('RGBA')
        portrait.thumbnail((96, 96), Image.Resampling.LANCZOS)
        png = BytesIO()
        portrait.save(png, 'PNG', optimize=True)
        face = b64encode(png.getvalue()).decode('ascii')
        dialogue = f'<p class="face interlocutor"><img src="data:image/png;base64,{face}" alt="Retrato do Cobrador"><span>Retrato de diálogo<br>Livro-caixa e desfecho do chefe</span></p>'
    return f'''<article data-regiao="{escape(region)}" data-status="{escape(status)}">
<header><div class="meta">{escape(region)} · {escape(family)}</div><h3>{escape(name)}</h3><span class="tag">{escape(status)}</span></header>{art}
<div class="desc"><p>{escape(shape.rstrip('.'))}.</p><p>{escape(role.rstrip('.'))}.</p>{dialogue}</div></article>'''


def main():
    all_entries = entries()
    rendered = {entry[0]: card(entry) for entry in all_entries}
    sections = []
    for title, identifier, records in (
        ('Elenco ilustrado', 'ilustrado', [rendered[n] for n in FILES]),
        ('Criaturas e Famintos documentados', 'previstos', [rendered[e[0]] for e in all_entries if e[4] == LORE]),
        ('Propostas para o Norte', 'norte', [rendered[e[0]] for e in all_entries if e[4] == PITCH])
    ):
        sections.append(f'<section id="{identifier}"><h2>{title}</h2><div class="grid">{"".join(records)}</div></section>')
    template = Path(__file__).with_name('bestiario.html').read_text()
    def options(labels):
        return ''.join(f'<option>{escape(label)}</option>' for label in labels)
    output = template.replace('<!--REGIOES-->', options(REGIONS)).replace('<!--ESTADOS-->', options((DEMO, LORE, PITCH))).replace('<!--FICHAS-->', '\n'.join(sections))
    (ART / 'bestiario.html').write_text(output)


if __name__ == '__main__':
    main()
