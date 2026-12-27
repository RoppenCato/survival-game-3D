shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_always, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/waves.gdshaderinc"
global uniform sampler2D uH : filter_linear, repeat_disable; global uniform vec4 NB; global uniform vec3 NS;
uniform sampler2D uF : filter_linear, repeat_disable; uniform vec4 FA; uniform float FS; uniform float uGlint = 1.;
varying vec3 vW; varying float vF;
/* the ground's height under a place and how far off the shore is (metres, under nought on land) */
vec2 landc(vec2 p){ vec2 u=(p-NB.xy)/NB.zw; vec2 f=((p-FA.xy)/FS+.5)/FA.zw; vec2 r=vec2(-20.,160.); if(f.x>=0.&&f.y>=0.&&f.x<=1.&&f.y<=1.){ r=textureLod(uF,f,0.).rg; r.y=-r.y; } vec2 b=min(u,1.-u); float k=smoothstep(.005,.10,min(b.x,b.y)); if(k>0.){ vec2 n=textureLod(uH,((p-NB.xy)/NS.x+.5)/NS.yz,0.).rg; r=mix(r,vec2(n.x,-n.y),n.y>-14.?1.:k*smoothstep(-19.5,-14.,n.y)); } return r; }
float lvl(vec2 p,float t){ vec2 g=landc(p); return level(p,-g.x,g.y,t); }
float nz(vec2 p){ return texture(uN,p).r; }
void vertex(){ vec3 q=VERTEX+vec3(uEye.x,0.,uEye.z); vF=1.-smoothstep(130.,300.,length(q.xz-uEye.xz)); q.y=vF>0.?lvl(q.xz,uTime)*vF:0.; vW=q; VERTEX=q; }
void fragment(){ vec2 p=vW.xz; float t=uTime; vec3 eye=CAMERA_POSITION_WORLD, V=normalize(eye-vW); float dist=length(eye-vW);
  float w1=nz(p*.021+t*vec2(.006,.003)), w2=nz(p*.057-t*vec2(.008,-.006)), w3=nz(p*.19+t*vec2(.016,.012)), w4=nz(p*.41-t*vec2(.021,.015)); { float fw=smoothstep(45.,130.,dist); if(fw>0.){ w3=mix(w3,nz(p*.083+t*vec2(.010,-.007)),fw); w4=mix(w4,nz(p.yx*.131-t*vec2(.012,.010)),fw); } }
  vec2 g0=landc(p); float q=g0.y, lv=level(p,-g0.x,q,t)*vF, dp0=lv-g0.x, depth=mix(dp0,lv-landc(p+(vec2(w2,w3)-.5)*.7).x,smoothstep(.02,.6,dp0));
  if(depth<-.01){ vec2 nu=(p-NB.xy)/NB.zw; if(nu.x>0.&&nu.y>0.&&nu.x<1.&&nu.y<1.) discard; depth=.4; } depth=max(depth,0.);
  float e=.22+dist*.012; vec2 sl=vec2(lvl(p+vec2(e,0.),t),lvl(p+vec2(0.,e),t))*vF-lv; sl/=e;
  vec3 shal=vec3(.245,.560,.500), mid=vec3(.060,.280,.330), deep=vec3(.020,.110,.180); float dd=depth+(w2-.5)*.7; vec3 col=mix(shal,mid,smoothstep(.25,1.5,dd)); col=mix(col,deep,smoothstep(1.6,5.0,dd)); col*=mix(.92,1.10,step(.53,w1*.5+w2*.5)); col=mix(col,col*1.22,step(.60,w2*.45+w3*.55)*.6);
  /* the light through a wave's top, and the shade in its hollow */ col=mix(col,vec3(.110,.400,.390),clamp(lv*1.7,0.,.55)*smoothstep(.3,1.4,depth)); col*=1.+clamp(lv,-.3,.3)*.55;
  vec3 n=normalize(vec3((w3-.5)*.42+(w4-.5)*.30-sl.x*1.15,1.,(w2-.5)*.38+(nz(p.yx*.33+t*.02)-.5)*.26-sl.y*1.15)); n=normalize(mix(n,vec3(0.,1.,0.),smoothstep(12.,220.,dist)*.80)); float fr=pow(1.-max(dot(n,V),0.),4.), light=mix(1.,.30,uNight); col*=light*mix(vec3(1.),uSunC,.35);
  vec3 rv=reflect(-V,n); rv.y=abs(rv.y); vec3 sky=airCol(rv,mix(uHor,uTop,mix(.10,.62,smoothstep(.05,.6,rv.y)))); col=mix(col,sky,clamp(fr*.78,0.,.72));
  vec3 r=reflect(-V,n); float sp=max(dot(r,uSunD),0.), gk=uGlint; col+=uSunC*(smoothstep(.990,.995,sp)*.80+pow(sp,60.)*.20)*(1.-uNight*.55)*gk;
  /* the way of light over the sea to a low sun or a moon */ { vec2 hv=normalize(-V.xz), hs=normalize(uSunD.xz+vec2(.00001)); float al=max(dot(hv,hs),0.), low=1.-smoothstep(.10,.62,uSunD.y), wy=pow(al,mix(70.,24.,low)), core=pow(al,mix(700.,220.,low)); float g1=nz(vec2(p.x*.9+p.y*.2,p.y*.9)*.62+t*vec2(.05,-.035)), g2=nz(p.yx*.23-t*vec2(.022,.03)), far=smoothstep(60.,420.,dist); float s1=mix(g1*.6+g2*.4,.5+(g2-.5)*1.2,far); float gl=smoothstep(.70-.24*wy-.10*core,.76-.22*wy,s1)*wy; gl=max(gl,core*far*.55); col+=uSunC*gl*mix(.30,1.05,low)*gk*smoothstep(4.,26.,dist)*(1.-uNight*.45); }
  /* a wave near the shore: it whitens along its front, falls over, and leaves a net of foam that thins out behind it */
  float u=surfU(p,q,t), ex=surfE(p,t), near=smoothstep(8.,3.2,q)*smoothstep(.30,.78,ex), tx=w4*.6+nz(p*.93+t*vec2(.03,-.02))*.4;
  float front=smoothstep(.09,.20,u)*(1.-smoothstep(.27,.44,u)); float brk=smoothstep(.46,.60,front*near*.62*smoothstep(.02,.13,depth)+(tx-.5)*.75+.10*near)*step(.02,front*near);
  float net=(1.-smoothstep(.012,.050,abs(tx-.5)))*smoothstep(.24,.36,u)*(1.-smoothstep(.40,.98,u))*smoothstep(6.5,2.5,q)*smoothstep(.2,.7,ex)*.75;
  float up=smoothstep(0.,.09,u)*(1.-smoothstep(.24,.42,u)), edge=0.; if(q<3.4&&depth<.2){ vec2 gs=(vec2(lvl(p+vec2(.25,0.),t)-landc(p+vec2(.25,0.)).x,lvl(p+vec2(0.,.25),t)-landc(p+vec2(0.,.25)).x)-dp0)*4.; float far=depth/clamp(length(gs),.035,.3)+(w4-.5)*.45; edge=(1.-smoothstep(.12+.14*up,.24+.34*up,far))*smoothstep(3.4,1.2,q)*mix(.55*smoothstep(.40,.56,tx),1.,up); }
  float cap=smoothstep(.24,.34,lv+(tx-.5)*.30)*smoothstep(2.5,4.,depth)*step(.52,w3)*.5*(1.-smoothstep(60.,170.,dist)), f=max(max(brk,net),max(edge,cap));
  col=mix(col,vec3(.93,.95,.90)*light*mix(vec3(1.),uSunC,.35),f*.92); float a=mix(.22,.97,smoothstep(.0,2.1,sqrt(depth*.55)*1.7)); a=mix(a,1.,smoothstep(3.,5.5,depth)); a=max(a,fr*.7*smoothstep(0.,.12,depth)); a=max(a,f*.92);
  float fg=(1.-exp(-uFogD*uFogD*dist*dist))*.94; col=mix(col,airCol(-V,uFogC),fg); a=mix(a,1.,fg); ALBEDO=col; ALPHA=a; }
