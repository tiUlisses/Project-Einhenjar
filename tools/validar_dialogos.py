#!/usr/bin/env python3
"""Confere os dialogos contra as regras do guia de voz e o formato do motor.

Uso: python3 tools/validar_dialogos.py [arquivo.json ...]
Sem argumentos, confere data/dialogos.json e todos de data/dialogos/.
Erros fazem o script sair com codigo 1; avisos so aparecem.

Regras (docs/lore/guia-de-voz-e-nomes.md, proposta): balao ate 140 caracteres, ate 3
baloes antes de uma escolha, opcoes ate 12 palavras e no maximo 4, sem travessao,
sem palavras proibidas, NPC nunca pronuncia o nome do jogador.
"""
import glob
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PROIBIDAS = ["nordestino", "nordestina", "nordeste", "empresa", "favela", "galera", "tchau", "beleza", " ok", "okay",
             "quilômetro", "quilometro", "metro", "metros", "centímetro", "litro", "litros", "escolhido", "escolhida",
             "só você pode", "o destino te escolheu"]
MARCADORES = {"nome", "o_desperto", "O_desperto", "Desperto", "moco", "o", "ele", "escola", "mestre", "mestre_curto", "Mestre_curto",
              "lugar_escola", "data_promissoria", "a_escola", "treino_basico", "treino_mecanica", "recurso", "no_portao", "na_escola", "da_escola"}
ESTADOS_OK = re.compile(r"^(protagonista_origem|protagonista_tratamento|protagonista_casa_de_fora|prologo_abrigo|"
                        r"greve_livro_caixa|cobrador_ato|cobrador_culpado|classe|quest:[a-z0-9_]+|etapa:[a-z0-9_]+)$")
CANON = {"simoa_intro", "onda_1", "onda_2", "onda_3", "dragao_apos_greve", "livro_caixa", "cobrador_morre", "final",
         "final_jornal", "final_henriqueta", "jangadeiro", "simoa_espera", "dragao_espera", "joana_espera", "fim_demo"}

erros = []
avisos = []


def elenco() -> set:
    nomes = {"", "{nome}", "Tia Simoa", "Francisco, o Dragão do Mar", "Joana Quitéria", "Jangadeiro", "O Cobrador"}
    arquivos = [os.path.join(ROOT, "data", "npcs.json")] + sorted(glob.glob(os.path.join(ROOT, "data", "npcs", "*.json")))
    for a in arquivos:
        npcs = json.load(open(a, encoding="utf-8"))
        for k, v in npcs.items():
            if isinstance(v, dict):
                nomes.add(v.get("nome", ""))
    return nomes


def forma(e):
    """O esqueleto que uma variante de classe precisa manter: escolhas (id, segue, se),
    acoes, flags e condicoes. So o texto e quem fala mudam."""
    def limpa(x):
        if isinstance(x, dict):
            return {k: limpa(v) for k, v in x.items() if k not in ("texto", "quem", "linhas")}
        if isinstance(x, list):
            return [limpa(v) for v in x]
        return x
    return limpa(e)


def condicoes_das_linhas(e):
    """As condicoes 'se' dos baloes (fala de origem, de escolha anterior...), sem contar
    repeticoes: a variante pode reescrever os baloes, mas nao perder nem inventar um caso."""
    out = set()
    for bloco in [e] + list(e.get("variantes", [])):
        for ln in bloco.get("linhas", []):
            if "se" in ln:
                out.add(json.dumps(ln["se"], sort_keys=True, ensure_ascii=False))
    return out


def checar_variantes_de_classe(db):
    """'<id>@<classe>' substitui '<id>' na classe: a base precisa existir e o esqueleto
    (escolhas, acoes, condicoes) tem de ser o mesmo, para a quest seguir igual."""
    for k, v in db.items():
        if "@" not in k:
            continue
        base, classe = k.split("@", 1)
        if base not in db:
            erros.append(f"{k}: variante de classe sem dialogo base {base!r}")
            continue
        if not os.path.exists(os.path.join(ROOT, "data", f"classe_{classe}.json")):
            erros.append(f"{k}: classe desconhecida {classe!r}")
        if forma(v) != forma(db[base]):
            erros.append(f"{k}: escolhas, acoes ou condicoes diferentes da base {base!r}")
        if condicoes_das_linhas(v) != condicoes_das_linhas(db[base]):
            erros.append(f"{k}: as falas condicionais (origem, escolhas anteriores) nao sao as mesmas da base {base!r}")
        for x in v.get("escolhas", []):
            if x.get("segue") and "@" in x["segue"]:
                erros.append(f"{k}: 'segue' aponta para variante {x['segue']!r} (use o id base)")


def checar_cond(onde, c):
    if isinstance(c, list):
        for x in c:
            checar_cond(onde, x)
        return
    if not isinstance(c, dict):
        erros.append(f"{onde}: condicao invalida {c!r}")
        return
    if "ou" in c:
        checar_cond(onde, c["ou"])
        return
    if "flag" in c:
        return
    if "tem_item" in c:
        return
    est = c.get("estado", "")
    if not ESTADOS_OK.match(est):
        erros.append(f"{onde}: estado desconhecido {est!r}")
    if c.get("operador", "==") not in ("==", "!="):
        erros.append(f"{onde}: operador invalido {c.get('operador')!r}")


def checar_texto(onde, t, quem=None, opcao=False):
    if "—" in t or "–" in t:
        erros.append(f"{onde}: travessao ou meia-risca")
    for m in re.findall(r"\{([^}]*)\}", t):
        if m not in MARCADORES:
            erros.append(f"{onde}: marcador desconhecido {{{m}}}")
    if "{nome}" in t and quem not in ("", None):
        erros.append(f"{onde}: NPC pronunciando o nome do jogador")
    baixo = " " + t.lower()
    for p in PROIBIDAS:
        if re.search(r"(?<![\wà-ú])" + re.escape(p.strip()) + r"(?![\wà-ú])", baixo):
            erros.append(f"{onde}: palavra proibida {p.strip()!r}")
    if opcao:
        palavras = len(re.sub(r"^\[[^\]]+\]\s*", "", t).split())
        if palavras > 12:
            erros.append(f"{onde}: opcao com {palavras} palavras (max 12)")
    elif len(t) > 140:
        erros.append(f"{onde}: balao com {len(t)} caracteres (max 140)")
    for frase in re.split(r"[.!?]+", t):
        if len(frase.split()) >= 25:
            avisos.append(f"{onde}: frase com {len(frase.split())} palavras")


def checar_entrada(did, onde, e, nomes, ids):
    linhas = e.get("linhas", [])
    for i, ln in enumerate(linhas):
        o = f"{onde}.linhas[{i}]"
        quem = ln.get("quem", "")
        if quem not in nomes:
            erros.append(f"{o}: 'quem' fora do elenco: {quem!r}")
        checar_texto(o, ln.get("texto", ""), quem)
        if "se" in ln:
            checar_cond(o, ln["se"])
    esc = e.get("escolhas", [])
    if esc:
        if len(esc) > 6:
            erros.append(f"{onde}: {len(esc)} escolhas no total (as condicionais contam)")
        visiveis_sempre = [x for x in esc if "se" not in x]
        if not visiveis_sempre:
            erros.append(f"{onde}: nenhuma escolha sem condicao (a de origem nao pode ser a unica saida)")
        if len(visiveis_sempre) > 4:
            erros.append(f"{onde}: mais de 4 escolhas sempre visiveis")
        seguidos = 0
        for ln in reversed(linhas):
            if ln.get("se"):
                continue
            seguidos += 1
        if seguidos > 3 and did.split("@")[0] not in CANON:
            avisos.append(f"{onde}: {seguidos} baloes antes da escolha (guia: ate 3)")
        for j, x in enumerate(esc):
            o = f"{onde}.escolhas[{j}]"
            if not x.get("id"):
                erros.append(f"{o}: escolha sem id")
            checar_texto(o, x.get("texto", ""), None, opcao=True)
            if "se" in x:
                checar_cond(o, x["se"])
            if x.get("segue") and x["segue"] not in ids:
                erros.append(f"{o}: segue para dialogo inexistente {x['segue']!r}")
    if "se" in e:
        checar_cond(onde, e["se"])


def main():
    arquivos = sys.argv[1:] or ([os.path.join(ROOT, "data", "dialogos.json")] + sorted(glob.glob(os.path.join(ROOT, "data", "dialogos", "*.json"))))
    db = {}
    todos = [os.path.join(ROOT, "data", "dialogos.json")] + sorted(glob.glob(os.path.join(ROOT, "data", "dialogos", "*.json")))
    for a in todos:
        try:
            d = json.load(open(a, encoding="utf-8"))
        except Exception as ex:  # noqa: BLE001
            erros.append(f"{a}: JSON invalido: {ex}")
            continue
        for k, v in d.items():
            if not k.startswith("_"):
                db[k] = v
    nomes = elenco()
    ids = set(db)
    checar_variantes_de_classe(db)
    for a in arquivos:
        try:
            d = json.load(open(a, encoding="utf-8"))
        except Exception:
            continue
        for did, e in d.items():
            if did.startswith("_"):
                continue
            onde = f"{os.path.basename(a)}:{did}"
            antes = len(erros)
            checar_entrada(did, onde, e, nomes, ids)
            if did in CANON and os.path.basename(a) == "dialogos.json":
                # texto canon da demo: o guia cede ao canon (vira aviso)
                avisos.extend("canon: " + x for x in erros[antes:])
                del erros[antes:]
            for k, var in enumerate(e.get("variantes", [])):
                checar_entrada(did, f"{onde}.variantes[{k}]", var, nomes, ids)
            if not e.get("linhas") and not e.get("variantes"):
                erros.append(f"{onde}: dialogo vazio")
    # dialogos que as quests e os mapas pedem
    pedidos = set()
    for q in glob.glob(os.path.join(ROOT, "data", "missoes", "*.json")) + glob.glob(os.path.join(ROOT, "data", "mapas", "*.json")):
        txt = open(q, encoding="utf-8").read()
        pedidos |= set(re.findall(r'"(?:dialogo|fala)"\s*:\s*"([a-z0-9_]+)"', txt))
        pedidos |= set(re.findall(r'"acao"\s*:\s*"dialogo"\s*,\s*"id"\s*:\s*"([a-z0-9_]+)"', txt))
        for m in re.findall(r'"dialogos"\s*:\s*\{([^}]*)\}', txt):
            pedidos |= set(re.findall(r':\s*"([a-z0-9_]+)"', m))
    faltando = sorted(p for p in pedidos if p not in ids)
    for f in faltando:
        avisos.append(f"dialogo pedido e inexistente: {f}")
    for a in avisos:
        print("aviso:", a)
    for e in erros:
        print("ERRO:", e)
    print(f"{len(db)} dialogos, {len(erros)} erros, {len(avisos)} avisos")
    sys.exit(1 if erros else 0)


if __name__ == "__main__":
    main()
