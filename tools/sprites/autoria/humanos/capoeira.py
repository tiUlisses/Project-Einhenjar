"""Desenho de animação do Capoeirista. Eixos anatômicos: direita, frente e altura.

Cada pose descreve duas pernas e dois braços independentes. O punho, os dedos e
a navalha compartilham a mesma junta. O ponto de vista só muda a projeção e a
oclusão; a mão portadora continua sendo a direita.
"""
from functools import lru_cache
from math import cos, pi, sin
from pathlib import Path
import json
from PIL import Image, ImageDraw, ImageOps
from animar import Art, Limb, VECTORS, STATES, mid
from herois_inteiros import base, box_art, juntar, limpar, transladar, vazia, VISTAS

GINGA = ('ginga_avancar', 'ginga_recuar', 'ginga_esquerda', 'ginga_direita')
FOLHAS = Path(__file__).resolve().parents[4] / 'assets' / 'visuais'
PELE = ('#4d302b', '#75442e', '#a4623b', '#cc8852')
PANOS = (('#725447','#a48871','#d4b49a','#f4d8b5'),
         ('#243c51','#345670','#497387','#7898a0'))
CALCA = (('#2f2935','#3e3642','#514955','#70666b'),
         ('#2b2831','#393641','#494752','#68626b'))
FAIXA = (('#1c3836','#29544a','#477466','#799383'),
         ('#4e3830','#7b4b35','#ae6a42','#c18d60'))
LENCO = ('#65432e','#96632d','#c68d37','#e9b55c')
R = Image.Resampling
# O pescoço é o único ponto de encaixe do retrato de corpo inteiro.
PESCOCO = {'S':(.50,.267),'SE':(.54,.264),'L':(.55,.267),'NE':(.48,.262),'N':(.50,.262)}

def pos(x,y,z):
    return (x,y,z)

def projetor(d):
    fx,fy = VECTORS[d]
    # A direita anatômica de quem olha para a câmera aparece à esquerda da tela.
    def p(q):
        r,f,z=q
        return 64-r*fy+f*fx, 107+(r*fx+f*fy)*.36-z*.95
    def profundidade(q):
        return q[0]*fx+q[1]*fy
    return p, profundidade

@lru_cache(32)
def cabeca(d,cabelo,roupa):
    v=VISTAS[d]
    im, (x,y,w,h) = base('capoeirista',v,cabelo,roupa,'livre')
    ux,uy=PESCOCO[v]
    nx,ny=round(x+w*ux),round(y+h*uy)
    # O recorte termina no pescoço, acima das mangas e dos braços da pintura.
    img=im.crop((x,y,x+w,ny+1))
    ax=nx-x
    if d in (3,4,5):
        img=ImageOps.mirror(img)
        ax=img.width-1-ax
    return img,(ax,ny-y)

def estrutura(estado,i,armado):
    anda=estado=='andar'
    guarda=estado=='guarda' or estado in GINGA
    acao=estado=='acao'
    fase=2*pi*i/(4 if estado=='guarda' else 6)
    passo=cos(fase)
    balanco=cos(fase) if guarda else 0.
    # A cintura desloca o peso para a perna adiantada e baixa no meio da troca.
    if guarda:
        alt=26.8+2.6*abs(balanco)
        cx=4.8*balanco
        frente=1.8
    elif anda:
        alt=38.2-.9*cos(fase*2)
        cx=.65*passo
        frente=1.2
    elif acao:
        alt=(33.,29.,35.,33.,32.)[i]
        cx=(-1.,-4.,4.,3.,0.)[i]
        frente=(2.,1.,5.8,4.,2.)[i]
    else:
        alt=38.5+(0,.45,.85,.25)[i%4]
        cx=0.;frente=0.
        if estado=='dano':
            alt=(37.,34.,36.)[i]; frente=(-2.,-8.,-3.)[i]
    hip=pos(cx,0,alt)
    tronco=pos(cx+3.2*balanco if guarda else cx*.70,
               frente+2.4+2.15*balanco if guarda else frente,alt+21.9)
    pescoco=pos(tronco[0],tronco[1],tronco[2]+5.1)
    pernas={};bracos={}
    for lado in (-1,1):
        f=passo*lado
        # Contato, amortecimento, passagem e impulso alternados por meio ciclo.
        k=(i+(0 if lado==1 else 3))%6
        pe_r=lado*6.9; pe_f=lado*2.; eleva=0.
        if anda:
            pe_f=(13.,5.,-6.,-13.,-5.,6.)[k]
            eleva=(0.,0.,0.,1.2,6.2,5.)[k]
        elif guarda:
            # Base triangular: a perna adiantada abre e a posterior recolhe.
            pe_r=lado*(13.5+max(0.,f)*3.8)
            pe_f=f*14.2
            eleva=(1.-abs(f))*2.8 if lado* sin(fase)>0 else 0.
            if estado in GINGA:
                desloc={'ginga_avancar':(0,7.),'ginga_recuar':(0,-7.),
                        'ginga_esquerda':(-8.,0),'ginga_direita':(8.,0)}[estado]
                pe_r+=desloc[0]*f
                pe_f+=desloc[1]*f
                eleva+=(0.,0.,0.,.8,2.3,1.2)[k]
        elif acao:
            pe_r=lado*(11.,12.,11.,12.,10.)[i]
            pe_f=lado*(-7.,-8.,13.,10.,-6.)[i]
        pe=pos(pe_r,pe_f,3.1+eleva)
        root=pos(cx+lado*5.,0,alt+1.1)
        joelho=pos(cx*.38+pe_r*.70,pe_f*.62+3.7+(4. if guarda or acao else 0.)+eleva*.42,
                   18.+eleva*.84-(3.2 if guarda or acao else 0.))
        if acao and not armado and lado==1:
            joelho,pe=((pos(cx+8,9,19),pos(10,7,3.1)),
                       (pos(cx+10,14,32),pos(11,6,18)),
                       (pos(cx+10,22,38),pos(cx+12,42,47)),
                       (pos(cx+10,18,36),pos(cx+12,32,39)),
                       (pos(cx+8,8,24),pos(10,5,9)))[i]
        pernas[lado]=(root,joelho,pe)
        ombro=pos(tronco[0]+lado*9.1,tronco[1]+(lado*balanco*1.5),tronco[2]-.7)
        if anda:
            cot=pos(tronco[0]+lado*10.1,frente-6.8*f,tronco[2]-11.6)
            pun=pos(tronco[0]+lado*10.4,frente+1.8-12.2*f,tronco[2]-22.7+max(0,-f)*3.6)
        elif guarda or acao:
            troca=lado*(balanco if guarda else (-.7,-1.,1.,.65,0.)[i])
            # A mão protetora cruza a linha do ombro, a outra abre o cotovelo atrás.
            cot=pos(tronco[0]+lado*(13.8-troca*1.8),frente+.3+7.1*troca,tronco[2]-12.5+1.6*troca)
            pun=pos(tronco[0]+lado*(12.-6.4*troca),frente+4.3+10.8*troca+lado*.85,tronco[2]-1.6+6.4*troca+lado*1.1)
            if acao and armado and lado==1:
                alcance=(10.,7.,32.,25.,10.)[i]
                cot=pos(tronco[0]+lado*9.,frente+alcance*.40,tronco[2]-4.6)
                pun=pos(tronco[0]+lado*7.,frente+alcance,tronco[2]+(0.,2.,3.,0.,-4.)[i])
        else:
            cot=pos(tronco[0]+lado*11.,frente+.8,tronco[2]-11.7)
            pun=pos(tronco[0]+lado*11.4,frente+2.,tronco[2]-24.)
            if estado=='dano':
                cot=pos(tronco[0]+lado*13.,frente+3.,tronco[2]-8.)
                pun=pos(tronco[0]+lado*8.,frente+9.+2*i,tronco[2]+1.)
        bracos[lado]=(ombro,cot,pun)
    return hip,tronco,pescoco,pernas,bracos

def panturrilha(art,p,perna,pal,longe,d):
    raiz,j,pe=perna
    a,b,c=map(p,perna)
    # A canela e o pé ficam debaixo da bainha, e nunca debaixo de uma segunda cópia da calça.
    baixo=mid(b,c,.45)
    Limb(baixo,c).tube(art,[(0,2.6,2.7),(.32,2.6,2.8),(.67,1.8,2.1),(1.04,2.1,2.)],PELE,longe)
    r,f,z=pe
    fx,fy=VECTORS[d]
    ex,ey=c
    projetado=(fx*5.1,fy*1.65)
    frente=(ex+projetado[0],ey+2.0+projetado[1])
    calcanhar=(ex-.60*projetado[0],ey+.7-.60*projetado[1])
    centro=mid(calcanhar,frente,.56)
    # O tornozelo, calcanhar e cinco dedos pertencem à mesma silhueta colorida.
    # De frente aparece a bola do pé; no perfil o arco abre sob o peito do pé.
    sinal=1 if fx>=0 else -1
    along=abs(fx)
    def contorno(points):
        return [(ex+sinal*u,ey+v) for u,v in points]
    cor=PELE[1] if longe else PELE[2]
    art.polygon(contorno([(-2.,-3.9),(1.9,-3.1),(2.1,-1.+fy*.5),
                  (2.4+along*3.4,.45+fy*1.4),(2.2+along*4.5,1.8+fy*1.4),
                  (1.7+along*4.35,2.7+fy*1.2),(-1.7,2.9),(-2.4,2.3),(-2.6,.6)]),
                cor,PELE[0],.85)
    art.line(contorno([(-1.6,-2.7),(-1.2,-.7),(-1.6,1.0)]),PELE[2] if longe else PELE[3],.9)
    art.line(contorno([(1.,.4),(2.+along*2.,1.05+fy*.7),(2.+along*3.1,1.5+fy*.7)]),PELE[2] if longe else PELE[3],.9)
    if fy>.35:
        for u in (.0,1.4):art.line(contorno([(u,2.1),(u-.25,2.9)]),PELE[1],.55)
    fim=mid(b,c,.51)
    Limb(b,fim).tube(art,[(0,4.4,4.5),(.18,5.3,5.9),(.41,5.5,5.7),(.73,4.1,4.2),(1,3.4,3.5)],pal,longe)
    Limb(b,fim).line(art,[(.79,3.6),(.86,1),(.82,-3.4)],pal[0],.8)
    Limb(b,fim).line(art,[(.89,3.1),(.95,-1.8)],pal[3] if not longe else pal[2],.7)
    Limb(a,b).tube(art,[(-.03,4.,4.),(.18,5.8,6.4),(.42,6.4,6.5),(.69,6.,5.7),(.93,4.3,4.55),(1.07,3.7,4.)],pal,longe)
    Limb(a,b).line(art,[(.2,3.85),(.43,3.4),(.66,1.0)],pal[2] if longe else pal[3],.9)
    Limb(a,b).line(art,[(.72,-3.7),(.79,-1.),(.83,-1.6)],pal[0],.75)
    return (ex+sinal*along*1.6,ey+max(2.9,2.7+fy*1.2))

@lru_cache(8)
def tecido_pintado(costas,roupa):
    # A trama e o sombreamento vêm da pintura aprovada. Só o painel sem mangas
    # entra na máscara, assim os braços nunca permanecem impressos no tórax.
    img,(x,y,w,h)=base('capoeirista','N' if costas else 'S',0,roupa,'livre')
    x0,y0=round(x+w*.265),round(y+h*.268)
    x1,y1=round(x+w*.739),round(y+h*.482)
    return img.crop((x0,y0,x1,y1))

def painel_roupa(d,roupa,p,hip,torso):
    from PIL import ImageChops
    fx,fy=VECTORS[d]
    sx,sy=p(torso); hx,hy=p(hip)
    larg=6.2+abs(fy)*4.4; base_l=5.8+abs(fy)*3.
    ref=tecido_pintado(fy<-.1,roupa)
    top=round(sy-1.4);bot=round(hy-1.)
    meio=round((sx+hx)*.5)
    w=round((larg+base_l)*.78)
    img=ref.resize((w,bot-top),R.BICUBIC)
    mask=Image.new('L',img.size); m=ImageDraw.Draw(mask)
    m.polygon([(w*.21,0),(w*.84,0),(w-1,3),(w*.88,w*.52),(w*.9,bot-top-1),(w*.12,bot-top-1),(w*.15,w*.56),(0,3)],fill=235)
    img.putalpha(ImageChops.multiply(mask,img.getchannel('A')))
    destino=vazia();destino.alpha_composite(img,(meio-w//2,top))
    return destino

def peito(art,p,hip,torso,d,roupa):
    cx,f,z=torso
    X,F,Z=hip
    pal=PANOS[roupa]; faixa=FAIXA[roupa]
    fx,fy=VECTORS[d]
    # Um contorno de três seções preserva a largura de peito também em perfil.
    sx,sy=p(torso);hx,hy=p(hip)
    larg=6.2+abs(fy)*4.4; base_l=5.8+abs(fy)*3.
    def forma(espec):
        return [(sx+(hx-sx)*v+u*(larg*(1-v)+base_l*v),sy+(hy-sy)*v) for u,v in espec]
    art.polygon(forma([(-.61,-.17),(-1.,.02),(-1.,.32),(-.82,.72),(-1.,.95),(-.6,1.07),(.8,1.03),(1.,.91),(.83,.59),(1.,.16),(.83,-.03),(.47,-.17)]),pal[2],pal[0],.95)
    art.polygon(forma([(.5,-.08),(.93,.04),(.91,.35),(.69,.57),(.87,.92),(.47,1.01),(.45,.85),(.16,.82),(.39,.62),(.58,.50),(.34,.33)]),pal[1])
    art.line(forma([(-.65,.12),(-.72,.34),(-.55,.51)]),pal[3],1.2)
    art.line(forma([(-.55,.73),(-.18,.83),(.07,.77)]),pal[1],.8)
    art.line(forma([(-.73,.81),(-.43,.91),(-.18,.93)]),pal[3],.85)
    if fy>=-.1:
        art.line(forma([(.04,.08),(.11,.31),(.09,.49),(.02,.7)]),pal[1],.75)
        for v in (.41,.59):
            art.oval(*forma([(.09,v)])[0],.55,.5,pal[0])
    art.polygon(forma([(-.91,.80),(-.28,.85),(.42,.83),(.88,.76),(.91,.99),(.22,1.07),(-.99,1.02)]),faixa[1],faixa[0],.85)
    art.line(forma([(-.81,.85),(-.29,.94),(.37,.90),(.78,.84)]),faixa[2],1.)
    # Cauda curta, presa ao nó. O lado acompanha o corpo ao girar.
    no=p((X-5.9,F+.2,Z+2.4))
    art.polygon([(no[0]-1.6,no[1]),(no[0]+2.1,no[1]),(no[0]+2.,no[1]+6.3),(no[0]+3.1,no[1]+9.2),(no[0]+.2,no[1]+8.6),(no[0]-1.9,no[1]+10.),(no[0]-2.2,no[1]+6.)],faixa[1],faixa[0])
    art.line([(no[0]-.7,no[1]+1),(no[0]-.4,no[1]+6.7)],faixa[2],.85)
    gola=p((cx,f,z+4.4))
    largura=4.8+1.1*abs(fy)
    x,y=gola
    art.polygon([(x-largura,y),(x-2.3,y+1),(x+largura,y-.2),(x+largura*.83,y+3.2),(x+.5+fx*1.75,y+(9.2 if fy>=0 else 4.0)),(x-largura*.66,y+3.6)],LENCO[2],LENCO[0],.8)
    art.line([(x-largura*.65,y+1.4),(x-.8,y+2.6),(x+largura*.53,y+1.2)],LENCO[3],1.)
    if fy>=0:art.line([(x+2,y+3.4),(x+fx,y+6.3)],LENCO[1],.9)

def manga_e_braco(art,p,lado,braco,roupa,longe,d,estado,armado):
    om,co,pun=braco
    a,b,c=map(p,braco); pal=PANOS[roupa]
    # Punho e antebraço são desenhados antes da manga dobrada.
    under=Limb(b,c)
    under.tube(art,[(0,2.7,2.9),(.22,3.1,2.9),(.48,2.6,2.7),(.78,1.8,1.8),(1,1.9,1.9)],PELE,longe)
    cima=Limb(a,b)
    cima.tube(art,[(-.11,2.8,2.9),(.04,3.7,4.1),(.23,4.3,4.6),(.46,4.1,4.4),(.7,3.7,3.8),(.86,3.1,3.2)],pal,longe)
    cima.line(art,[(.29,3.1),(.4,1.),(.48,1.8)],pal[1],.8)
    cima.line(art,[(.65,3.35),(.68,.6),(.64,-3.25)],pal[0],.85)
    cima.line(art,[(.72,3.2),(.75,.8),(.72,-2.8)],pal[3] if not longe else pal[2],.9)
    fx,fy=VECTORS[d]
    palma=(c[0],c[1]+.7)
    art.oval(*palma,2.2,2.4,PELE[1] if longe else PELE[2],PELE[0])
    if armado and lado==1:
        luta=estado=='acao' or estado=='guarda' or estado in GINGA
        # Desenho de um único objeto: a espiga começa dentro da palma e o polegar
        # cobre o cabo depois da lâmina. A altura deixa o fio legível de perfil e de face.
        r,f,z=pun
        extremo=p((r+2.,f+(12.3 if luta else 5.2),z+(4.9 if luta else -8.4)))
        vetor=(extremo[0]-palma[0],extremo[1]-palma[1])
        comprimento=max(1.,(vetor[0]**2+vetor[1]**2)**.5)
        ux,uy=vetor[0]/comprimento,vetor[1]/comprimento
        # No eixo da câmera, a lâmina está em escorço mas ainda sai adiante da mão.
        if comprimento<6.8:
            vetor=(ux*6.8,uy*6.8); extremo=(palma[0]+vetor[0],palma[1]+vetor[1])
        pivot=(palma[0]+ux*2.2,palma[1]+uy*2.2)
        cabo=(palma[0]-ux*2.0,palma[1]-uy*2.0)
        art.line([cabo,pivot],'#412e29',2.9)
        art.line([cabo,pivot],'#96734c',1.1)
        fio=Limb(pivot,extremo)
        fio.patch(art,[(0,-.75),(.36,-.92),(.86,-.65),(1.,-.25),(.80,1.2),(.36,1.45),(0,.7)],'#bdc8c4','#46545a')
        fio.line(art,[(.17,.55),(.57,.9),(.82,.63)],'#f4ead4',.9)
        art.oval(*pivot,.64,.63,'#d5b57b')
        art.line([(palma[0]-uy*1.15,palma[1]+ux*1.15),palma,(palma[0]+ux*1.0,palma[1]+uy*1.0)],PELE[3],1.5)
    else:
        art.line([(c[0]-.7,c[1]+.1),(c[0]-.5,c[1]+1.8)],PELE[2] if longe else PELE[3],1.)
    return palma

def _artes(d,estado,i,equipado,cabelo,roupa):
    hip,torso,pescoco,pernas,bracos=estrutura(estado,i,equipado)
    p,depth=projetor(d)
    tronco=Art();peito(tronco,p,hip,torso,d,roupa)
    olhar,origem=cabeca(d,cabelo,roupa)
    cx,cy=p(pescoco)
    px=round(cx-origem[0]);py=round(cy-origem[1])
    cab=vazia();cab.alpha_composite(olhar,(px,py))
    inclinacao=0.
    if estado=='guarda' or estado in GINGA:
        # Nariz, nuca e queixo acompanham juntos a inclinação do peito.
        ciclo=cos(2*pi*i/(4 if estado=='guarda' else 6))
        fx,fy=VECTORS[d]
        inclinacao=(fy*4.-fx*2.)*ciclo
        cab=cab.rotate(inclinacao,R.BICUBIC,center=(cx,cy))
    corpo=tronco.finish();corpo.alpha_composite(painel_roupa(d,roupa,p,hip,torso));corpo.alpha_composite(cab)
    pernas_desenhadas=[];bracos_desenhados=[];solas={};palmas={}
    for lado in (-1,1):
        perna=pernas[lado]
        dist=depth(mid(perna[0],perna[2],.63))
        linha=Art();solas[lado]=panturrilha(linha,p,perna,CALCA[roupa],dist < -1,d)
        pernas_desenhadas.append((dist,linha.finish()))
    for lado in (-1,1):
        enc=bracos[lado]
        # O braço distante pode cruzar na frente, caso sua palma avance além do peito.
        # Camadas por membro preservam mangas/oclusão nas costas e no perfil.
        dist=depth(mid(enc[0],enc[2],.47))-depth(torso)
        art=Art();palmas[lado]=manga_e_braco(art,p,lado,enc,roupa,dist<-.7,d,estado,equipado)
        bracos_desenhados.append((dist,art.finish()))
    costas,frente=vazia(),vazia()
    for distancia,im in sorted(bracos_desenhados,key=lambda item:item[0]):
        (costas if distancia<-.25 else frente).alpha_composite(im)
    pernas_desenhadas.sort(key=lambda item:item[0])
    planos=[pernas_desenhadas[0][1],pernas_desenhadas[1][1],costas,corpo,frente]
    figura=juntar(planos);bb=box_art(figura)
    dy=107-bb[3]
    planos=[limpar(transladar(im,0,dy) if dy else im) for im in planos]
    gl=p((torso[0],torso[1],torso[2]+3.7)); pelvis=p(hip)
    a,b=sorted(solas.values())
    topo=olhar.getbbox()
    marcas={'cabeca':(px+(topo[0]+topo[2])*.5,py+topo[1]),
            'rosto':(cx+VECTORS[d][0]*1.7,py+(olhar.height-1)*.63),
            'pescoco':(cx,cy),'gola':gl,'costas':p(torso),
            'cintura':(pelvis[0],pelvis[1]-2.5),'quadril':pelvis,
            'sola_esq':a,'sola_dir':b,'mao_direita':palmas[1],'mao_esquerda':palmas[-1],
            'chapelaria':(cx+VECTORS[d][0]*.8,py+topo[1]+5.3)}
    if inclinacao:
        rad=inclinacao*pi/180.
        for chave in ('cabeca','rosto','chapelaria'):
            mx,my=marcas[chave]
            dx,altura=mx-cx,my-cy
            marcas[chave]=(cx+dx*cos(rad)+altura*sin(rad),cy-dx*sin(rad)+altura*cos(rad))
    return planos, {nome:(round(x),round(y+dy)) for nome,(x,y) in marcas.items()}

def usa_articulacao(estado,i,armado):
    if estado=='acao' and not armado and i in (2,3):
        return False  # o giro do chute tem dois desenhos integrais de extensão
    return estado in ('andar','guarda','acao','repouso','dano','queda') or estado in GINGA or (estado=='sentar' and i==0)

def quadro(d,estado,i,equipado,cabelo,roupa):
    if estado!='queda':
        return _artes(d,estado,i,equipado,cabelo,roupa)
    planos,pontos=_artes(d,'dano',min(i,2),equipado,cabelo,roupa)
    if not i:
        return planos,pontos
    graus=(0,15,47,81)[i]
    # O corpo e o equipamento caem juntos ao redor dos quadris.
    origem=(64,74)
    rot=[im.rotate(graus,R.BICUBIC,center=origem) for im in planos]
    dy=107-box_art(juntar(rot))[3]
    planos=[limpar(transladar(im,0,dy)) for im in rot]
    rad=graus*pi/180.
    def rodar(q):
        x,y=q[0]-origem[0],q[1]-origem[1]
        return round(origem[0]+x*cos(rad)+y*sin(rad)),round(origem[1]-x*sin(rad)+y*cos(rad)+dy)
    return planos,{k:rodar(q) for k,q in pontos.items()}


def camadas(d,estado,i,equipado,cabelo,roupa):
    return quadro(d,estado,i,equipado,cabelo,roupa)[0]

def exportar(cabelo,roupa,equipado):
    """Atlas normais e deslocamento de guarda com ancoragem medida nas peças pintadas."""
    import hashlib
    import sys
    from herois_inteiros import camadas as camadas_figura
    sys.path.insert(0,str(Path(__file__).resolve().parents[2]))
    import ancoras
    modo='equipado' if equipado else 'livre'
    prefixo=f'capoeirista_c{cabelo}_r{roupa}'
    for grupo,estados in (('',[(k,n) for k,(n,_) in STATES.items()]),('_ginga',[(k,6) for k in GINGA])):
        nome=f'{prefixo}{grupo}_{modo}'
        alvo=FOLHAS/(nome+'.png')
        registro=FOLHAS/'ancoras'/(nome+'.json')
        # O chute e o assento continuam usando suas pinturas. Suas marcas autorais
        # foram medidas diretamente das matrizes e não se perdem na regeneração.
        existente=json.loads(registro.read_text())['ancoras'] if registro.exists() else {}
        colunas=sum(n for _,n in estados)
        folha=Image.new('RGBA',(128*colunas,1024))
        campos=('cabeca','rosto','pescoco','mao_direita','mao_esquerda','costas','cintura','gola','sola_esq','sola_dir','quadril','chapelaria')
        campos={k:[[] for _ in range(8)] for k in campos}
        for d in range(8):
            coluna=0
            for estado,nt in estados:
                for i in range(nt):
                    if usa_articulacao(estado,i,equipado):
                        planos,pontos=quadro(d,estado,i,equipado,cabelo,roupa)
                    else:
                        planos=camadas_figura('capoeirista',d,estado,i,equipado,cabelo,roupa)
                        pontos={k:existente[k][d][2*coluna:2*coluna+2] for k in campos}
                    im=juntar(planos)
                    bb=box_art(im)
                    if bb is None or bb[0]<1 or bb[1]<1 or bb[2]>127 or bb[3]!=107:
                        raise ValueError((nome,d,estado,i,bb))
                    folha.paste(im,(128*coluna,128*d))
                    for k,filas in campos.items():
                        filas[d].extend(pontos[k])
                    coluna+=1
        folha.save(alvo,compress_level=7)
        ancoras.gravar(ancoras.montar_saida(nome,'articulado',colunas,8,campos),registro)
        if grupo:
            meta=(FOLHAS/(prefixo+'_'+modo+'.png.import')).read_text()
            antigo='res://assets/visuais/'+prefixo+'_'+modo+'.png'
            novo='res://assets/visuais/'+nome+'.png'
            am=hashlib.md5(antigo.encode()).hexdigest()
            nm=hashlib.md5(novo.encode()).hexdigest()
            alvo.with_suffix('.png.import').write_text(meta.replace(antigo,novo).replace(prefixo+'_'+modo+'.png-'+am,nome+'.png-'+nm))
        print(nome,folha.size,flush=True)

if __name__=='__main__':
    from concurrent.futures import ProcessPoolExecutor
    from itertools import product
    with ProcessPoolExecutor(4) as workers:
        tarefas=[workers.submit(exportar,c,r,m) for c,r,m in product(range(2),range(2),(False,True))]
        for t in tarefas:t.result()
