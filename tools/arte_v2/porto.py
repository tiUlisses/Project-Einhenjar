"""Geometria original do porto, assentada nas mesmas células usadas pela missão."""
from pathlib import Path
import math, random
from malha import Mesh, glb
ROOT=Path(__file__).resolve().parents[2]
STONE=['aaa48c','aaa38c','b8ad91','a49f89','b1a68e','b9b098']
PLANK=['956c4b','a77d57','9e7450','b18a60','967553']
TEAL='367776'; OCHRE='cf9657'; GOLD='e2bf81'; DARK='384848'
def build():
    rng=random.Random(1850)
    rows=(ROOT/'data/porto.txt').read_text().splitlines()
    groups={key:Mesh() for key in ('Mar','Calcamento','Trapiches','Armazem','Mercado','Casario','Embarcacoes')}
    sea,floor,dock,wh,market,town,boats=groups.values()
    def tile(m,x,z,sx,sz,y,c):
        m.quad((x,y,z),(x,y,z+sz),(x+sx,y,z+sz),(x+sx,y,z),c)
    def disc(m,x,z,y,r,c,n=48):
        for j in range(n):
            a=j*math.tau/n;b=(j+1)*math.tau/n
            m.triangle((x,y,z),(x+r*math.cos(b),y,z+r*math.sin(b)),(x+r*math.cos(a),y,z+r*math.sin(a)),c)
    def pole(m,x,z,h,col,r=.056):
        m.rod((x,0,z),(x,h,z),r,col,r,8)
    def cloth(m,a,b,c,d,col,stripe):
        # Lonas de algodão em gomos, com flecha e saia recortada.
        def mix(p,q,t):return tuple(v+(w-v)*t for v,w in zip(p,q))
        for j in range(9):
            u,v=j/9,(j+1)/9; p,q,r,s=mix(a,b,u),mix(a,b,v),mix(d,c,v),mix(d,c,u)
            mat=col if j%3!=2 else stripe
            mid1=mix(p,s,.57);mid2=mix(q,r,.57)
            mid1=(mid1[0],mid1[1]-.14,mid1[2]);mid2=(mid2[0],mid2[1]-.14,mid2[2])
            m.quad(p,q,mid2,mid1,mat);m.quad(mid1,mid2,r,s,mat)
            nose=mix(s,r,.5)
            m.triangle(s,r,(nose[0],nose[1]-.13,nose[2]),mat)
    def flagline(m,a,b,num):
        last=a
        for i in range(1,num+1):
            t=i/num;p=tuple(x+(y-x)*t for x,y in zip(a,b));p=(p[0],p[1]-.38*math.sin(math.pi*t),p[2])
            m.rod(last,p,.012,'655242',sides=5)
            q=tuple(v+(w-v)*.54 for v,w in zip(last,p))
            m.triangle(last,q,(q[0]-.04,q[1]-.25,q[2]+.035),['ae5744','ddbb79','4e8b88','e4d7a9'][i%4]);last=p
    def crate(m,x,z,y,sz=.76):
        m.box((x,y+sz*.45,z),(sz,sz*.9,sz),'916749')
        for k in [-.4,.4]:
            m.box((x+k*sz,y+sz*.47,z),(sz*.105,sz*.94,sz*1.045),'b99164')
            m.box((x,y+sz*.47,z+k*sz),(sz*1.045,sz*.94,sz*.095),'a88056')
        for h in (.09,.82):m.box((x,y+sz*h,z),(sz*1.06,.067,sz*1.06),'b68b5d')
        m.rod((x-sz*.39,y+.1,z+sz*.523),(x+sz*.39,y+sz*.79,z+sz*.523),.044,'d3ab77',sides=5)
    def barrel(m,x,z,base=0):
        m.loft([(x,base+y,z,r,r) for y,r in [(0,.25),(.09,.28),(.38,.34),(.67,.28),(.73,.25)]],'aa7952',12,
               lambda i,k:PLANK[i%5])
        for y,r in [(.12,.297),(.59,.306)]:
            m.loft([(x,base+y,z,r,r),(x,base+y+.053,z,r+.003,r+.003)],'536262',12)
        m.loft([(x,base+.733,z,.244,.244),(x,base+.741,z,.244,.244)],'bd9466',12)
    def lamp(m,x,z):
        pole(m,x,z,2.05,'655448',.071)
        for h,r in [(.11,.13),(1.74,.1),(2.04,.095)]:
            m.loft([(x,h-.04,z,r,r),(x,h+.04,z,r,r)],GOLD,8)
        m.rod((x,2.00,z),(x+.23,2.10,z),.038,DARK);m.rod((x+.23,2.10,z),(x+.26,1.94,z),.026,DARK)
        a=x+.26
        m.loft([(a,1.59,z,.063,.063),(a,1.66,z,.123,.123),(a,1.87,z,.102,.102),(a,1.92,z,.02,.02)],'f2cf86',6)
        for h,r in [(1.62,.086),(1.88,.12)]:m.loft([(a,h,z,r,r),(a,h+.03,z,r,r)],DARK,6)
        for s in (-1,1):m.rod((a+s*.082,1.64,z+.04),(a+s*.082,1.87,z+.04),.013,DARK,sides=5)
    def compass(x,z):
        for r,col in [(2.17,'807e70'),(2.115,'d3bc93'),(1.99,'797e73'),(1.945,'d2c3a6'),(1.86,'a39e87')]:
            disc(floor,x,z,.028+(2.17-r)*.02,r,col)
        for i in range(16):
            a=i*math.pi/8;rad=1.63 if i%4==0 else (1.32 if i%2==0 else .83)
            p=(x+math.sin(a)*rad,.047,z+math.cos(a)*rad)
            v=(math.cos(a)*.155,math.sin(a)*-.155)
            floor.triangle((x,.047,z),p,(x+v[0],.047,z+v[1]),'5b7775')
            floor.triangle((x,.047,z),(x-v[0],.047,z-v[1]),p,'d6bd87')
        disc(floor,x,z,.051,.205,'916749',16);disc(floor,x,z,.053,.123,'d1b678',16)
    def raft(x,z,large=False):
        mult=2.25 if large else (1.64 if x in (2,4,6) else 1.24)
        for j in range(6):
            xx=x+(j-2.5)*.14*mult
            boats.rod((xx,-.105,z-.72*mult),(xx,-.105,z+.72*mult),.091*mult,PLANK[j%5],sides=7)
        for dz in (-.42,.42):boats.box((x,-.018,z+dz*mult),(mult*.99,.09,.10),'6a5748')
        pole(boats,x,z,2.19*mult,'82694e',.041);tip=(x,2.095*mult,z)
        boats.rod(tip,(x-.09,.30,z+.72*mult),.014,'a69779',sides=5)
        boats.triangle(tip,(x-.11,.55,z+.07),(x-.04,.83,z-.85*mult),'f2deb1')
        boats.triangle((x-.11,.55,z+.07),(x+.045,.76,z-.59),(x-.04,.83,z-.85*mult),'d7bb8b')
    # Água contínua também cobre o horizonte além da grade.
    tile(sea,-60,-43,66,111,-.28,'417f81')
    for z in range(-14,47):
        for x in range(-17,10):
            tile(sea,x-.5,z-.5,1.002,1.002,-.267,'468485' if rng.random()<.17 else '438182')
            if rng.random()<.43:
                xx=x+rng.uniform(-.4,.4);zz=z+rng.uniform(-.4,.4)
                tile(sea,xx,zz,rng.uniform(.14,.54),rng.uniform(.015,.036),-.262,rng.choice(['78a49c','68a19c','84b1a6']))
    tile(floor,8.5,-30,75,100,-.08,'a39e84')
    for z,row in enumerate(rows):
        for x,ch in enumerate(row):
            if ch in '~J':
                if ch=='J':raft(x,z)
                continue
            if ch in '=D':
                for j in range(5):
                    tile(dock,x-.497,z-.497+j*.20,.994,.184,0,rng.choice(PLANK))
                if (z==0 or rows[z-1][x] not in '=D') and x%2==0:
                    for zz in [z-.43,z+1.43]:
                        dock.rod((x,-.33,zz),(x,.18,zz),.086,'735b47',sides=8)
                        dock.loft([(x,.17,zz,.091,.091),(x,.205,zz,.091,.091)],GOLD,8)
                continue
            if x==9:
                for j in range(2):tile(floor,8.5-.13*rng.random(),z-.49+j*.5,.28,.46,-.06,'c7c4a0')
            sand=ch in ',j';inside=x>=28 and z<=12; earth=x>=28 and z>=13 and ch!='.'
            if sand or earth:
                tile(floor,x-.5,z-.5,1.003,1.003,-.008,'c4b28a' if sand else 'ac9576')
                for k in range(3):
                    xx=x+rng.uniform(-.45,.4);zz=z+rng.uniform(-.46,.4)
                    tile(floor,xx,zz,.05+rng.random()*.12,.021,.002,rng.choice(['d4c399','b8a483','a38e72']))
            else:
                palette=['ad9c83','b6aa8c','a59880'] if inside else STONE
                for j in range(3):
                    cut=.28 if (j+z)%2 else .64
                    for a,b in [(0,cut),(cut,1)]:
                        tile(floor,x-.491+a,z-.492+j/3,b-a-.016,.317,0,rng.choice(palette))
                if x in (12,27):
                    tile(floor,x-.51,z-.49,.078,.976,.012,'d4c095')
            if ch=='W':
                h=1.60 if z==0 or x==28 else .60
                wh.box((x,h*.5,z),(.99,h,.95),'b9ab90')
                wh.box((x,h+.01,z),(1.014,.095,1.00),'d0bc98')
                for k in range(3):
                    wh.box((x-.18+(k%2)*.32,(k+.5)*h/3,z+.478),(.32,.015,.012),'967f69')
                if (x+z)%3==0:wh.box((x,h*.51,z),(.23,h*1.1,1.03),'ad8062')
            elif ch=='c':crate(market,x,z,0)
            elif ch=='b':barrel(market,x,z)
            elif ch=='L':lamp(market,x,z)
            elif ch=='M':
                market.box((x,.57,z),(.84,.10,.65),'906146')
                for dx in (-.33,.33):
                    for dz in (-.23,.23):pole(market,x+dx,z+dz,.55,'755642')
                market.box((x,.645,z),(.41,.055,.32),'684246');market.box((x,.683,z),(.35,.02,.28),'e0c597')
    # A praia tem uma faixa irregular de seixos e trilhas de espuma.
    for z,row in enumerate(rows):
        if row[8] in '=D':continue
        for k in range(7):
            zz=z-.5+k/7
            xx=8.46+.07*math.sin(zz*2.2)+.045*math.sin(zz*5.8)
            tile(floor,xx-.11,zz,.2,.152,-.20,'b9c5ab')
            tile(floor,xx-.17,zz,.061,.095,-.22,'dfd6b2')
        if z%3==2:
            for k in range(3):
                xx=8.74+rng.random()*.24;zz=z+rng.uniform(-.36,.36)
                floor.oval((xx,.011,zz),(.077,.036,.059),'a4957c',7,4)
    compass(15,12)
    # Coberturas sobre as caixas e becos com cordão de bandeiras.
    for x,z,col,stripe in [(20,9,'ac5948','dbb483'),(14,3,'4e8380','d4c39a'),(25,16,'4b7978','dac493'),(16,24,'b87a45','dfc796')]:
        pole(market,x,z,2.39,'675341',.066)
        market.rod((x-.82,2.17,z-.44),(x+.93,2.17,z-.44),.036,'796042')
        cloth(market,(x-.92,2.17,z-.53),(x+.94,2.17,z-.53),(x+.94,1.95,z+.67),(x-.92,1.95,z+.67),col,stripe)
        market.box((x,.78,z),(.79,.075,.71),'b5875d')
        for j in range(5):
            for k in range(2):market.oval((x-.29+j*.135,.887,z-.15+k*.17),(.077,.073,.069),['c96f46','d09d4f','87955f'][j%3],7,4)
    for a,b in [((12,2.04,5),(20,2.39,9)),((20,2.39,9),(24,2.04,10)),((18,2.04,12),(12,2.04,17)),((25,2.39,16),(30,2.04,17)),((16,2.39,24),(18,2.04,26))]:
        flagline(market,a,b,14)
    def house(x,z,width,depth,h,col,accent):
        town.box((x,h*.5,z),(width,h,depth),col)
        for dz in (-1,1):
            fz=z+dz*(depth/2+.025)
            town.box((x,.24,fz),(width,.47,.1),accent)
            town.box((x,h-.17,fz),(width+.09,.115,.14),'e9cfa0')
            for j in [-1,0,1]:
                xx=x+j*width*.29
                ww=.52 if j else .67; yy=1.08 if j else .80
                town.box((xx,yy,fz+dz*.055),(ww+.14,1.37,.085),'dfbd92')
                town.box((xx,yy,fz+dz*.102),(ww,1.21,.058),accent)
                if j:
                    for k in range(6):town.box((xx,yy-.45+k*.16,fz+dz*.145),(ww-.046,.048,.034),'638480')
                else:town.box((xx,yy,fz+dz*.14),(.042,1.2,.033),'83684f')
        def roof(a):return (x+a[0],a[1],z+a[2])
        for s in (-1,1):
            town.quad(*[roof(p) for p in [(-width*.55,h+.04,s*depth*.55),(width*.55,h+.04,s*depth*.55),(width*.55,h+.95,0),(-width*.55,h+.95,0)]],'ad694f')
            for j in range(int(width*4)+1):
                xx=x-width*.53+j*.25; town.rod((xx,h+.95,z),(xx,h+.05,z+s*depth*.55),.047,'bd805a',sides=5)
            town.triangle(roof((s*width/2,h,-depth/2)),roof((s*width/2,h,depth/2)),roof((s*width/2,h+.94,0)),col)
    for j in range(9):
        house(11+j*3.8,-2.13,3.47,2.95,2.0+(j%3)*.33,['c5ab80','ceaf88','b4b798'][j%3],['527675','98725d','687c74'][j%3])
    for j in range(6):house(41.4,1.5+j*5.1,2.86,3.37,2.47,'c4aa87','547675')
    for x,z in [(3,-3),(-2,11),(-4,24)]:raft(x,z,True)
    def palm(x,z,scale):
        trunk=[(x+.18*(j/5)**2,scale*j*.47,z-.08*j/5) for j in range(6)]
        for j,(a,b) in enumerate(zip(trunk,trunk[1:])):
            town.rod(a,b,.105*scale,'987b58',(.102-.009*j)*scale,8)
        tip=trunk[-1]
        for j in range(9):
            a=j*math.tau/9;dx,dz=math.sin(a),math.cos(a)
            def leaf(t,side):
                w=.215*math.sin(math.pi*t)*side
                return (tip[0]+scale*(dx*t*1.32+w*dz),tip[1]+scale*(.53*math.sin(t*math.pi)-.25*t),tip[2]+scale*(dz*t*1.32-w*dx))
            for k in range(6):
                t=k/6;u=(k+1)/6
                for side in (-1,1):
                    town.quad(leaf(t,0),leaf(t,side),leaf(u,side),leaf(u,0),['487767','62917a','608875'][(j+(side==1))%3])
            town.rod(leaf(0,0),leaf(.46,0),.018,'9caa77',sides=5)
    for x,z,s in [(9,-1,1.25),(17,-.83,1.22),(22,-1.65,1.5),(31,-1.21,1.25),(8.8,32.7,1.4),(40.7,18.2,1.13)]:palm(x,z,s)
    # Farolete de barra e ilha de pedra, visíveis do trapiche.
    x,z=-1.2,4
    for h,r,c in [(-.2,1.4,'726f64'),(.02,1.06,'918a74')]:
        boats.loft([(x,h,z,r,r*.83),(x,h+.22,z,r*.76,r*.72)],c,11)
    for y,r,t,r2,c in [(.20,.54,.41,.53,'a77861'),(.41,.45,1.09,.37,'e1c49a'),(1.09,.37,1.44,.34,'ab624e'),(1.44,.34,2.18,.29,'dcc399'),(2.18,.39,2.29,.39,'526969'),(2.29,.22,2.60,.22,'ffcd79'),(2.60,.37,2.85,.025,'665451')]:
        boats.loft([(x,y,z,r,r),(x,t,z,r2,r2)],c,12)
    return groups
if __name__=='__main__':glb(build(),ROOT/'assets/porto_3d/fortaleza.glb')
