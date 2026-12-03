"""Desenho de animação do Capoeirista. Eixos anatômicos: direita, frente e altura.

Cada pose descreve duas pernas e dois braços independentes. O punho, os dedos e
a navalha compartilham a mesma junta. O ponto de vista só muda a projeção e a
oclusão; a mão portadora continua sendo a direita.
"""
from math import cos, pi, sin
from pathlib import Path
from PIL import Image
from animar import Art, Limb, VECTORS, STATES, mid
from herois_inteiros import box_art, juntar, limpar, transladar, vazia
import pintura_da_estiva as pintura

GINGA = ('ginga_avancar', 'ginga_recuar', 'ginga_esquerda', 'ginga_direita')
FOLHAS = Path(__file__).resolve().parents[4] / 'assets' / 'visuais'
PELE = ('#4d302b', '#75442e', '#a4623b', '#cc8852')
R = Image.Resampling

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
        alt=36.2-.9*cos(fase*2)
        cx=.65*passo
        frente=1.2
    elif estado=='sentar':
        alt=(29.,20.,12.5,13.)[i]
        cx=0.; frente=(1.,2.,2.5,2.)[i]
    elif acao:
        alt=(33.,29.,35.,33.,32.)[i]
        cx=(-1.,-4.,4.,3.,0.)[i]
        frente=(2.,1.,5.8,4.,2.)[i]
    else:
        alt=36.5+(0,.45,.85,.25)[i%4]
        cx=0.;frente=0.
        if estado=='dano':
            alt=(37.,34.,36.)[i]; frente=(-2.,-8.,-3.)[i]
    hip=pos(cx,0,alt)
    tronco=pos(cx+3.2*balanco if guarda else cx*.70,
               frente+2.4+2.15*balanco if guarda else frente,alt+21.0)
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
        if estado=='sentar':
            joelho=pos(lado*(9.,12.,15.,15.)[i],(6.,10.,14.,14.)[i],(18.,16.,11.,11.5)[i])
            pe=pos(lado*(9.,8.,3.,3.)[i],(6.,11.,14.,14.)[i]+lado*2.,3.1)
        pernas[lado]=(root,joelho,pe)
        ombro=pos(tronco[0]+lado*9.1,tronco[1]+(lado*balanco*1.5),tronco[2]-.7)
        if anda:
            cot=pos(tronco[0]+lado*10.1,frente-6.8*f,tronco[2]-11.6)
            pun=pos(tronco[0]+lado*10.4,frente+1.8-12.2*f,tronco[2]-22.7+max(0,-f)*3.6)
        elif guarda or acao:
            troca=lado*(balanco if guarda else (-.7,-1.,1.,.65,0.)[i])
            # A mão protetora cruza a linha do ombro, a outra abre o cotovelo atrás.
            cot=pos(tronco[0]+lado*(15.7-troca*1.8),frente+.3+7.1*troca,tronco[2]-12.5+1.6*troca)
            pun=pos(tronco[0]+lado*(8.-6.9*troca),frente+4.3+10.8*troca+lado*.85,tronco[2]-.1+6.4*troca+lado*1.1)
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
        if estado=='sentar':
            cot=pos(lado*12.,frente+3.,tronco[2]-9.8)
            pun=pos(lado*(11.,11.,10.,10.)[i],frente+(6.,9.,12.,12.)[i],tronco[2]-(20.,17.,14.,14.)[i])
        bracos[lado]=(ombro,cot,pun)
    return hip,tronco,pescoco,pernas,bracos

def navalha(p,pun,palma,luta):
    art=Art()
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
    return art.finish()

def _artes(d,estado,i,equipado,cabelo,roupa):
    hip,torso,pescoco,pernas,bracos=estrutura(estado,i,equipado)
    p,depth=projetor(d)
    corpo=pintura.pintar(d,roupa,"peito",0,p(pescoco),p(hip),.52)
    olhar,origem=pintura.cabeca(d,cabelo)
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
    corpo.alpha_composite(cab)
    pernas_desenhadas=[];bracos_desenhados=[];solas={};palmas={}
    for lado in (-1,1):
        perna=pernas[lado]
        dist=depth(mid(perna[0],perna[2],.63))
        chute=estado=='acao' and not equipado and lado==1 and i in (2,3)
        desenho,solas[lado]=pintura.perna(d,roupa,p,lado,perna,dist < -1,chute,VECTORS[d])
        pernas_desenhadas.append((dist,desenho))
    for lado in (-1,1):
        enc=bracos[lado]
        # O braço distante pode cruzar na frente, caso sua palma avance além do peito.
        # Camadas por membro preservam mangas/oclusão nas costas e no perfil.
        dist=depth(mid(enc[0],enc[2],.47))-depth(torso)
        desenho,palmas[lado]=pintura.braco(d,roupa,p,lado,enc,dist<-.7,estado in ('guarda','acao','dano',*GINGA))
        if equipado and lado==1:
            desenho.alpha_composite(navalha(p,enc[-1],palmas[lado],estado in ('acao','guarda',*GINGA)))
        bracos_desenhados.append((dist,desenho))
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
    return estado in STATES or estado in GINGA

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
    sys.path.insert(0,str(Path(__file__).resolve().parents[2]))
    import ancoras
    modo='equipado' if equipado else 'livre'
    prefixo=f'capoeirista_c{cabelo}_r{roupa}'
    for grupo,estados in (('',[(k,n) for k,(n,_) in STATES.items()]),('_ginga',[(k,6) for k in GINGA])):
        nome=f'{prefixo}{grupo}_{modo}'
        alvo=FOLHAS/(nome+'.png')
        registro=FOLHAS/'ancoras'/(nome+'.json')
        colunas=sum(n for _,n in estados)
        folha=Image.new('RGBA',(128*colunas,1024))
        campos=('cabeca','rosto','pescoco','mao_direita','mao_esquerda','costas','cintura','gola','sola_esq','sola_dir','quadril','chapelaria')
        campos={k:[[] for _ in range(8)] for k in campos}
        for d in range(8):
            coluna=0
            for estado,nt in estados:
                for i in range(nt):
                    planos,pontos=quadro(d,estado,i,equipado,cabelo,roupa)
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
