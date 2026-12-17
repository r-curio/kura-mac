// The box at rest holds everything. Hovering lifts the three prints out; leaving lets them settle back.
// Each print is a spring from 0 (in the box) to 1 (the approved pose), so it can be interrupted at any point.
const LIFT={
  'Quote':{home:inBox(94,73,33,{yaw:1.5,phi:24}),up:.11,down:0},
  'Chair':{home:inBox(139,74,36,{yaw:-2,phi:62}),up:.055,down:.05},
  '念':{home:inBox(52,75,39,{yaw:2.5,phi:118}),up:0,down:.1},
}
class HoverBox{
  constructor(){this.over=false;this.since=9;this.t=0;this.s={};for(const k in LIFT)this.s[k]={x:0,v:0}}
  hover(on){if(on!=this.over){this.over=on;this.since=0}}
  jump(){for(const k in this.s)this.s[k]={x:+this.over,v:0};this.since=9;this.frozen=true}
  get still(){return this.frozen||(!this.over&&this.since>.3&&Object.values(this.s).every(s=>s.x<.0005&&Math.abs(s.v)<.005))}
  step(d){this.frozen=false;for(let n=Math.ceil(d/.004),h=d/n,i=0;i<n;i++){this.since+=h;this.t+=h
    for(const k in this.s){const s=this.s[k],ready=this.since>=(this.over?LIFT[k].up:LIFT[k].down),to=ready?+this.over:+!this.over
      const K=this.over?44:52,c=this.over?10.4:14.6 // up: a hair of overshoot. down: none, paper cushions on air
      s.v+=(K*(to-s.x)-c*s.v)*h;s.x+=s.v*h;if(s.x<0){s.x=0;s.v=Math.max(0,s.v)}}}}
  pose(it){const L=LIFT[it.id];if(!L)return it.rest
    const {x,v}=this.s[it.id],a=L.home,b=it.rest,side=smooth((x-.12)/.88),o={phi:b.phi,inside:x<.5} // straight up past the rim first, then out
    o.s=[mix(a.s[0],b.s[0],side),mix(a.s[1],b.s[1],x)]
    for(const n of ['yaw','tilt','roll','a0','a1'])o[n]=mix(a[n],b[n],side)
    const drag=clamp(v*5.5,-16,16)*Math.min(1,x*5),sg=Math.sign(b.a0-b.a1);o.a0+=sg*drag;o.a1-=sg*drag // air bends the sheet against its motion
    const f=clamp(x)**3,w=2*Math.PI*(this.t/5+it.bob[1]);o.s[1]+=it.bob[0]*.7*Math.sin(w)*f;o.roll+=1.4*Math.cos(w)*f;o.a0+=2.5*Math.sin(w+.8)*f;o.a1-=2.5*Math.sin(w+.8)*f
    return o}
  draw(id='h'){return drawBox(it=>this.pose(it),id)}
}
