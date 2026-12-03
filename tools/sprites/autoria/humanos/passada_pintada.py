"""Passada de seis tempos das escolas pintadas. Coordenadas na célula de 128 px.

As mangas, mãos, calças e botas vêm da pintura do próprio figurino. A metade
oculta do perfil tem uma manga e uma bota, cada qual presa à sua articulação.
O mesmo deslocamento que arrasta a palma também arrasta o objeto empunhado.
"""
from functools import lru_cache
from math import cos, radians, sin
from statistics import median

from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageOps

import herois_inteiros as h

# Contato anterior, apoio médio, saída, contato oposto, passagem e novo impulso.
PASSO = (1.0, .48, -.42, -1.0, -.48, .42)
BALANCO = (.90, .57, -.41, -.90, -.57, .41)
IMPULSO = (0., 0., .4, 1.9, 5.2, 3.1)
# O perfil revela o arco que em S/N se lê pelo escorço. No fim do apoio a
# biqueira ainda desce, enquanto o calcanhar sobe e o joelho vai à frente.
IMPULSO_PERFIL = (0., 0., 1.1, 5.6, 11.2, 7.8)
INCLINACAO_BOTA = (-12., -3., 10., 31., 27., 4.)
PELVE = (-.5, 1.1, -.9, -.5, 1.1, -.9)
# A cabeça segue o peso com um pequeno atraso, e a barra da roupa não salta com os dedos.
NUCA = (-.85, .45, -.40, -.85, .45, -.40)
LARGURA_MANGA = {'espadachim': 1.03, 'arqueiro': .96, 'mago': 1.00, 'acolito': 1.08}
BARRA = {'espadachim': .665, 'arqueiro': .665, 'mago': .735, 'acolito': .815}


def mistura(a, b, t):
    return a + (b-a)*t


def amostra(marcas, y):
    for (a, u), (b, v) in zip(marcas, marcas[1:]):
        if y <= b:
            t = max(0., min(1., (y-a)/max(.01, b-a)))
            return mistura(u[0], v[0], t), mistura(u[1], v[1], t)
    return marcas[-1][1]


def fileira(alpha, y):
    return [x for x in range(128) if alpha.getpixel((x, round(y))) > 96]


def palmas_base(classe, vista, cabelo, roupa, im, caixa):
    from empunhaduras import ACADEMIA, TRILHA, VISTAS
    from instrumentos_do_gabinete_e_da_matriz import matriz_de_pontos
    q = VISTAS.index(vista)
    if classe == 'espadachim':
        return ACADEMIA[2*cabelo+roupa][q]
    if classe == 'arqueiro':
        esquerda = TRILHA[2*cabelo+roupa][q]
        xs = fileira(im.getchannel('A'), esquerda[1])
        oposta = xs[-1]-2 if vista in ('NE','N') else xs[0]+2
        if vista == 'L':
            # Só a manga próxima é visível no repouso de perfil.
            return esquerda, (esquerda[0]+2, esquerda[1]-1)
        return (oposta, esquerda[1]), esquerda
    return matriz_de_pontos(classe, vista, caixa, 'livre')


def desenhar_manga(classe, vista, palma, caixa, centro):
    x, y, largura, altura = caixa
    px, py = palma
    interno = 1 if px < centro else -1
    if vista == 'L':
        interno = 1
    sy = y + altura*(.389 if classe == 'espadachim' else .37)
    sx = px + interno*(.8 if vista == 'L' else 3.7)
    ey = mistura(sy, py, .56)
    ex = mistura(sx, px, .62) - (.9 if vista in ('L','SE') else .55*interno)
    esp = LARGURA_MANGA[classe]
    medidas = [(sy-2., (sx,2.25)), (sy+1., (sx,4.55)),
               (sy+4., (sx,5.15)), (ey, (ex,4.5)), (py-4., (px,4.15)),
               (py+1., (px,3.8)), (py+3.65, (px,2.9)), (py+4.8, (px,1.45))]
    mascara = Image.new('L', h.ESPACO)
    pincel = ImageDraw.Draw(mascara)
    for linha in range(round(sy-2), round(py+5)):
        cx, raio = amostra(medidas, linha)
        raio *= esp
        pincel.line((round(cx-raio),linha,round(cx+raio),linha),fill=255)
    return mascara, (sx,sy), (ex,ey), (px,py)


def recortar(im, mascara):
    parte = im.copy()
    parte.putalpha(ImageChops.multiply(im.getchannel('A'), mascara))
    return parte


def costurar(corpo, original, mascaras, caixa, centro, perfil):
    """Pinta o tecido que a mão parada cobria usando a trama vizinha da veste."""
    todos = mascaras[0] if len(mascaras) == 1 else ImageChops.lighter(*mascaras)
    src, mask, dst = original.load(), todos.load(), corpo.load()
    x0,y0,w,h0 = caixa
    for y in range(round(y0+h0*.32), round(y0+h0*.71)):
        if perfil:
            # Costas e peito formam o contorno por trás da manga próxima.
            largura = mistura(5.6,7.7,min(1.,max(0.,(y-y0-h0*.37)/17.)))
            lo, hi = round(centro-largura), round(centro+largura)
        else:
            linha = [x for x in range(x0,x0+w) if src[x,y][3]>96 and not mask[x,y]]
            if not linha:
                continue
            lo, hi = min(linha)-1, max(linha)+1
        for x in range(max(0,lo), min(128,hi+1)):
            if not mask[x,y] or src[x,y][3] < 28:
                continue
            dentro = 1 if x < centro else -1
            achar = [i for i in range(1,21)
                     if 0<=x+dentro*i<128 and not mask[x+dentro*i,y] and src[x+dentro*i,y][3]>128]
            if not achar and perfil:
                dentro = -dentro
                achar = [i for i in range(1,21)
                         if 0<=x+dentro*i<128 and not mask[x+dentro*i,y] and src[x+dentro*i,y][3]>128]
            if achar:
                cor = src[x+dentro*achar[0],y]
                # O lado que sai de baixo do braço permanece na sombra do tronco.
                dst[x,y] = tuple(round(c*.91) for c in cor[:3])+(cor[3],)


@lru_cache(80)
def separar(classe, vista, cabelo, roupa):
    im, caixa = h.base(classe,vista,cabelo,roupa,'livre')
    x,y,w,altura = caixa
    cintura = fileira(im.getchannel('A'),y+altura*.57)
    centro = sum(cintura)/len(cintura)
    direita, esquerda = palmas_base(classe,vista,cabelo,roupa,im,caixa)
    mangas = [desenhar_manga(classe,vista,p,caixa,centro) for p in (direita,esquerda)]
    perfil = vista == 'L'
    cortes = [mangas[0][0]] if perfil else [mangas[0][0], mangas[1][0]]
    bracos = [recortar(im, m[0]) for m in mangas]
    if perfil:
        # O braço distante aparece quando passa à frente da silhueta.
        bracos[1] = ImageEnhance.Brightness(bracos[0]).enhance(.80)
        mangas[1] = mangas[0]
    tronco = im.copy()
    mascarado = cortes[0] if perfil else ImageChops.lighter(*cortes)
    tronco.putalpha(ImageChops.subtract(im.getchannel('A'), mascarado))
    costurar(tronco, im, cortes, caixa, centro, perfil)

    # A linha de abertura da calça acompanha o intervalo pintado entre as solas.
    alpha = im.getchannel('A')
    j = round(y+altura*BARRA[classe])
    botas = fileira(alpha, h.SOLA-4)
    centro_pes = (botas[0]+botas[-1])*.5
    if perfil:
        perna = im.copy()
        ImageDraw.Draw(perna).rectangle((0,0,127,j-1), fill=0)
        # A ponta da outra bota às vezes aparece atrás no original. Conserva só o
        # volume de uma canela/bota, sem replicar uma segunda sola na mesma camada.
        for py in range(j, h.SOLA+1):
            xs = fileira(alpha,py)
            if not xs:
                continue
            t = min(1.,max(0.,(py-(h.SOLA-8))/6.))
            largura = round(mistura(11.5,14.0,t))
            inicio = max(xs[0],min(xs[-1]-largura+1, round(centro_pes-largura*.5+1)))
            ImageDraw.Draw(perna).line((0,py,inicio-1,py), fill=0)
            ImageDraw.Draw(perna).line((inicio+largura,py,127,py), fill=0)
        pernas = [perna, ImageEnhance.Brightness(perna).enhance(.77)]
    else:
        def vale(k):
            return sum(alpha.getpixel((k,py)) for py in range(h.SOLA-8,h.SOLA-2)) + abs(k-centro_pes)*4
        k = min(range(round(centro_pes)-6, round(centro_pes)+7),key=vale)
        corte=Image.new('L',h.ESPACO)
        for py in range(j,128):
            f = min(1., max(0., (h.SOLA-py)/(h.SOLA-j)))
            meio = round(mistura(k,centro,f))
            # Na casaca da segunda cor, o vinco escuro da canela distante entra
            # na fenda entre as botas. Ele pertence à perna que o veste.
            if (classe,vista,cabelo,roupa)==('espadachim','SE',0,1) and 90<=py<=95:
                meio=62
            ImageDraw.Draw(corte).line((0,py,meio,py),fill=255)
        a = recortar(im,corte)
        b = recortar(im,ImageOps.invert(corte))
        ImageDraw.Draw(b).rectangle((0,0,127,j-1),fill=0)
        pernas = [b,a] if vista in ('NE','N') else [a,b]
    ImageDraw.Draw(tronco).rectangle((0,j+3,127,127),fill=0)
    pes=[]
    for perna in pernas:
        alfa=perna.getchannel('A')
        usados=[(u,v) for v in range(h.SOLA-6,h.SOLA) for u in range(128) if alfa.getpixel((u,v))>128]
        fundo=max(v for _,v in usados)
        pes.append((median(u for u,v in usados if v>=fundo-2),fundo))
    return tronco, bracos, pernas, mangas, pes, caixa, j


def curso_braco(vista, indice, ciclo, ombro, cotovelo, palma):
    dx,dy = h.ORIENTACAO[vista]
    fase=(ciclo+3*indice)%6
    sinal = 1 if indice==0 else -1
    onda = -BALANCO[fase]
    # Quando a mão vem para a câmera, o cotovelo dobra e o punho encurta. Visto
    # por trás, a mesma fase alonga o braço. Um braço sempre contrapõe a outra perna.
    ys = mistura(PELVE[ciclo],NUCA[ciclo],.6)
    abre = (-1 if vista in ('S','SE') else 1)*sinal
    sobe_punho = dx*(5.0*max(0.,onda) + 2.2*max(0.,-onda))
    punho = (dx*onda*16.2+abs(dy)*abre*(.7+.85*max(0.,onda)),
             ys-dy*onda*4.3 - 1.45*max(0.,onda) - sobe_punho)
    cot = (dx*(onda*8.8-1.5)+abs(dy)*abre*.9, ys-dy*onda*1.55-dx*abs(onda)*2.2)
    om = (-dx*1.0*onda+abs(dy)*abre*.35,ys)
    return [(ombro[1],om),(cotovelo[1],cot),(palma[1],punho)]


def curso_perna(vista, indice, ciclo, j, sola):
    dx,dy = h.ORIENTACAO[vista]
    fase=(ciclo+3*indice)%6
    onda=PASSO[fase]
    apoio=mistura(IMPULSO[fase],IMPULSO_PERFIL[fase],dx)
    if not dx:
        joelho=(0.,PELVE[ciclo]+dy*onda*1.6-apoio*.60)
        pe=(0.,dy*onda*4.9-apoio)
        return [(j,(0.,PELVE[ciclo])),((j+sola[1])*.5,joelho),(sola[1],pe)]

    # A articulação continua por baixo da túnica comprida. Só a parte que a
    # bainha deixa à vista aparece no composto. A bota mantém o próprio volume.
    quadril=min(j,sola[1]-29)
    joelho=(dx*(onda*8.1+2.5+apoio*.58),PELVE[ciclo]+dy*onda*1.6-apoio*.76)
    pe=(dx*onda*16.4,dy*onda*4.9-apoio)
    return [(quadril,(0.,PELVE[ciclo])),(mistura(quadril,sola[1],.49),joelho),
            (sola[1]-6.0,pe),(sola[1],pe)]


def inclinar_bota(im, pe, vista, fase):
    dx,_=h.ORIENTACAO[vista]
    if not dx:
        return im
    xpe,ype=pe
    # Uma rotação local conserva os pixels da sola ao levantar o calcanhar.
    # O tornozelo e o joelho continuam unidos ao resto da mesma panturrilha.
    eixo_y=ype-5.2
    angulo=radians(INCLINACAO_BOTA[fase]*dx)
    def inversa(x,y):
        t=h.rampa(eixo_y-7.,eixo_y+1.,y)
        a=angulo*t
        u,v=x-xpe,y-eixo_y
        return (xpe+cos(a)*u+sin(a)*v, eixo_y-sin(a)*u+cos(a)*v)
    bb=h.box_art(im)
    x0,y0=max(0,bb[0]-7),max(0,bb[1]-7)
    x1,y1=min(128,bb[2]+7),min(128,bb[3]+7)
    xs=list(range(x0,x1,3))+[x1]
    ys=list(range(y0,y1,3))+[y1]
    pontos={(x,y):inversa(x,y) for y in ys for x in xs}
    malha=[]
    for a,b in zip(ys,ys[1:]):
        for x,z in zip(xs,xs[1:]):
            malha.append(((x,a,z,b),pontos[x,a]+pontos[x,b]+pontos[z,b]+pontos[z,a]))
    return im.transform(h.ESPACO, Image.Transform.MESH,malha,h.R.BICUBIC)


def deformar(im, marcas):
    # Para cada faixa, invertemos a translação das duas fileiras de origem.
    # Isso mantém pintados o cotovelo e o joelho ao mudar sua flexão.
    origem=[0.]+[p for p,_ in marcas]+[128.]
    desloc=[marcas[0][1]]+[v for _,v in marcas]+[marcas[-1][1]]
    destino=[y+d[1] for y,d in zip(origem,desloc)]
    linhas=sorted(set([0,128]+[min(127,max(1,round(y))) for y in destino]))
    malha=[]
    for a,b in zip(linhas,linhas[1:]):
        def inversa(y):
            for k in range(len(destino)-1):
                if y<=destino[k+1]:
                    t=(y-destino[k])/max(.01,destino[k+1]-destino[k])
                    return mistura(desloc[k][0],desloc[k+1][0],t),mistura(origem[k],origem[k+1],t)
            return desloc[-1][0], y-desloc[-1][1]
        xa,ya=inversa(a); xb,yb=inversa(b)
        malha.append(((0,a,128,b),(-xa,ya,-xb,yb,128-xb,yb,128-xa,ya)))
    return im.transform(h.ESPACO, Image.Transform.MESH,malha, h.R.BICUBIC)


@lru_cache(4*8*6*4)
def quadro(classe,vista,i,cabelo,roupa):
    tronco, bracos, pernas, mangas, pes, caixa,j=separar(classe,vista,cabelo,roupa)
    x,y,w,altura=caixa
    movimento_tronco=[(y+altura*.30,(0.,NUCA[i])),(j,(0.,PELVE[i]))]
    peito=deformar(tronco,movimento_tronco)
    membros=[];pontos={}
    sola_pintada=0
    for indice,lado in enumerate(('direita','esquerda')):
        mascara, ombro,cotovelo,palma=mangas[indice]
        caminho=curso_braco(vista,indice,i,ombro,cotovelo,palma)
        mao=deformar(bracos[indice],caminho)
        pe=pes[indice]
        trajeto=curso_perna(vista,indice,i,j,pe)
        perna=deformar(pernas[indice],trajeto)
        dx,dy=trajeto[-1][1]
        pe_projetado=(pe[0]+dx,pe[1]+dy)
        perna=inclinar_bota(perna,pe_projetado,vista,(i+3*indice)%6)
        base_pe=h.box_art(perna)[3]
        sola_pintada=max(sola_pintada,base_pe)
        dx,dy=caminho[-1][1]
        pontos['mao_'+lado]=(palma[0]+dx,palma[1]+dy)
        if vista in ('S','N'):
            sola=pe_projetado
        else:
            alfa=perna.getchannel('A')
            xs=fileira(alfa,base_pe-2)
            sola=(median(xs) if xs else pe_projetado[0],base_pe-2)
        pontos['sola_'+('dir' if indice==0 else 'esq')]=sola
        membros.append((mao,perna))
    # Nas vistas oblíquas, o braço anatômico próximo é o direito. Na vista
    # frontal, ambos passam por cima do flanco, como na matriz pintada.
    mao_d,perna_d=membros[0]; mao_e,perna_e=membros[1]
    proxima_direita=PASSO[i]>=0 if vista in ('S','N') else True
    tras,frente=(perna_e,perna_d) if proxima_direita else (perna_d,perna_e)
    peito.alpha_composite(mao_d)
    if vista in ('S','N'):
        peito.alpha_composite(mao_e)
    else:
        mao_e.alpha_composite(peito)
        peito=mao_e
    pontos['deslocamento_cabeca']=(0.,NUCA[i])
    pontos['deslocamento_cintura']=(0.,PELVE[i])
    dy=h.SOLA-sola_pintada
    planos=[h.vazia(),tras,frente,peito,h.vazia()]
    return planos,pontos,dy


def marcas(classe,d,i,cabelo,roupa):
    _,pontos,desloc_y=quadro(classe,h.VISTAS[d],i,cabelo,roupa)
    valores={}
    for k,(x,y) in pontos.items():
        if k.startswith('deslocamento'):
            valores[k]=(round(x),round(y+desloc_y))
        else:
            valores[k]=(round(127-x if d in (3,4,5) else x),round(y+desloc_y))
    return valores


def camadas(classe,d,i,equipado,cabelo,roupa):
    vista=h.VISTAS[d]
    banco,pontos,dy=quadro(classe,vista,i,cabelo,roupa)
    planos=list(banco)
    if equipado and classe in ('espadachim','arqueiro'):
        from empunhaduras import ACADEMIA, TRILHA, VISTAS, arco, broquel, sabre
        original,_=h.base(classe,vista,cabelo,roupa,'livre')
        q=VISTAS.index(vista); variante=2*cabelo+roupa
        if classe=='espadachim':
            p,b=ACADEMIA[variante][q]
            planos[4]=sabre(pontos['mao_direita'],vista,original.getpixel(p)[:3])
            escudo=broquel(pontos['mao_esquerda'],vista)
            if vista in ('SE','L','NE'):
                planos[0]=escudo
            else:
                escudo.alpha_composite(planos[4]);planos[4]=escudo
        else:
            p=TRILHA[variante][q]
            mao=pontos['mao_direita' if vista=='L' else 'mao_esquerda']
            planos[4]=arco(mao,vista,original.getpixel(p)[:3])
    if dy:
        planos=[h.transladar(p,0,dy) for p in planos]
    planos=[h.limpar(p.copy()) for p in planos]
    return [ImageOps.mirror(p) for p in planos] if d in (3,4,5) else planos
