"""Small isometric drawing kit shared by draw.py and draw_box.py."""
import math, os
INK,SOFT,SUN='#1D3557','#A9B4C2','#D8402A'
W,P1,P2,P3='#FFFFFF','#FAF7F1','#F5F0E6','#E9E3D6'
C,S=math.cos(math.pi/6),.5
def iso(x,y,z=0): return ((x-y)*C,(x+y)*S-z)
class D:
    def __init__(s): s.o=[];s.b=[]
    def poly(s,pts,fill='none',stroke=INK,w=1.4,close=True,extra=''):
        q=[iso(*p) for p in pts]; s.b+=q
        s.o.append(f'<path d="M{"L".join(f"{a:.1f} {b:.1f}" for a,b in q)}{"Z" if close else ""}" fill="{fill}" stroke="{stroke}" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="round" {extra}/>')
    def line(s,*p,**k): s.poly(p,close=False,**k)
    def ring(s,a,b,fill):
        f=lambda ps:"M"+"L".join("%.1f %.1f"%iso(*p) for p in ps)+"Z"
        s.b+=[iso(*p) for p in a]
        s.o.append(f'<path d="{f(a)}{f(b)}" fill="{fill}" fill-rule="evenodd" stroke="{INK}" stroke-width="1.4" stroke-linejoin="round"/>')
    def box(s,x,y,z,X,Y,Z,top=W,left=P1,right=P2):
        s.poly([(x,Y,z),(X,Y,z),(X,Y,Z),(x,Y,Z)],left)
        s.poly([(X,y,z),(X,Y,z),(X,Y,Z),(X,y,Z)],right)
        s.poly([(x,y,Z),(X,y,Z),(X,Y,Z),(x,Y,Z)],top)
    def save(s,n,pad=6):
        xs=[p[0] for p in s.b];ys=[p[1] for p in s.b]
        x,y=min(xs)-pad,min(ys)-pad;w,h=max(xs)-x+pad,max(ys)-y+pad
        open(n+'.svg','w').write(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w:.0f}" height="{h:.0f}" viewBox="{x:.1f} {y:.1f} {w:.1f} {h:.1f}">\n'+"\n".join(s.o)+'\n</svg>\n');print(n,round(w),round(h))
# a plane maps local (u right, v down) to 3D
def flat(x,y,z): return lambda u,v:(x+u,y+v,z)          # lying down
def wallR(x,y,z): return lambda u,v:(x+u,y,z-v)          # on a y=const wall
def wallL(x,y,z): return lambda u,v:(x,y-u,z-v)          # on an x=const wall
def rect(f,u,v,U,V): return [f(u,v),f(U,v),f(U,V),f(u,V)]
def rrect(f,u,v,U,V,r,n=7):
    o=[]
    for cx,cy,a in((U-r,v+r,-90),(U-r,V-r,0),(u+r,V-r,90),(u+r,v+r,180)):
        for i in range(n+1):
            t=math.radians(a+90*i/n);o.append(f(cx+r*math.cos(t),cy+r*math.sin(t)))
    return o
def circ(f,u,v,r,a=0,b=360,n=40): return [f(u+r*math.cos(math.radians(a+(b-a)*i/n)),v+r*math.sin(math.radians(a+(b-a)*i/n))) for i in range(n+1)]
def photo(d,f,w,h,m=7,sun=True):
    d.poly(rect(f,0,0,w,h),W); i=(m,m,w-m,h-m)
    d.poly(rect(f,*i),P1,w=1)
    iw,ih=w-2*m,h-2*m
    if sun: d.poly(circ(f,m+iw*.68,m+ih*.36,min(iw,ih)*.17),SUN,'none')
    p=lambda a,b:f(m+iw*a,m+ih*b)
    d.poly([p(0,.72),p(.28,.36),p(.5,.66),p(.64,.52),p(1,.86),p(1,1),p(0,1)],'#DDE3EA',w=1)
    d.poly([p(0,.86),p(.2,.74),p(.55,1),p(0,1)],INK,w=1)
def quote(d,f,w,h):
    d.poly(rect(f,0,0,w,h),P2)
    for k in(0,15):
        d.poly(circ(f,20+k,22,4.5),INK,'none'); d.line(f(15.8+k,21),f(17+k,15),f(22+k,11),w=1.8)
    for i,l in enumerate((.82,.7,.45)): d.line(f(15,42+i*13),f(w*l,42+i*13),stroke=SOFT,w=1.6)
def page(d,f,w,h):
    d.poly(rect(f,0,0,w,h),W); d.line(f(0,15),f(w,15),w=1)
    for i in range(3): d.poly(circ(f,9+i*9,7.5,2.2),W,w=1)
    d.poly(rect(f,10,25,w*.5,h-10),'#DDE3EA',w=1)
    for i,l in enumerate((.9,.82,.88,.7)): 
        if 29+i*12<h-8: d.line(f(w*.58,29+i*12),f(w*l,29+i*12),stroke=SOFT,w=1.6)
def tray(d,x,y,z,X,Y,Z,t=6,inside=None,rim=W,left=P1,right=P2):
    d.poly([(x+t,y+t,z),(x+t,Y-t,z),(x+t,Y-t,Z),(x+t,y+t,Z)],P3)
    d.poly([(x+t,y+t,z),(X-t,y+t,z),(X-t,y+t,Z),(x+t,y+t,Z)],P2)
    d.poly([(x+t,y+t,z),(X-t,y+t,z),(X-t,Y-t,z),(x+t,Y-t,z)],W)
    if inside: inside()
    d.poly([(x,Y,z),(X,Y,z),(X,Y,Z),(x,Y,Z)],left)
    d.poly([(X,y,z),(X,Y,z),(X,Y,Z),(X,y,Z)],right)
    d.ring([(x,y,Z),(X,y,Z),(X,Y,Z),(x,Y,Z)],[(x+t,y+t,Z),(X-t,y+t,Z),(X-t,Y-t,Z),(x+t,Y-t,Z)],rim)

