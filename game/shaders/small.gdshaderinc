/* Small things that belong to a kind of ground: pebbles, flowers, low leaves, twigs, cones. They stand where the ground is of that kind, on a square that goes with the eye; each has a distance of its own at which it is there, so that no ring goes with him (grass.gdshaderinc). */
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/land.gdshaderinc"
#include "res://shaders/seed.gdshaderinc"
varying vec3 vCol; varying vec3 vW; varying vec3 vWN;
void vertex(){ vec4 seed=seedOf(INSTANCE_ID,SEED); float part=UV.x, ra=seed.w*6.283, rc=cos(ra), rs=sin(ra); mat2 rot=mat2(vec2(rc,rs),vec2(-rs,rc)); vec3 n=NORMAL; n.xz=rot*n.xz; vWN=n; vec3 pos=VERTEX;
  vec2 c0=uEye.xz, gp=mod(seed.xy*SPAN-c0+SPAN*.5,SPAN)-SPAN*.5+c0; float dist=length(gp-c0), own=SPAN*mix(.22,.49,fract(seed.z*61.+seed.w*17.)), here=1.-smoothstep(own-SPAN*.08,own,dist); vec3 t=vec3(0.,-900.,0.); vCol=vec3(0.); vec2 hc=hAt(gp); here*=smoothstep(.4,.8,bareAt(gp));
  if(here>.01&&inView(gp,hc.r,VIEW_MATRIX,PROJECTION_MATRIX)){ vec4 a4=aoAt(gp);
#ifdef PEBBLES
    vec4 ps=paintAt(gp); float gv=smoothstep(.50,.80,ps.g+(nz(gp*.17)-.5)*.3), ea=smoothstep(.45,.75,ps.r)*step(.86,seed.z), sh=(1.-smoothstep(3.2,4.4,hc.g/1.5))*step(1.-.30*smoothstep(.42,.62,nz(gp*.09+.4)),seed.z)*(1.-max(ps.r,ps.g)); float on=max(max(gv,ea*.9),sh)*here*step(-.5,hc.r)*(1.-step(.5,a4.g)); float sz=(.016+.022*step(.985,seed.z)*sh+.034*pow(seed.w,3.)+.012*seed.z)*on; if(on>=.15){ vec3 q=pos; q.xz=rot*q.xz*vec2(1.25,.95); t=vec3(gp.x,hc.r,gp.y)+q*sz+vec3(0.,sz*.20,0.);
      vCol=mix(vec3(.30,.285,.255),vec3(.60,.565,.50),fract(seed.x*37.)); vCol=mix(vCol,vec3(.42,.31,.22),step(.82,fract(seed.y*53.))*.6); vCol=mix(vec3(.27,.20,.145)*(.8+.6*fract(seed.x*37.)),vCol,max(gv,sh)); vCol*=1.-.45*sh*(1.-smoothstep(.05,.30,hc.r)); vCol*=.66+.48*smoothstep(-.3,.9,NORMAL.y-n.x*.35); vCol*=1.-.34*uWx.x; vCol=mix(vCol,vec3(.88,.91,.95),uWx.y*.8); }
#else
    vec2 hx=vec2(hAt(gp+vec2(.5,0.)).r-hc.r,hAt(gp+vec2(0.,.5)).r-hc.r); Ground g; vec3 base=groundCol(gp,hc.r,hc.g,1./sqrt(1.+dot(hx,hx)*4.),g); float gw=g.grass; vec4 s0=fract(seed*vec4(37.,53.,71.,91.)); float on=0., sz=0.; vec3 ca=base, cb=base, cc=base;
#ifdef FLOWERS
    vec4 ps=paintAt(gp); float dr=nz(gp*.031+.2)*.6+nz(gp*.083)*.4; on=step(.8,gw)*smoothstep(.53,.61,dr)*(1.-.9*uAutumn)*(1.-smoothstep(.2,.6,uWx.y))*(1.-uWinter); float kd=nz(gp*.0137+.55)*3.+s0.x*.5; cb=kd<1.35?vec3(.92,.90,.86):kd<1.75?vec3(.93,.70,.06):kd<2.05?vec3(.42,.40,.80):vec3(.80,.42,.56); cc=vec3(.90,.62,.08); ca=base*vec3(.85,1.05,.8); sz=.17+.11*s0.y; /* spring: wood anemones in white sheets under the trees and at the wood's edge, liverwort blue among them, coltsfoot yellow on open ground */ if(uSpring>.01){ float wd=max(g.L,smoothstep(.04,.20,a4.b)), sw=smoothstep(.40,.50,nz(gp*.055+.7)*.6+nz(gp*.17+.2)*.4), op=step(.8,gw)*smoothstep(.55,.63,dr)*(1.-wd); float so=max(wd*sw,op)*step(-.2,hc.r)*(1.-smoothstep(.25,.6,uWx.y)); bool bl=nz(gp*.09+.31)+s0.x*.12>.60; on=mix(on,so,uSpring); cb=mix(cb,op>wd*sw?vec3(.95,.74,.05):bl?vec3(.30,.36,.86):vec3(.93,.93,.90),uSpring); cc=mix(cc,op>wd*sw?vec3(.90,.52,.05):vec3(.88,.84,.42),uSpring); ca=mix(ca,vec3(.10,.21,.045),uSpring*.7); sz=mix(sz,.135+.075*s0.y,uSpring); }
    cb*=.86+.24*s0.z;
#ifdef WOODS
    /* spring's own: anemones in white sheets over the wood's floor and out from its edge, liverwort blue in between (this row is drawn in spring only) */ { float wd=max(g.L,smoothstep(.03,.16,a4.b)), sw=smoothstep(.40,.50,nz(gp*.055+.7)*.6+nz(gp*.17+.2)*.4); bool bl=nz(gp*.09+.31)+s0.x*.10>.62; on=wd*sw*uSpring*step(-.2,hc.r)*(1.-smoothstep(.25,.6,uWx.y))*(1.-smoothstep(.3,.7,max(ps.r,ps.g))); cb=(bl?vec3(.30,.36,.86):vec3(.93,.93,.90))*(.88+.2*s0.z); cc=vec3(.88,.84,.42); ca=vec3(.10,.21,.045); sz=.125+.075*s0.y; }
#endif
#endif
#ifdef LEAVES
    vec4 ps=paintAt(gp); float ed=smoothstep(.10,.30,ps.r)*(1.-smoothstep(.44,.60,ps.r))+smoothstep(.10,.30,ps.g)*(1.-smoothstep(.44,.60,ps.g)); float wd=g.L*smoothstep(.44,.56,nz(gp*.13+.7)); on=max(ed*step(s0.x,.55)*(1.-g.R),wd*step(s0.x,.8))*(1.-uWinter); vec3 lf=mix(vec3(.135,.235,.060),vec3(.215,.330,.080),s0.y); lf=mix(lf,vec3(.42,.22,.06),uAutumn*.6*step(.4,s0.z)); ca=lf*.55; cb=lf*(1.05+.2*s0.z); cc=lf*1.38; sz=.075+.085*s0.w;
#endif
#ifdef TWIGS
    on=max(g.L,step(.93,s0.y)*step(.05,a4.b))*step(s0.x,.6); ca=mix(vec3(.150,.105,.070),vec3(.270,.215,.165),s0.z); sz=.22+.36*s0.w;
#endif
#ifdef CONES
    on=g.L*step(s0.x,.55); ca=vec3(.17,.095,.05)*(.8+.5*s0.y); cb=vec3(.36,.225,.125)*(.8+.4*s0.y); sz=.036+.022*s0.z;
#endif
    on*=here*(1.-step(.5,a4.g)); if(on>.2){ vec3 q=pos; q.xz=rot*q.xz; float ss=sz*min(1.,on*1.4); t=vec3(gp.x,hc.r,gp.y)+q*ss; t.y+=dot(q.xz*ss,hx)*2.;
#ifdef FLOWERS
      t.xz+=uWind*q.y*ss*(.10+.07*sin(uTime*1.7+gp.x*.62+gp.y*.47));
#endif
      vCol=part<.5?ca:part<1.5?cb:cc; vCol*=1.-.22*uWx.x; vCol=mix(vCol,vec3(.84,.87,.90),uWx.y*.78); }
#endif
  }
  VERTEX=t; vW=t; }
void fragment(){
#ifdef FLAT
  vec3 n=vec3(0.,1.,0.);
#else
  vec3 n=normalize(vWN);
#endif
  NORMAL=normalize((VIEW_MATRIX*vec4(n,0.)).xyz); ALBEDO=vCol; ROUGHNESS=INK; EMISSION=skyLight(vCol,n)*nearNight(vW); FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
void light(){ if(!LIGHT_IS_DIRECTIONAL){ DIFFUSE_LIGHT+=lampAt(LIGHT_COLOR,ATTENUATION,dot(NORMAL,LIGHT),SPECULAR_AMOUNT,vW,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz); } else { vec3 so, s=sunIn(vW,ATTENUATION,so); DIFFUSE_LIGHT+=s*toon(dot(NORMAL,LIGHT))/PI+so/PI; } }
