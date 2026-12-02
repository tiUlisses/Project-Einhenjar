"""Figurino e poses do elenco. Eixos locais Y para cima e +Z para a frente."""
import math
from PIL import Image, ImageFilter
from malha import Mesh
from raster import ROOT, packed, render

# pele, cabelos, jaqueta, gola, metal, camisa, calças
CAST={
'atirador': ('b47953','35202c','245563','ca5941','edc171','eee0b6','394457'),
'tia_simoa': ('995835','322332','a33f35','eab84e','f4cf80','f4e6ce','4d3449'),
'dragao': ('94583c','382b32','4b7882','ce6849','edc487','efe4cb','3c4e66'),
'joana': ('b6744e','322535','5b405b','569281','dfba6b','ecd7b2','414053'),
'jangadeiro': ('a86b49','402c32','56857b','af673d','f0cd88','ebd8ae','374959'),
'capanga': ('bb805f','502e30','87513f','bf5039','ccab69','c8b398','464557'),
'capanga_rifle': ('9b6248','302934','364860','a43d49','e4b778','d3ceae','39394e'),
'devedor': ('a7c1b7','474054','62516c','408781','bcd5b5','9c8497','4b465c'),
'cobrador': ('b4a18b','32303c','443845','993853','ddad65','e1c79d','352e41')}
def model(name,frame):
    skin,hair,jacket,scarf,gold,shirt,pants=CAST[name]
    leather='563937'; ink='342633'; boot='483940'
    m=Mesh(); box=m.box; rod=m.rod
    def egg(x,y,z,rx,ry,rz,c,n=12):m.oval((x,y,z),(rx,ry,rz),c,n,6)
    def shell(rings,c,n=14):m.loft([(0,y,z,rx,rz) for y,z,rx,rz in rings],c,n)
    step=(0,-1,-.22,1,.22,0,0,-.18)[frame]
    hit=frame==7; attack=frame in (5,6)
    dy= -.075 if hit else (-.025 if frame in (1,3,6) else 0)
    front= -.075 if hit else (.06 if frame==6 else 0)
    woman=name in ('joana','tia_simoa')
    formal=name in ('cobrador','devedor','capanga_rifle')
    for sign in (-1,1):
        x=sign*.137; stride=step*sign*.18
        foot=(x,.105,stride+.055)
        rod((x,.66,0),(x,.39,stride*.48),.116,pants,.097,10)
        rod((x,.41,stride*.48),foot,.096,pants,.076,10)
        egg(x,.105,stride+.084,.104,.102,.151,boot)
        rod((x,.15,stride+.04),(x,.31,stride*.7),.092,leather,.102,10)
        rod((x,.26,stride*.8),(x,.293,stride*.75),.103,gold if formal else '99734f',.103,10)
    def garment(rings,c):shell([(y+dy,z+front,rx,rz) for y,z,rx,rz in rings],c)
    hem=.29 if woman or formal else .57
    garment([(hem,-.012,.282,.196),(.63,0,.215,.147),(.79,0,.185,.139),(.99,0,.259,.165),(1.09,0,.209,.129)],jacket)
    garment([(hem+.007,-.012,.284,.198),(hem+.035,-.012,.278,.193)],gold)
    if woman or formal:
        for j in range(7):
            a=(j-3)*.37
            rod((math.sin(a)*.262,hem+.055+dy,math.cos(a)*.185+front),
                (math.sin(a)*.225,.58+dy,math.cos(a)*.164+front),.008,gold,.005,5)
    def tri(a,b,c,col):
        m.triangle(*[(x,y+dy,z+front) for x,y,z in [a,b,c]],col)
    tri((-.135,1.075,.11),(.13,1.07,.11),(.012,.79,.15),shirt)
    for s in (-1,1):
        rod((s*.157,1.061+dy,.110+front),(s*.034,.82+dy,.148+front),.017,gold,.009,6)
    garment([(.674,0,.216,.157),(.744,0,.202,.157)],leather)
    box((0,.715+dy,.161+front),(.079,.059,.022),gold)
    for k in range(3):egg(.058,.80+.063*k+dy,.147+front,.015,.016,.012,gold,8)
    egg(.187,.64+dy,.086+front,.080,.088,.061,leather)
    # Gola e faixa traseira também se leem nas vistas de costas.
    garment([(.987,0,.249,.161),(1.073,0,.192,.13),(1.116,0,.103,.09)],scarf)
    tri((-.14,1.045,-.132),(-.035,1.02,-.156),(-.205,.62,-.164),scarf)
    rod((-.16,.68+dy,-.166+front),(-.192,.63+dy,-.166+front),.009,gold)
    cz=front; h=dy
    egg(0,1.335+h,cz,.215,.259,.184,skin,18)
    # Calota e nuca. As mechas frontais deixam olhos e sobrancelhas visíveis.
    egg(0,1.465+h,cz-.045,.231,.169,.189,hair,16)
    egg(0,1.328+h,cz-.104,.211,.219,.143,hair)
    for s in (-1,1):
        egg(s*.209,1.315+h,cz,.038,.059,.04,skin)
        egg(s*.208,1.264+h,cz+.023,.019,.029,.018,gold,8)
        egg(s*.081,1.355+h,cz+.166,.054,.037,.021,ink)
        egg(s*.081,1.350+h,cz+.183,.045,.027,.011,'ecdbc0')
        egg(s*.078,1.351+h,cz+.194,.021,.028,.009,hair,8)
        egg(s*.078-.007,1.363+h,cz+.201,.009,.009,.006,'fff3cf',8)
        rod((s*.041,1.403+h,cz+.163),(s*.122,1.414+h,cz+.143),.013,hair,.010,6)
    egg(0,1.298+h,cz+.177,.03,.029,.030,skin)
    rod((-.037,1.252+h,cz+.171),(.027,1.247+h,cz+.176),.009,'814b48',.008,6)
    for k in range(8):
        a=(k-3.5)*.40
        egg(.19*math.sin(a),1.48+h-.024*math.cos(2*a),cz+.142*math.cos(a),.050,.058,.047,hair,9)
    if name in ('joana','tia_simoa','devedor'):
        for k in range(13):
            a=math.pi*.38+k*(math.pi*1.24/12)
            for j in range(4):
                r=.21+.024*math.sin(k*2+j); xx=math.sin(a)*r;zz=cz+math.cos(a)*r
                egg(xx,1.45+h-j*.084+.022*math.sin(k*3),zz,.065,.077,.064,hair if (k+j)%4 else '53404b',9)
    if name in ('dragao','capanga'):
        for k in range(9):
            a=(k-4)*.31
            egg(.173*math.sin(a),1.225+h+.035*abs(math.sin(a)),cz+.143*math.cos(a),.051,.057,.046,hair,9)
        for s in (-1,1):egg(s*.043,1.274+h,cz+.172,.05,.015,.019,hair)
    hat=name in ('atirador','jangadeiro','cobrador','capanga_rifle','tia_simoa','dragao')
    if hat:
        hatcol={'atirador':'946341','jangadeiro':'d3ac6d','cobrador':'493942','capanga_rifle':'8c4149','tia_simoa':'f3d7a5','dragao':'dbd5bc'}[name]
        wide=name in ('atirador','jangadeiro','cobrador')
        if wide:
            garment([(1.494,0,.329,.267),(1.519,0,.334,.27),(1.547,0,.197,.164)],hatcol)
        garment([(1.492,0,.207,.173),(1.559,-.008,.235,.192),(1.637,-.012,.183,.155),(1.678,-.014,.086,.085)],hatcol)
        garment([(1.521,0,.229,.19),(1.551,0,.233,.19)],scarf)
        if name=='tia_simoa':
            egg(-.139,1.64+h,cz+.105,.12,.108,.086,'f4e4c4')
            for k in range(3):rod((-.19+k*.04,1.59+h,cz+.13),(-.16+k*.04,1.69+h,cz+.12),.010,gold)
        if name in ('atirador','cobrador'):
            rod((-.215,1.53+h,cz),(-.305,1.74+h,cz-.080),.032,scarf,.006,8)
            egg(-.216,1.54+h,cz+.045,.032,.031,.026,gold)
    if name=='cobrador':
        for s in (-1,1):
            rod((s*.205,1.57+h,cz-.04),(s*.303,1.69+h,cz-.06),.035,gold,.02)
            rod((s*.30,1.68+h,cz-.06),(s*.263,1.79+h,cz-.08),.022,gold,.002)
        # O livro-caixa pertence a um homem sem rosto, sob uma máscara sem olhos.
        egg(0,1.342+h,cz+.122,.197,.206,.121,'67545b',16)
        for lado in (-1,1):
            rod((lado*.161,1.426+h,cz+.19),(lado*.119,1.235+h,cz+.188),.012,gold,.006,6)
        rod((0,1.436+h,cz+.224),(0,1.347+h,cz+.248),.012,gold,.003,6)
    if name=='devedor':
        for s in (-1,1):egg(s*.083,1.354+h,cz+.20,.039,.014,.01,'baf2d3',8)
    for s in (-1,1):
        swing=-step*s*.118
        sh=(s*.213,1.022+dy,front)
        elbow=(s*(.297 if attack else .277),.864+dy,front+.025+swing)
        hand=(s*.285,.72+dy,front+.083+swing)
        if attack and s==1:
            elbow=(.305,1.00+dy,front+(.072 if frame==5 else .18))
            hand=(.267,1.08+dy,front+(.19 if frame==5 else .38))
        if hit:hand=(s*.27,.94+dy,.18+front)
        rod(sh,elbow,.113,jacket,.083,10); egg(*sh,.114,.085,.111,scarf if formal or woman else jacket)
        rod(elbow,hand,.078,shirt if name not in ('cobrador','devedor') else jacket,.052,9)
        mid=tuple(.20*x+.80*y for x,y in zip(elbow,hand))
        rod(mid,hand,.063,gold if woman else leather,.062,8);egg(*hand,.062,.065,.052,skin,10)
        if s!=1:continue
        x,y,z=hand
        if name in ('atirador','capanga_rifle'):
            end=.43 if name=='atirador' else .56
            rod((x,y-.05,z-.045),(x,y+.052,z+.035),.035,leather,.036)
            rod((x,y+.066,z-.035),(x,y+.077,z+end),.032,'47545b',.027)
            rod((x,y+.073,z+end-.059),(x,y+.077,z+end),.034,gold,.033)
            if name=='capanga_rifle':rod((x,y+.022,z-.22),(x,y+.054,z+.19),.063,leather,.04)
        elif name in ('dragao','jangadeiro','tia_simoa'):
            rod((x+.025,.07,z+.12),(x+.025,1.47+dy,z-.053),.022,'926442',.026)
            if name=='jangadeiro':egg(x+.025,1.44+dy,z-.05,.079,.176,.032,'c99458')
            if name=='tia_simoa':egg(x+.025,1.51+dy,z-.052,.049,.068,.045,gold)
        elif name in ('joana','cobrador'):
            box((x,y-.055,z+.012),(.103,.225,.162),leather);box((x+.055,y-.055,z+.012),(.012,.185,.124),shirt)
            box((x+.064,y-.055,z+.011),(.014,.043,.145),gold)
        elif name=='capanga':rod((x,y-.08,z-.06),(x,y+.22,z+.17),.033,leather,.058)
    if name in ('tia_simoa','joana'):
        wide=.346 if name=='tia_simoa' else .296
        garment([(.20,-.018,wide,.211),(.27,-.017,wide+.01,.214),(.54,0,.263,.176),(.69,0,.211,.150)],jacket)
        for j in range(3):
            yy=.213+j*.043;size=wide+.006-j*.002
            garment([(yy,-.018,size,.215),(yy+.015,-.018,size,.215)],gold if j!=1 else scarf)
        for s in (-1,1):
            egg(s*.228,1.004+dy,front,.132,.098,.13,shirt if name=='tia_simoa' else scarf)
        if name=='joana':
            for k in range(5):
                egg(-.19-.026*math.sin(k),1.35+h-k*.077,cz+.095+.022*k,.059,.066,.054,hair,9)
            egg(-.18,1.035+h,cz+.186,.046,.031,.048,gold)
        else:
            for k in range(9):
                a=(k-4)*.28
                egg(.18*math.sin(a),.977+dy+.055*abs(math.sin(a)),.163*math.cos(a)+front,.022,.023,.018,gold,8)
    if name=='dragao':
        garment([(.72,0,.194,.155),(.80,0,.2,.147),(1.01,0,.266,.169),(1.074,0,.185,.137)],shirt)
        garment([(.672,0,.224,.167),(.766,0,.211,.172)],'467782')
        for s in (-1,1):egg(s*.226,1.002+dy,front,.129,.110,.124,shirt)
        for k in range(10):
            a=k*math.tau/10;b=(k+1)*math.tau/10
            rod((-.18+.122*math.cos(a),.78+dy+.167*math.sin(a),front+.106),(-.18+.122*math.cos(b),.78+dy+.167*math.sin(b),front+.106),.025,'ca9b66',sides=6)
    if name=='jangadeiro':
        garment([(.704,0,.219,.166),(.773,0,.207,.157)],'be8053')
        for k in range(3):rod((-.152+k*.085,.83+dy,.158+front),(-.152+k*.085,.96+dy,.166+front),.012,'8db0a0',sides=5)
    if name=='capanga':
        for s in (-1,1):
            egg(s*.227,1.019+dy,front,.142,.111,.137,leather)
            egg(s*.25,1.052+dy,front+.095,.038,.025,.025,'bea47e',8)
        rod((-.16,1.05+dy,.133+front),(.152,.70+dy,.158+front),.028,leather,sides=6)
        garment([(.68,0,.225,.173),(.782,0,.204,.159)],scarf)
    if name=='capanga_rifle':
        for s in (-1,1):
            egg(s*.231,1.058+dy,front,.139,.047,.128,'c3a068')
        rod((-.153,1.048+dy,.151+front),(.14,.723+dy,.17+front),.025,shirt,sides=7)
    if name in ('devedor','cobrador'):
        width=.36 if name=='cobrador' else .31
        for j in range(12):
            a=.6+j*(math.tau-1.2)/12;b=.6+(j+1)*(math.tau-1.2)/12
            def pt(ang,rr,hh,rz):return (math.sin(ang)*rr,hh+dy,math.cos(ang)*rz+front)
            u,v=pt(a,.245,1.04,.16),pt(b,.245,1.04,.16)
            bot=.18 if name=='cobrador' else .32+.075*(j%3)
            w,t=pt(b,width,bot,.231),pt(a,width,bot+.034,.231)
            m.quad(u,v,w,t,scarf if j%5==0 and name=='cobrador' else jacket)
            rod(t,w,.013,gold if name=='cobrador' else scarf,sides=5)
        if name=='devedor':
            for j in range(5):
                egg(-.267+j*.059,.728+dy-.093*math.sin(j*.77),front+.173,.039,.022,.018,'bec3ac',8)
    return m

def render_cast():
    result=ROOT/'assets/sprites'
    for name in CAST:
        sheet=Image.new('RGBA',(512,768))
        for frame in range(8):
            data=packed(model(name,frame))
            for row in range(8):
                im,_=render(data,(64,96),(row-2)*math.pi/4,.17,44,(32,85))
                alpha=im.getchannel('A');outline=Image.new('RGBA',im.size,'#302635')
                outline.putalpha(alpha.filter(ImageFilter.MaxFilter(3)));outline.alpha_composite(im)
                sheet.paste(outline,(frame*64,row*96))
        sheet.save(result/(name+'.png'),optimize=True)
        print(name,flush=True)
if __name__=='__main__':render_cast()
