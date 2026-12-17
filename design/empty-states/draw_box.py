"""Five takes on the archive box. Run: python3 draw_box.py"""
from iso import *
BLUE,SAGE,MID='#DDE3EA','#E4E7E2','#4A6C94'
def rot(v,ax,deg):
    a=math.radians(deg);c,s=math.cos(a),math.sin(a);x,y,z=v
    return {'x':(x,y*c-z*s,y*s+z*c),'y':(x*c+z*s,y,-x*s+z*c),'z':(x*c-y*s,x*s+y*c,z)}[ax]
def card(c,w,h,yaw=0,tilt=0,roll=0):
    """A w*h card centred on c. yaw -45 faces it square to the viewer, tilt stands it up, roll banks it."""
    def turn(v):
        v=rot(v,'y',roll); v=rot(v,'x',-tilt); return rot(v,'z',yaw)
    U,V=turn((1,0,0)),turn((0,1,0))
    return lambda u,v:tuple(c[i]+(u-w/2)*U[i]+(v-h/2)*V[i] for i in range(3))
def at(sx,sy,z=0):
    """3D point at height z that lands on screen position sx,sy."""
    d,s=sx/C,2*(sy+z); return ((s+d)/2,(s-d)/2,z)
def sheet(d,f,w,h,fill=W,lw=1.7):
    g=lambda u,v:tuple(a+b for a,b in zip(f(u,v),(0,0,-3.5)))
    d.poly(rect(g,0,0,w,h),P3,w=lw); d.poly(rect(f,0,0,w,h),fill,w=lw)
def curve(f,m,w,h,pts,fill,stroke=INK):
    P=[]
    for i in range(41):
        t=i/40; k=min(int(t*(len(pts)-1)),len(pts)-2); s=t*(len(pts)-1)-k; s=(1-math.cos(math.pi*s))/2
        P.append(f(m+(w-2*m)*t,m+(h-2*m)*(pts[k]*(1-s)+pts[k+1]*s)))
    return P+[f(w-m,h-m),f(m,h-m)]
def a_photo(d,f,w,h,bg=P1,m=8):
    sheet(d,f,w,h); d.poly(rect(f,m,m,w-m,h-m),bg,w=1)
    d.poly(circ(f,w*.66,h*.38,h*.15),SUN,'none')
    d.poly(curve(f,m,w,h,(.62,.36,.6,.52,.7),0),BLUE,w=1); d.poly(curve(f,m,w,h,(.7,.82,.62,.8,.74),0),INK,w=1)
def a_vase(d,f,w,h,m=8):
    sheet(d,f,w,h); d.poly(rect(f,m,m,w-m,h-m),SAGE,w=1)
    d.poly(rect(f,m,h*.74,w-m,h-m),P2,w=1)
    R=[(.07,.3),(.06,.38),(.16,.5),(.2,.62),(.16,.76),(.1,.82)]
    for _ in range(3): R=[R[0]]+[q for (a,b),(c,e) in zip(R,R[1:]) for q in((a*.75+c*.25,b*.75+e*.25),(a*.25+c*.75,b*.25+e*.75))]+[R[-1]]
    d.poly([f(w*(.5-a),h*b) for a,b in R]+[f(w*(.5+a),h*b) for a,b in R[::-1]],W,w=1.3)
    d.line(f(w*.5,h*.3),f(w*.54,h*.2),f(w*.66,h*.14),w=1.3); d.line(f(w*.53,h*.23),f(w*.42,h*.15),w=1.3)
def a_quote(d,f,w,h,fill=P2):
    sheet(d,f,w,h,fill); r=h*.065
    for k in(0,r*3.1):
        d.poly(circ(f,w*.15+k,h*.3,r),INK,'none'); d.line(f(w*.15+k-r*.75,h*.29),f(w*.15+k-r*.5,h*.2),f(w*.15+k+r*.7,h*.14),w=2)
    for i,l in enumerate((.86,.74,.5)): d.line(f(w*.1,h*(.5+i*.15)),f(w*l,h*(.5+i*.15)),stroke=SOFT,w=2)
def a_link(d,f,w,h):
    sheet(d,f,w,h); d.line(f(0,h*.16),f(w,h*.16),w=1.1)
    for i in range(3): d.poly(circ(f,h*(.09+i*.085),h*.08,h*.027),W,w=1)
    d.poly(rect(f,w*.08,h*.26,w*.5,h*.9),BLUE,w=1); d.poly(circ(f,w*.29,h*.58,h*.15),MID,'none')
    for i,l in enumerate((.92,.84,.9,.72)): d.line(f(w*.58,h*(.32+i*.15)),f(w*l,h*(.32+i*.15)),stroke=INK if i==0 else SOFT,w=2)
def a_note(d,f,w,h):
    c=h*.2; g=lambda u,v:tuple(a+b for a,b in zip(f(u,v),(0,0,-3.5)))
    o=[(0,0),(w-c,0),(w,c),(w,h),(0,h)]
    d.poly([g(*p) for p in o],P3,w=1.7); d.poly([f(*p) for p in o],W,w=1.7); d.poly([f(w-c,0),f(w-c,c),f(w,c)],P2,w=1.2)
    d.line(f(w*.12,h*.2),f(w*.5,h*.2),w=2.2)
    for i,l in enumerate((.86,.78,.86,.4)): d.line(f(w*.12,h*(.4+i*.14)),f(w*l,h*(.4+i*.14)),stroke=SOFT,w=1.8)
def a_shot(d,f,w,h):
    sheet(d,f,w,h,SAGE); d.poly(circ(f,w*.36,h*.5,h*.24),W,w=1.2); d.poly(rect(f,w*.5,h*.26,w*.8,h*.74),INK,w=1)
    a=h*.2;o=h*.11
    for u,v,x,y in((-o,-o,1,1),(w+o,-o,-1,1),(w+o,h+o,-1,-1),(-o,h+o,1,-1)): d.line(f(u+x*a,v),f(u,v),f(u,v+y*a),w=2.6)
def a_swatch(d,f,w,h):
    sheet(d,f,w,h)
    for i,c in enumerate((INK,MID,'#C9D3DF',P3)): d.poly(rect(f,w*(.08+i*.21),h*.1,w*(.29+i*.21),h*.66),c,w=1)
    d.line(f(w*.08,h*.82),f(w*.5,h*.82),stroke=SOFT,w=2)
def crate(d,X,Y,H,t=8,inside=None,rim=W,left=P1,right=P2,inL=P3,inR=P2,floor=W,label=True,lw=2,ink=INK,fz=0):
    d.poly([(t,t,0),(t,Y-t,0),(t,Y-t,H),(t,t,H)],inL,ink); d.poly([(t,t,0),(X-t,t,0),(X-t,t,H),(t,t,H)],inR,ink)
    d.poly([(t,t,fz),(X-t,t,fz),(X-t,Y-t,fz),(t,Y-t,fz)],floor,ink)
    d.poly([(0,0,H),(X,0,H),(X,t,H),(t,t,H),(t,Y,H),(0,Y,H)],rim,ink,lw)
    if inside: inside()
    d.poly([(0,Y,0),(X,Y,0),(X,Y,H),(0,Y,H)],left,ink,lw); d.poly([(X,0,0),(X,Y,0),(X,Y,H),(X,0,H)],right,ink,lw)
    d.poly([(X-t,t,H),(X-t,0,H),(X,0,H),(X,Y,H),(0,Y,H),(0,Y-t,H),(X-t,Y-t,H)],rim,ink,lw)
    if label:
        w,h=X*.36,H*.42; f=lambda u,v:(X/2-w/2+u,Y,H*.72-v)
        d.poly(rect(f,0,0,w,h),W,ink,1.5); d.line(f(w*.14,h*.5),f(w*.66,h*.5),stroke=SOFT,w=2)
def ground(d,X,Y,k=26): d.poly([(0,Y,0),(X,Y,0),(X,0,0),(X+k,k*.2,0),(X+k,Y+k,0),(k*.2,Y+k,0)],P2,'none')
def fall(d,*p): d.line(*p,stroke=SOFT,w=1.6,extra='stroke-dasharray="1 7"')

# 1A falling into place: cards settle from tumbling to flat
d=D(); ground(d,236,176)
def s():
    for i in range(4): d.poly(rect(flat(26+(i%2)*6,24+(i*5)%9,6+i*8),0,0,176,124),W,w=1.3)
    a_photo(d,card((122,90,50),164,114),164,114)
crate(d,236,176,74,9,s)
cx,cy=iso(118,88,74)
a_link(d,card(at(cx-36,cy-58,150),146,104,-20,10,-5),146,104)
a_quote(d,card(at(cx+98,cy-140,240),132,92,-38,24,9),132,92)
a_shot(d,card(at(cx-96,cy-184,300),112,82,-54,34,-12),112,82)
a_note(d,card(at(cx+34,cy-278,380),88,104,-40,40,12),88,104)
d.save('box-a-falling',14)

# 1B filed upright
d=D(); X,Y,H=196,300,92; ground(d,X,Y)
def up(y,z,w,h,x0=None):
    x=(X-w)/2 if x0 is None else x0
    return lambda u,v:(x+u,y,z+h-v)
def tab(y,k):
    f=up(y,6,X-30,118); a=14+k*50
    d.poly([f(0,0),f(a,0),f(a+6,-18),f(a+44,-18),f(a+50,0),f(X-30,0),f(X-30,118),f(0,118)],P2,w=1.7); d.line(f(a+14,-9),f(a+36,-9),stroke=INK,w=2)
def s():
    tab(26,0); a_vase(d,up(50,26,128,150),128,150); a_link(d,up(74,20,160,118),160,118)
    tab(106,1); a_shot(d,up(132,132,140,100),140,100) if 0 else a_swatch(d,up(130,20,152,112),152,112)
    a_quote(d,up(154,14,160,112),160,112)
    tab(186,2); a_photo(d,up(212,104,156,114),156,114)
    for x in(24,X-24): fall(d,(x,212,100),(x,212,30))
    a_note(d,up(250,8,140,96),140,96)
crate(d,X,Y,H,9,s); d.save('box-b-filed',14)

# 1C keepsake box: hinged lid, compartments, one left empty
d=D(); X,Y,H=300,216,66; ground(d,X,Y)
lean,lh=-46,176
L=lambda u,v:(lean*(1-v/lh),Y-u,H+lh-v)
g=lambda u,v:tuple(a+b for a,b in zip(L(u,v),(-12,0,4)))
d.poly(rect(g,0,0,Y,lh),P2,w=2); d.poly(rect(L,0,0,Y,lh),P1,w=2); d.poly(rect(L,11,11,Y-11,lh-11),W,w=1.2)
off=lambda a,b:(lambda u,v:L(a+u,b+v))
a_photo(d,off(26,26),96,70,m=6); a_quote(d,off(112,62),80,66); a_vase(d,off(46,104),48,58,m=5)
def s():
    t=9; mx,my=X*.55,Y*.5; F,T=28,48
    def div(p,q):
        (x0,y0),(x1,y1)=p,q
        if y0==y1: d.poly([(x0,y0+3,F),(x1,y0+3,F),(x1,y0+3,T),(x0,y0+3,T)],P1); d.poly([(x0,y0-3,T),(x1,y0-3,T),(x1,y0+3,T),(x0,y0+3,T)],W)
        else: d.poly([(x0+3,y0,F),(x0+3,y1,F),(x0+3,y1,T),(x0+3,y0,T)],P2); d.poly([(x0-3,y0,T),(x0+3,y0,T),(x0+3,y1,T),(x0-3,y1,T)],W)
    a_link(d,card(((t+mx)/2,(t+my)/2,42),122,78),122,78)
    div((mx,t),(mx,my))
    a_swatch(d,card(((mx+X-t)/2,(t+my)/2,42),98,76),98,76)
    div((t,my),(X-t,my))
    a_note(d,card(((t+mx)/2,(my+Y-t)/2,46),122,76),122,76)
    div((mx,my),(mx,Y-t))
    w,h=94,78; e=flat((mx+X-t)/2-w/2,(my+Y-t)/2-h/2,50)
    d.poly(rect(e,0,0,w,h),W,INK,2,extra='stroke-dasharray="5 5"'); d.line(e(w/2-11,h/2),e(w/2+11,h/2),w=2.8); d.line(e(w/2,h/2-11),e(w/2,h/2+11),w=2.8)
crate(d,X,Y,H,9,s,fz=28); d.save('box-c-keepsake',14)

# 1D big box: drawn to the 1200 x 832 content area, cropped at the bottom
d=D(); X,Y,H=560,430,190; ox,oy=iso(X/2,Y/2,H)
def s():
    for i in range(4): d.poly(rect(flat(60+i*12,50+i*6,60+i*14),0,0,410,300),W,w=1.6)
    a_photo(d,card((200,190,128),250,180,4),250,180,m=12); a_link(d,card((400,270,140),220,156,-10),220,156); a_quote(d,card((270,330,150),190,132,8),190,132)
crate(d,X,Y,H,16,s,lw=2.4)
T=lambda sx,sy:(sx-600+ox,sy-606+oy)
for sx,sy,fn,w,h,yw,tl,rl in((104,484,a_shot,122,88,-56,36,-10),(236,312,a_vase,122,150,-36,44,12),(124,112,a_quote,172,120,-56,42,-9),(1092,512,a_note,122,142,-34,36,12),(966,318,a_swatch,166,114,-56,40,-12),(1074,116,a_photo,184,134,-36,46,9)):
    fn(d,card(at(*T(sx,sy),500),w,h,yw,tl,rl),w,h)
x,y=ox-600,oy-606
open('box-d-big.svg','w').write(f'<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="832" viewBox="{x:.1f} {y:.1f} 1200 832">\n'+"\n".join(d.o)+'\n</svg>\n')

# 1E indigo box: saves fan out in front of the sun
d=D(); X,Y,H=230,230,96
px,py=iso(X/2,Y/2,H); d.o.append(f'<circle cx="{px:.1f}" cy="{py-134:.1f}" r="126" fill="{SUN}"/>'); d.b+=[(px,py-262)]
def fan(sx,sy,w,h,deg,z=150):
    # upright sheet facing the viewer, turned by deg in screen space
    a=math.radians(deg); 
    def f(u,v):
        u,v=u-w/2,v-h; X2,Y2=u*math.cos(a)-v*math.sin(a),u*math.sin(a)+v*math.cos(a); return at(px+sx+X2,py+sy+Y2,z)
    return f
def s():
    a_note(d,fan(-82,40,120,196,-32),120,196); a_swatch(d,fan(74,40,170,190,29),170,190)
    a_vase(d,fan(-46,70,128,232,-15),128,232); a_link(d,fan(52,70,172,212,14),172,212)
    a_photo(d,fan(0,124,178,226,-2),178,226)
crate(d,X,Y,H,10,s,rim=MID,left=INK,right='#142742',inL='#142742',inR='#0F1F36',floor='#0F1F36',ink='#0F1F36')
d.save('box-e-indigo',14)
