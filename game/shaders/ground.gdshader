shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_back;
#define OWN_LAND
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/frost.gdshaderinc"
#include "res://shaders/land.gdshaderinc"
#include "res://shaders/lays.gdshaderinc"
#include "res://shaders/waves.gdshaderinc"
varying vec3 vW; varying float vCo; varying vec3 vNo;
/* the flat square lifted to the ground: each corner is a point of the height's own grid; the skirt hangs a little under it */
vec2 hx(ivec2 i){ return texelFetch(uH,clamp(i,ivec2(0),ivec2(NS.yz)-1),0).rg; }
void vertex(){ vec3 q=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; ivec2 i=min(ivec2(round((q.xz-NB.xy)/NS.x)),ivec2(NS.yz)-1); int m=int(UV.y+.5); vec2 h=hx(i); q.xz=NB.xy+vec2(i)*NS.x; q.y=h.r; if(UV.x>0.) q.y-=UV.x*(.35*UV.y*NS.x+.2+max(max(abs(h.r-hx(i-ivec2(m,0)).r),abs(h.r-hx(i+ivec2(m,0)).r)),max(abs(h.r-hx(i-ivec2(0,m)).r),abs(h.r-hx(i+ivec2(0,m)).r)))); /* on steep land deeper: the sky showed through the seams */ vNo=normalize(vec3(hx(i-ivec2(m,0)).r-hx(i+ivec2(m,0)).r,2.*NS.x*UV.y,hx(i-ivec2(0,m)).r-hx(i+ivec2(0,m)).r)); vW=q; vCo=h.g; VERTEX=q-MODEL_MATRIX[3].xyz; NORMAL=vNo; }
/* a great wall seen from some way off: buttresses that catch the light, ledges with the shadow under them, cracks running down, and smaller ones between. u: along the wall. x: how light, y: how much is shadow */
vec2 crag(float u,float h){ float v=nz(vec2(u*.019,h*.0060)+.13)*.65+nz(vec2(u*.055,h*.020))*.35, m=nz(vec2(u*.013,h*.009)+.41);
  float s=h/9.+(m-.5)*5.+(nz(vec2(u*.07,h*.03))-.5)*.7, f=fract(s), on=smoothstep(.42,.56,nz(vec2(u*.021,floor(s)*.173)+.27)), s2=h/3.1+(m-.5)*9.+(nz(vec2(u*.13,h*.05)+.6)-.5)*.9, f2=fract(s2), on2=smoothstep(.46,.60,nz(vec2(u*.047,floor(s2)*.231)+.71));
  float under=smoothstep(.62,.90,f)*(1.-smoothstep(.90,.93,f))*on, lip=smoothstep(.93,.95,f)*on+(1.-smoothstep(.0,.10,f))*on, under2=smoothstep(.60,.88,f2)*(1.-smoothstep(.88,.93,f2))*on2;
  float q=abs(nz(vec2(u*.037+(m-.5)*.25,h*.0085)+.2)-.5), q2=abs(nz(vec2(u*.105+(m-.5)*.4,h*.030)+.55)-.5), crack=1.-smoothstep(.004,.020,q), crack2=1.-smoothstep(.004,.026,q2);
  return vec2(clamp(smoothstep(.36,.64,v)+lip*.30,0.,1.),max(max(under*.75,crack*.85),max(under2,crack2)*.42)); }
/* stones laid in the ground, each with a shade of its own and dark earth between them. big: metres to a stone; square: flagstones with straight sides, else round cobbles. gives which way each leans, and how much is stone */
vec3 laid(inout vec3 c,vec2 p,float big,float square,float w,float moss){ vec2 q=p/big; q+=(vec2(nz(p*.043),nz(p*.043+.5))-.5)*1.4; vec2 i=floor(q), f=q-i, best=vec2(0.), id=vec2(0.); float a=9., b=9.;
  for(int y=-1;y<=1;y++) for(int x=-1;x<=1;x++){ vec2 g=vec2(float(x),float(y)), h=lots(i+g), r=g+.5+(h-.5)*mix(.74,.46,square)-f; float d=mix(length(r),max(abs(r.x),abs(r.y)),square); if(d<a){ b=a; a=d; best=r; id=h; } else if(d<b) b=d; }
  float px=length(fwidth(p/big)), sharp=1.-smoothstep(.30,.85,px), st=smoothstep(.05,.13+px,b-a);
  vec3 s=mix(vec3(.262,.246,.224),vec3(.448,.426,.388),id.x)*(.90+.20*nz(p*1.9)); s=mix(s,vec3(.352,.300,.236),step(.80,id.y)*.7); vec3 e=mix(vec3(.140,.108,.070),vec3(.150,.200,.062),moss);
  c=mix(c,mix(mix(e,s,.80),mix(e,s*(1.08-.42*a),st),sharp),w); return vec3(-best*st*sharp*mix(1.15,.45,square)*w,st); }
/* how the ground leans there, out of the heights themselves and not out of the net it is drawn with: on steep land the net's great corners showed as white teeth and flakes in the snow (the north) */
vec3 leans(vec2 p,float dd){ float s=dd<70.?1.:dd<160.?2.:dd<340.?4.:8.; vec2 q=(p-NB.xy)/(NS.x*s), i=floor(q), f=q-i; ivec2 k=ivec2(i)*int(s); int d=int(s);
  float a=hx(k).r, b=hx(k+ivec2(d,0)).r, c=hx(k+ivec2(0,d)).r, e=hx(k+ivec2(d,d)).r;
  vec2 g0=vec2(b-hx(k-ivec2(d,0)).r,c-hx(k-ivec2(0,d)).r), g1=vec2(hx(k+ivec2(2*d,0)).r-a,e-hx(k+ivec2(d,-d)).r), g2=vec2(e-hx(k+ivec2(-d,d)).r,hx(k+ivec2(0,2*d)).r-a), g3=vec2(hx(k+ivec2(2*d,d)).r-c,hx(k+ivec2(d,2*d)).r-b);
  vec2 g=mix(mix(g0,g1,f.x),mix(g2,g3,f.x),f.y)/(2.*s*NS.x); return normalize(vec3(-g.x,1.,-g.y)); }
void fragment(){ vec3 n=normalize(vNo); vec2 p=vW.xz; if(uFellT>-.5) n=leans(p,-VERTEX.z); Ground g; vec3 c=groundCol(p,vW.y,vCo,n.y,g); vec3 gl=vec3(0.); float dd=-VERTEX.z; vec3 em=vec3(0.);
  float wall=g.S*(1.-smoothstep(.62,.84,n.y))*mix(.40,1.,smoothstep(16.,60.,dd));
  if(wall>.02){ float ax=smoothstep(.38,.62,abs(n.x)/(abs(n.x)+abs(n.z)+.0001)); vec2 k=ax<.02?crag(p.x,vW.y):ax>.98?crag(p.y,vW.y):mix(crag(p.x,vW.y),crag(p.y,vW.y),ax);
    vec3 st=mix(vec3(.222,.222,.232),vec3(.392,.374,.344),k.x)*(.90+.20*g.J.z); st=mix(st,vec3(.190,.240,.085),smoothstep(.52,.70,g.J.x)*(uFellT<-.5?.50:.08)*(1.-k.y)); st*=mix(vec3(1.),vec3(.40,.42,.50),k.y); c=mix(c,st*mix(vec3(1.),vec3(.44,.50,.66),aoAt(p).r*.8),wall); }
  if(g.K>.01){ vec3 l=laid(c,p,.36,0.,g.K,smoothstep(.55,.72,g.J.x)*(1.-smoothstep(.0,.35,paintAt(p).r))); gl.xz+=l.xy; } if(g.F>.01){ vec3 l=laid(c,p,.92,1.,g.F,smoothstep(.55,.72,g.J.x)); gl.xz+=l.xy; }
  if(uFellT>-.5){ float gr=dot(c,vec3(.30,.50,.20)); c=mix(c,gr*vec3(1.04,.99,.95),.62); }   /* what shows through the snow is brown and grey, not green */
  float g0=(1.-g.E)*(1.-g.G)*(1.-g.R)*(1.-g.S)*(1.-g.L)*(1.-g.K)*(1.-g.F); if(dd<55.){ vec4 s;
    if(g0>.02){ s=shA(0.,p/2.3); lay(c,s,g0,vec3(.16,.30,.07),vec3(.50,.47,.20),.62); gl.xz+=(s.ba*2.-1.)*g0*.5; }
    if(g.E>.02){ vec4 ps=paintAt(p); float ru=ps.r+(g.J.y-.5)*.16, r2=(1.-smoothstep(.0,.10,abs(ru-.80)))*smoothstep(.3,.6,g.J.x+.2); c*=1.-.16*r2*g.E; s=shA(1.,p/2.9); lay(c,s,g.E,vec3(.60,.48,.26),vec3(.40,.375,.335),.95); gl.xz+=(s.ba*2.-1.)*g.E; }
    if(g.G>.02){ s=shA(2.,p/1.7); lay(c,s,g.G,vec3(.30,.32,.36),vec3(.43,.30,.20),.80); gl.xz+=(s.ba*2.-1.)*g.G; }
    if(g.L>.02){ s=shA(4.,p/2.4); lay(c,s,g.L,vec3(.150,.240,.050),mix(vec3(.350,.215,.095),vec3(.50,.24,.05),uAutumn),.95); gl.xz+=(s.ba*2.-1.)*g.L; }
    if(g.R>.02){ s=shA(3.,p/3.1); lay(c,s,g.R,vec3(.34,.30,.27),vec3(.82,.70,.58),.90); gl.xz+=(s.ba*2.-1.)*g.R;
      vec2 rd=vec2(.86,.51); float ph=dot(p,rd)*36.+texture(uN,p*.043).r*60.+texture(uN,p*.19).r*9., fw=1.-smoothstep(.5,1.6,fwidth(ph)), rk=g.R*fw*smoothstep(.46,.60,g.J.x*.55+g.J.z*.45)*smoothstep(-1.4,-.4,vW.y); c*=1.+.10*sin(ph)*rk; gl.xz+=rd*cos(ph)*.22*rk;
      float wh=.47+(g.J.x-.5)*.34, wr=(1.-smoothstep(.05,.13,abs(vW.y-wh)))*smoothstep(.40,.54,g.J.y)*smoothstep(.80,.92,n.y)*g.R; /* on a steep bank it was drawn out into a row of strokes */ if(wr>.02){ s=shA(6.,p/2.0); s.g=.5+(s.g-.5)*step(.35,wr+.35*s.r); lay(c,s,smoothstep(.1,.5,wr),vec3(.150,.105,.050),vec3(.62,.50,.28),.9); gl.xz+=(s.ba*2.-1.)*wr*step(.2,abs(s.g-.5)); } }
    if(g.S>.02){ vec3 q=vW; float be=(q.y+.17*q.x-.11*q.z)/1.7+(texture(uN,q.xz*.016).r-.5)*3.2+(texture(uN,vec2(q.x+q.z,q.y)*.11).r-.5)*.55, f=fract(be), st=1.-smoothstep(.72,.93,n.y), aw=fwidth(be), wv=.5+g.J.z; float px=length(fwidth(vW)), per=aw/max(px,.00001), me=min(f,1.-f)/max(per,.02); st*=smoothstep(.16,.34,per); float li=(1.-smoothstep(.0,.055*wv+px,me))*st*smoothstep(.30,.48,g.J.y), lip=smoothstep(.72,.95,f)*(1.-smoothstep(.95,1.,f))*st; stoneLay(c,gl,q,n,.27,g.S,false); c*=1.+.30*lip*g.S; c=mix(c,uFellT<-.5?vec3(.150,.225,.055)*(.7+.7*g.J.z):vec3(.60,.68,.80) /* in the north snow lies on the ledges, no moss */,g.S*lip*smoothstep(.44,.56,g.J.x)*.85); c*=1.-.62*li*g.S; gl.y+=(lip*1.2-smoothstep(.0,.05,f)*(1.-smoothstep(.05,.28,f))*.7)*st*g.S; }
    gl*=1.-smoothstep(24.,54.,dd); }
  /* the sand the waves have just left: dark as far as they reach, and shining while it drains */
  if(vCo<5.&&vW.y<.6&&seaIce<.5){ /* the sand the last waves reached is dark; just after one it shines, and a thin line of froth is left where it stopped */
    float w0=surfW(p,0.,uTime), n0=floor(w0), u=w0-n0, was=.32*(max(surfE(p,n0-1.),surfE(p,n0-2.))-.27), top=.32*(surfE(p,n0)-.27), hi=max(max(was,u>.28?top:0.),.13)+(nz(p*1.1)-.5)*.02, wet=1.-smoothstep(hi,hi+.035,vW.y), run=u<.28?mix(.15,1.,u/.28):exp(-(u-.28)*2.6), sh=(1.-smoothstep(hi-.035,hi-.005,vW.y))*run; vec3 vv=normalize(CAMERA_POSITION_WORLD-vW); c*=mix(vec3(1.),vec3(.60,.62,.68),wet); em+=uHor*sh*(.05+.55*pow(1.-max(vv.y,0.),3.));
    float sl=max(sqrt(max(0.,1.-vNo.y*vNo.y))/max(vNo.y,.3),.03), ld=u>.30?abs(vW.y-top-.004)/sl:9., le=u>.30?1.-smoothstep(.30,.95,u):0., l2=abs(vW.y-.32*(surfE(p,n0-1.)-.27)-.004)/sl; le*=smoothstep(.42,.60,nz(p*1.7+n0*.3)); float br=smoothstep(.40,.58,nz(p*6.3+n0*.7)), fo=max((1.-smoothstep(.012,.034,ld))*le,(1.-smoothstep(.008,.026,l2))*.35*(1.-u)*smoothstep(.5,.66,nz(p*1.7+n0*.3-.3)))*br; c=mix(c,vec3(.80,.82,.78),fo*.85); }
  vec3 wn=normalize(n+gl*.62); float op=0.;
  if(uWx.x+uWx.y>.002){ vec4 ps=paintAt(p); op=weatherOn(c,vW,wn,.36,(uFellT<-.5?1.:smoothstep(.50,.68,n.y+(g.J.x-.5)*.30+(g.J.y-.5)*.22))*.96*(1.-.55*smoothstep(.35,.8,ps.r+(g.J.y-.5)*.4))*max(smoothstep(.02,.30,vW.y+(g.J.x-.5)*.2),smoothstep(.3,.8,seaIce)*step(-.05,vW.y)));
    /* puddles in the paths and the hollows, the sky in them and the rings of the drops going out */
    if(uWx.x>.25&&vW.y>.55&&vCo>4.&&dd<90.){ float pa=max(ps.r,ps.g), pn=nz(p*.107+.37)*.62+nz(p*.31)*.38, pu=smoothstep(.555,.585,pn+(uWx.x-1.)*.12)*smoothstep(.45,.75,pa)*smoothstep(.975,.992,n.y)*op;
      if(pu>.01){ vec3 vv=normalize(CAMERA_POSITION_WORLD-vW); float ri=0.; if(uWx.w>.02&&dd<26.){ for(int k=0;k<2;k++){ vec2 gg=p*(3.1+float(k)*1.7)+float(k)*7.3, id=floor(gg); float r1=fract(sin(dot(id,vec2(127.1,311.7))+float(k))*43758.5), tt=uTime*(1.1+r1)+r1*9., cc=floor(tt), f=tt-cc; float r2=fract(sin(dot(id+cc,vec2(269.5,183.3)))*43758.5), r3=fract(r2*57.); if(r2<uWx.w){ float d=length(fract(gg)-.5-(vec2(r2,r3)-.5)*.4); ri+=(1.-smoothstep(.0,.07,abs(d-f*.42)))*(1.-f); } } }
        float fr=.16+.84*pow(1.-max(vv.y,0.),3.); c=mix(c,c*.42,pu); em+=mix(uTop,uHor,.55+.45*pow(1.-max(vv.y,0.),2.))*pu*(fr*.50+ri*.22); wn=normalize(mix(wn,vec3(0.,1.,0.),pu)); } } } NORMAL=normalize((VIEW_MATRIX*vec4(wn,0.)).xyz); ALBEDO=c; ROUGHNESS=0.; EMISSION=em+roofed(skyLight(c,wn)*nearNight(vW),roomAt(vW,wn).x); if(op>0.) EMISSION+=wetShine(VIEW,NORMAL,wn.y,op*(1.-.85*g.S)); FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
void light(){ if(!LIGHT_IS_DIRECTIONAL){ DIFFUSE_LIGHT+=lampAt(LIGHT_COLOR,ATTENUATION,dot(NORMAL,LIGHT),SPECULAR_AMOUNT,vW,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz); } else { vec3 so, s=sunIn(vW,ATTENUATION,so); DIFFUSE_LIGHT+=s*toon(dot(NORMAL,LIGHT))/PI+so/PI; } }
