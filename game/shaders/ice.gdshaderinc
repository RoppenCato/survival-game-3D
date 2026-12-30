/* Winter's ice on the sea, and with FRESH on the lakes and the river: the same sum as src/ice.gd. Snowed and white where it is thick, blue and clear where it is thin, with cracks and air in it,
   white ridges winding over it, seams where it has opened and frozen again; at its edge it lies in plates, and a hole is a hole */
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/frost.gdshaderinc"
#include "res://shaders/deep.gdshaderinc"
uniform sampler2D uLat : filter_nearest, repeat_enable; uniform vec4 uHole[12]; uniform int uHoles=0;
varying vec3 vW;
#ifdef FRESH
varying float vB; /* on a river: how far from its middle to its bank, 0 to 1 (land.gd, _river); nought on a lake */
#endif
float nz(vec2 p){ return texture(uN,p).r; }
float vn(vec2 q,ivec2 o){ vec2 f=floor(q), u=q-f; u=u*u*(3.-2.*u); ivec2 i=ivec2(f)+o; return mix(mix(texelFetch(uLat,i&ivec2(127),0).r,texelFetch(uLat,(i+ivec2(1,0))&ivec2(127),0).r,u.x),mix(texelFetch(uLat,(i+ivec2(0,1))&ivec2(127),0).r,texelFetch(uLat,(i+ivec2(1,1))&ivec2(127),0).r,u.x),u.y); }
/* the noise lies on a bent and turned grid, so that nothing in the ice runs along the map's own lines */
vec2 bent(vec2 p){ float u=p.x*.8480-p.y*.5299, v=p.x*.5299+p.y*.8480; return vec2(u+7.*sin(v*.047+1.3)+3.1*sin(v*.131+.4)+1.2*sin(v*.37),v+6.4*sin(u*.053+4.1)+2.7*sin(u*.149+2.2)+1.1*sin(u*.41)); }
float ridgeAt(vec2 p){ p=bent(p); float r=clamp(1.-abs(vn(p/21.,ivec2(0))-.5)/.12,0.,1.); return r*r*(3.-2.*r); }
/* x how thick, y the ridge there, z how far off land is, in tiles */
vec3 iceAt(vec2 p){ float d=offAt(p)/1.5; if(d>112.) return vec3(0.,0.,d); p=bent(p); float base=1.-.70*smoothstep(5.,38.,d), rg=clamp(1.-abs(vn(p/21.,ivec2(0))-.5)/.12,0.,1.), r3=rg*rg*(3.-2.*rg), th=base+.62*r3*(1.-base); if(d>5.) th-=.32*(vn(p/45.,ivec2(31,17))-.5)*smoothstep(5.,11.,d);
  if(base<.5&&rg<.9) th*=1.-smoothstep(.75,.80,vn(vec2(p.x/33.,p.y/14.85),ivec2(67,5)))*(1.-smoothstep(0.,.9,rg)); return vec3(clamp(th*(1.-smoothstep(100.,112.,d)),0.,1.)*uIce,r3,d); }
/* plates: how far to the nearest seam between two of them (in their own measure), and a number of its own for each */
vec2 plates(vec2 q){ vec2 i=floor(q), f=q-i; float a=9., b=9.; vec2 id=vec2(0.); for(int y=-1;y<=1;y++) for(int x=-1;x<=1;x++){ vec2 g=vec2(float(x),float(y)), h=lots(i+g); float d=dot(g+h*.86-f,g+h*.86-f); if(d<a){ b=a; a=d; id=i+g; } else b=min(b,d); } return vec2((sqrt(b)-sqrt(a))*.5,lots(id+vec2(71.,13.)).x); }
void vertex(){
#ifdef FRESH
  vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vB=CUSTOM0.w;
#else
  vec3 q=VERTEX+vec3(uEye.x,0.,uEye.z); float far=length(q.xz-uEye.xz); q.y=far<420.?.07+.15*ridgeAt(q.xz)*smoothstep(3.,8.,offAt(q.xz)/1.5):.07; vW=q; VERTEX=q;
#endif
  NORMAL=vec3(0.,1.,0.); }
void fragment(){ vec2 p=vW.xz; vec3 V=uEye-vW; float dist=length(V), px=length(fwidth(p)), th, r3=0., d=9.; V/=dist; vec3 n=vec3(0.,1.,0.);
#ifdef FRESH
  float run=length(UV); th=mix(1.-.54*smoothstep(.5,1.9,UV2.x)-.16*(vn(p/9.,ivec2(3,90))-.5),.36+.12*(vn(p/6.,ivec2(3,90))-.5),smoothstep(.10,.35,run)); th*=uIce; d=UV2.x<.25?1.:9.;
#else
  vec3 I=iceAt(p); th=I.x; r3=I.y; d=I.z;
#endif
  float hm=9.; for(int i=0;i<uHoles;i++){ vec2 o=p-uHole[i].xy; float l=length(o); if(l>4.) continue; float a=atan(o.y,o.x), ka=(a+3.14159)*1.7507, kf=floor(ka), t1=(ka-kf)*.5712, r1=.78+.36*fract(sin(kf*78.23+uHole[i].x)*43.7), r2=.78+.36*fract(sin(mod(kf+1.,11.)*78.23+uHole[i].x)*43.7), r=uHole[i].z*r1*r2*.5406/(r1*sin(t1)+r2*sin(.5712-t1))*mix(.6,1.,clamp(uHole[i].w*5.,0.,1.)); if(l<r) discard; hm=min(hm,l-r); }
  if(th<.10) discard; float thin=1.-smoothstep(.14,.36,th), near=1.-smoothstep(30.,80.,dist);
  vec2 wp=vec2(nz(p*.043),nz(p*.043+.37))-.5; vec2 pl=plates(p/2.1+wp*.55);
  /* its edge: plates that have come apart */ float gap=(1.-smoothstep(.10,.27,th))*.16; if(pl.x<gap||pl.y<(1.-smoothstep(.10,.20,th))*.55-.02) discard; float lip=(1.-smoothstep(gap,gap+.035+px*.5,pl.x))*thin;
  /* the snow on it: whole where it is thick, blown into streaks and drifts where it is not */
  vec2 w=vec2(.80,.60), q=vec2(dot(p,w),dot(p,vec2(-w.y,w.x))); float dr=nz(q*vec2(.0115,.047)+wp*.10)*.62+nz(q*vec2(.043,.21))*.38, fine=nz(p*.61);
  float sn=smoothstep(.47,.60,th*.86+(dr-.5)*1.15+(fine-.5)*.16); sn=max(sn,(1.-smoothstep(1.4,3.2,d)));
#ifdef FRESH
  sn=max(sn,smoothstep(.62,.86,abs(vB)+(fine-.5)*.34)); /* a river's banks have let their snow down on it */
#endif
  float rb=r3*smoothstep(3.,8.,d); sn=max(sn,smoothstep(.30,.62,rb+(fine-.5)*.55)); /* some plates carry snow */ sn=max(sn,thin*smoothstep(.55,.75,pl.y+(fine-.5)*.5)*smoothstep(gap+.02,gap+.10,pl.x+(fine-.5)*.06)); sn*=smoothstep(.0,.05,hm+.02);
  /* the ice itself: dark water under it where it is thin, milk in it as it thickens */
  float k=smoothstep(.10,.66,th); vec3 ic=mix(vec3(.020,.085,.115),vec3(.165,.345,.420),k*k*.75+k*.25); ic*=.86+.30*nz(p*.083+wp.yx*.2);
  float nv=max(V.y,.12); vec2 pd=p-V.xz/nv*.16; /* cracks in it, one net in the face and one deeper down */
  if(sn<.97){ float a1=pl.x*2.1, w1=.018+.02*pl.y+px*.7, c1=(1.-smoothstep(w1*.4,w1,a1))*step(.25,nz(p*.21+.6)*1.3-.2); vec2 p2=plates(pd/5.3+wp.yx*1.9+7.3); float w2=.05+px*.7, c2=(1.-smoothstep(w2*.3,w2,p2.x*5.3)); vec2 p3=plates(p/.62+wp*3.); float w3=.008+px*.5, c3=(1.-smoothstep(w3*.4,w3,p3.x*.62))*smoothstep(.55,.66,nz(p*.071+.2))*near; ic=mix(ic,vec3(.50,.68,.75),clamp(c1*.62+c2*.34+c3*.45,0.,.85)); ic*=1.+(p2.y-.5)*.16;
    /* air frozen into it */ if(dist<26.){ vec2 b=p*7.+wp*9., bi=floor(b); float h=fract(sin(dot(bi,vec2(12.99,78.23)))*43758.5453); float br=.10+.22*fract(h*17.), on=step(.80,h)*smoothstep(.52,.62,nz(p*.13+.77)); ic=mix(ic,vec3(.62,.78,.84),on*(1.-smoothstep(br*.7,br,length(fract(b)-.5)))*.55*(1.-smoothstep(14.,26.,dist))); } }
  float g1=nz(p*.23), g2=nz(p*.9+.4); vec3 sc=mix(vec3(.74,.79,.88),vec3(.84,.865,.89),smoothstep(.3,.7,g1*.6+g2*.4)); vec3 c=mix(ic,sc,sn);
  /* a seam where the whole sheet once opened and froze again: a blue line with a lip of snow at either side */
#ifndef FRESH
  if(d>2.5){ vec2 ps=plates(p/34.+wp*.42+11.); float e=ps.x*34., wd=.10+.16*ps.y, se=(1.-smoothstep(wd,wd+.05+px,e))*(1.-smoothstep(.55,.9,rb))*(1.-smoothstep(120.,260.,dist)); c=mix(c,mix(ic,vec3(.17,.36,.44),.6),se*.80); sn*=1.-se; float li=smoothstep(wd,wd+.10,e)*(1.-smoothstep(wd+.12,wd+.42,e)); n.xz+=wp*li*.6; c=mix(c,vec3(.90,.92,.94),li*sn*.5); }
#endif
  c=mix(c,vec3(.86,.92,.94),lip*.65); if(hm<.4) c=mix(c,vec3(.80,.89,.92),(1.-smoothstep(.03,.05+px,hm))*.75+(1.-smoothstep(.05,.30,hm))*.25);
  /* its face: drifts, the ridge's broken blocks */
  if(dist<90.){ float e=.22+dist*.01, f=1.-smoothstep(45.,90.,dist); vec2 gd=vec2(nz((q+vec2(e,0.))*vec2(.043,.21)),nz((q+vec2(0.,e))*vec2(.043,.21)))-nz(q*vec2(.043,.21)); gd=mat2(w,vec2(-w.y,w.x))*gd; n.xz-=gd*(1.6/e)*.22*sn*f; vec2 gf=vec2(nz((p+vec2(e*.4,0.))*.61),nz((p+vec2(0.,e*.4))*.61))-fine; n.xz-=gf/e*.10*(sn*.8+.12)*f;
#ifndef FRESH
    if(rb>.01){ float r1=ridgeAt(p+vec2(.35,0.)), r2=ridgeAt(p+vec2(0.,.35)); n.xz-=vec2(r1-r3,r2-r3)/.35*.15*1.6; vec2 pb=plates(p/.55+wp*2.); vec2 bt=fract(vec2(pb.y*7.3,pb.y*31.7))-.5; n.xz+=bt*.75*smoothstep(.55,.95,rb)*f; c*=1.-.16*smoothstep(.55,.95,rb)*(1.-smoothstep(.0,.05,pb.x*.55))*f; }
#endif
  } n=normalize(n);
  float dk=deepAt(p,V,n)*uDeepB.w*(1.-smoothstep(90.,150.,dist)); c=mix(c,vec3(.010,.045,.065),dk*(1.-sn*.86));
  /* the sky and the sun in what is bare */
  float bare=1.-sn, fr=.05+.70*pow(1.-clamp(dot(n,V),0.,1.),4.); vec3 r=reflect(-V,n); vec3 sky=mix(uHor,uTop,smoothstep(.0,.6,abs(r.y))); vec3 em=sky*fr*bare*.85; em+=uSunC*pow(max(dot(normalize(V+uSunD),n),0.),260.)*bare*1.1*(1.-uNight*.7)*(1.-uShade*cloudSh(p));
  /* a glint here and there in the snow */ if(dist<14.&&uNight<.5){ vec2 gq=p*21., gi=floor(gq); vec2 h=fract(sin(vec2(dot(gi,vec2(127.1,311.7)),dot(gi,vec2(269.5,183.3)))+floor(dot(V,vec3(31.,17.,23.))*2.))*43758.5453); em+=uSunC*step(.988,h.x)*(1.-smoothstep(.05,.12,length(gq-gi-.15-.7*h.yx)))*sn*.6*(1.-smoothstep(6.,14.,dist))*(1.-uShade*cloudSh(p)); }
  NORMAL=normalize((VIEW_MATRIX*vec4(n,0.)).xyz); ALBEDO=c*(1.-fr*bare*.6); ROUGHNESS=0.; EMISSION=skyLight(c,n)*(1.-fr*bare*.5)+em; FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
void light(){ if(!LIGHT_IS_DIRECTIONAL){ DIFFUSE_LIGHT+=lampAt(LIGHT_COLOR,ATTENUATION,dot(NORMAL,LIGHT),SPECULAR_AMOUNT,vW,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz); } else DIFFUSE_LIGHT+=sunAt(vW.xz)*inSun(vW)*ATTENUATION*toon(dot(NORMAL,LIGHT))/PI; }
