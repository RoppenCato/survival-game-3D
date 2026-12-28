shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_always, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/waves.gdshaderinc"
#include "res://shaders/water.gdshaderinc"
global uniform sampler2D uH : filter_linear, repeat_disable; global uniform vec4 NB; global uniform vec3 NS;
uniform sampler2D uF : filter_linear, repeat_disable; uniform vec4 FA; uniform float FS;
/* a boat's hull: into her own measure; whether there is one, how fast, half her length and breadth */
global uniform mat4 uBoat; global uniform vec4 uBoatV;
varying vec3 vW; varying float vF;
/* the ground's height under a place and how far off the shore is (metres, under nought on land) */
vec2 landc(vec2 p){ vec2 u=(p-NB.xy)/NB.zw; vec2 f=((p-FA.xy)/FS+.5)/FA.zw; vec2 r=vec2(-20.,160.); if(f.x>=0.&&f.y>=0.&&f.x<=1.&&f.y<=1.){ r=textureLod(uF,f,0.).rg; r.y=-r.y; } vec2 b=min(u,1.-u); float k=smoothstep(.005,.10,min(b.x,b.y)); if(k>0.){ vec2 n=textureLod(uH,((p-NB.xy)/NS.x+.5)/NS.yz,0.).rg; r=mix(r,vec2(n.x,-n.y),n.y>-14.?1.:k*smoothstep(-19.5,-14.,n.y)); } return r; }
float lvl(vec2 p,float t){ vec2 g=landc(p); return level(p,-g.x,g.y,t); }
void vertex(){ vec3 q=VERTEX+vec3(uEye.x,0.,uEye.z); vF=1.-smoothstep(130.,300.,length(q.xz-uEye.xz)); q.y=vF>0.?lvl(q.xz,uTime)*vF:0.; vW=q; VERTEX=q; }
void fragment(){ vec2 p=vW.xz; float t=uTime; vec3 eye=CAMERA_POSITION_WORLD, V=eye-vW; float dist=length(V), px=length(fwidth(p)); V/=dist;
  /* no water inside a boat; a wet line and a little white along her, the bow's own wave, a wake behind */
  float hugs=0., wake=0.; if(uBoatV.x>.5){ vec3 l=(uBoat*vec4(vW,1.)).xyz; float L=uBoatV.z, B=uBoatV.w/.585, az=abs(l.z)/L; if(az<3.4&&abs(l.x)<4.*B){ float hb=B*clamp(.585+(l.y<0.?1.25:.85)*l.y/B,.30,.76)*max(0.,1.-pow(min(az,1.),2.5)), e=abs(l.x)-hb; if(az<1.&&e<-.004+.28*clamp(l.y,0.,.09)) discard; e=az<1.?e:length(vec2(l.x,(az-1.)*L)); float qn=nz(p*.55+t*.05), v=clamp(uBoatV.y*.42,0.,1.); hugs=(1.-smoothstep(.03,.10+.05*qn,e))*step(.44,qn+.12)*.55+(1.-smoothstep(.0,.05,e))*.35; if(l.z>.18*L) hugs=max(hugs,v*(1.-smoothstep(.02,.10+.16*v,e))*smoothstep(.35,.6,qn+.18)); float bk=(-l.z-.58*L)/B, wd=.30+bk*.26, lx=abs(l.x)/B; if(bk>0.) wake=v*(1.-smoothstep(2.2,6.2,bk))*max(1.-smoothstep(.05,.30,abs(lx-wd)),(1.-smoothstep(.1,.5+.1*bk,lx))*.5)*smoothstep(.46,.60,qn*.5+nz(p*1.3-t*.08)*.5-bk*.012); } }
  float w1=nz(p*.021+t*vec2(.006,.003)), w2=nz(p*.057-t*vec2(.008,-.006)), w3=nz(p*.19+t*vec2(.016,.012)), w4=nz(p*.41-t*vec2(.021,.015));
  vec2 g0=landc(p); float q=g0.y; vec3 sw=swellAt(p,-g0.x,q,t)*vF; float su=surf(p,q,t)*vF, lv=sw.x+su, dp0=lv-g0.x;
  if(dp0<-.01){ vec2 nu=(p-NB.xy)/NB.zw; if(nu.x>0.&&nu.y>0.&&nu.x<1.&&nu.y<1.) discard; }
  /* its face: the swell, the shore's waves, and the small ones the wind makes, more under a gust (a dark cat's paw goes over the water) and fewer in the lee of the shore */
  vec2 sl=sw.yz; if(q<17.&&dist<160.){ float e=.22+dist*.012; vec2 ga=landc(p+vec2(e,0.)), gb=landc(p+vec2(0.,e)); sl+=(vec2(surf(p+vec2(e,0.),ga.y,t),surf(p+vec2(0.,e),gb.y,t))*vF-su)/e; }
  float gu=gustAt(p*.72+17.), wi=clamp(length(uWind),.35,2.3), rk=(.44+.40*wi)*(.62+.62*gu)*mix(.62,1.,smoothstep(2.,26.,q)), lost; vec2 rp=ripples(p+(vec2(w2,w3)-.5)*1.6,t,px,rk,lost); float rr=ringsOf(p,t,dist);
  float sf=smoothstep(260.,900.,dist); /* the swell itself is lost to the eye far out */ lost+=dot(sl,sl)*.4*sf; vec3 n=normalize(vec3(-(sl.x*1.25*(1.-sf)+rp.x)+(w3-.5)*.10,1.,-(sl.y*1.25*(1.-sf)+rp.y)+(w4-.5)*.10+rr*.10));
  /* how deep it is, seen through the water: what stands under it is there too, bent by the waves */
  mat4 ip=INV_PROJECTION_MATRIX; float vz=-VERTEX.z; vec2 uv=SCREEN_UV, du=(VIEW_MATRIX*vec4(n.x,0.,n.z,0.)).xy*vec2(VIEWPORT_SIZE.y/VIEWPORT_SIZE.x,1.)*.16*clamp(dp0,0.,1.)/max(1.,dist*.22); float rd=textureLod(uDep,uv+du,0.).r; if(far_z(rd,ip)<vz){ du=vec2(0.); rd=textureLod(uDep,uv,0.).r; }
  vec4 bv=ip*vec4((uv+du)*2.-1.,rd,1.); vec3 bed=(INV_VIEW_MATRIX*vec4(bv.xyz/bv.w,1.)).xyz; float dpt=rd<1e-6?40.:clamp(lv-bed.y,0.,40.), nv=max(dot(n,V),0.);
  vec3 lum=mix(1.,.30,uNight)*mix(vec3(1.),uSunC,.35); float day=clamp(dot(uSunI,vec3(.33)),0.,1.2);
  /* the water's own colour: turquoise over the sand, blue-green further out, deep blue beyond, with the light through a wave's top */
  float dd=max(dpt,dp0*.6)+(w2-.5)*.5; vec3 col=mix(vec3(.190,.570,.505),vec3(.046,.310,.355),smoothstep(.3,3.0,dd)); col=mix(col,vec3(.016,.120,.200),smoothstep(2.2,8.,dd)); col*=1.+(w1-.5)*.22+(gustAt(p*.21-9.)-.35)*.10; float thru=.35+.65*pow(max(dot(normalize(-V.xz+vec2(1e-5)),normalize(uSunD.xz+vec2(1e-5))),0.),2.); col=mix(col,vec3(.115,.470,.440),clamp(lv*1.9,0.,.60)*thru*smoothstep(.3,1.6,dd)); col*=1.+clamp(lv,-.3,.35)*.60;
  col=mix(col*(1.-uSeaK.x),vec3(.042,.091,.117)*(1.-.5*uSeaK.x),uSeaK.y); col*=lum*(1.-.22*uShade*cloudSh(p));
  float P=dpt*(1.+.7*(1.-nv)), k=exp(-P*.34); if(k>.012&&dist<420.){ vec3 c=textureLod(uScr,uv+du,0.).rgb; float ne=dist<70.?netOf(bed.xz+n.xz*dpt*.3,t)*smoothstep(.03,.40,dpt)*exp(-dpt*.42)*(1.-smoothstep(30.,70.,dist)):0.; c*=mix(vec3(1.),vec3(.80,.86,.88),smoothstep(0.,.10,dpt)); c+=c*uSunC*ne*day*1.15; col=mix(col,c*exp(-P*vec3(.80,.10,.13)),k); }
  /* the sky, the clouds and the shore in it */
  float soft=sqrt(lost), fr=.02+.98*pow(1.-sqrt(min(1.,nv*nv+lost*1.7)),5.); vec3 r=reflect(-V,n); r.y=abs(r.y)+soft*.55; r=normalize(r); vec3 sky=skyIn(r,soft*1.2); if(dist<700.&&fr>.03){ vec3 nr=normalize(vec3(n.x*.30,1.,n.z*.30)); vec4 sh=shoreIn(vW,normalize(reflect(-V,nr)),VIEW_MATRIX,PROJECTION_MATRIX,ip); sky=mix(sky,sh.rgb*.92,sh.a*smoothstep(.03,.07,fr)); } col=mix(col,sky,clamp(fr*.96,0.,.76)*smoothstep(.0,.10,dp0)); col+=uHor*(rr*.16+uWx.w*.012);
  float gl=uGlint*(1.-uNight*.50); if(gl>.01) col+=uSunC*glitter(V,n,p,t,dist,lost+dot(sl,sl)*.25)*gl*mix(.75,1.15,1.-smoothstep(.10,.62,uSunD.y))*smoothstep(.02,.3,dp0);
  /* a wave near the shore: it whitens along its front, falls over, and leaves a net of foam that thins out behind it */
  float u=surfU(p,q,t), ex=surfE(p,t), near=smoothstep(8.,3.2,q)*smoothstep(.30,.78,ex), fine=nz(p*2.3-t*vec2(.03,.05)), tx=w4*.52+nz(p*.93+t*vec2(.03,-.02))*.36+fine*.12, depth=max(dp0,0.);
  float front=smoothstep(.09,.20,u)*(1.-smoothstep(.27,.44,u)), brk=smoothstep(.46,.60,front*near*.62*smoothstep(.02,.13,depth)+(tx-.5)*.75+.10*near)*step(.02,front*near);
  float net=(1.-smoothstep(.012,.050,abs(tx-.5)))*smoothstep(.24,.36,u)*(1.-smoothstep(.40,.98,u))*smoothstep(6.5,2.5,q)*smoothstep(.2,.7,ex)*.75;
  float up=smoothstep(0.,.09,u)*(1.-smoothstep(.24,.42,u)), edge=0.; if(q<3.4&&depth<.2){ vec2 gs=(vec2(lvl(p+vec2(.25,0.),t)-landc(p+vec2(.25,0.)).x,lvl(p+vec2(0.,.25),t)-landc(p+vec2(0.,.25)).x)-dp0)*4.; /* a thin bright line where it stops, and behind it froth with more and more holes in it */ float far=depth/clamp(length(gs),.035,.3)+(w4-.5)*.40, wd=.30+1.25*up, th=mix(.34,.68,clamp(far/wd,0.,1.)), fz=nz(p*.61+t*vec2(.012,-.02))*.45+nz(p*1.7-t*vec2(.02,.01))*.33+fine*.22; edge=max((1.-smoothstep(.05,.12+.08*up,far))*mix(.55,1.,up),smoothstep(th,th+.07,fz)*(1.-smoothstep(wd*.75,wd,far))*mix(.45,.95,up))*smoothstep(3.4,1.2,q); }
  /* a thin white line where a stone or a pile stands up out of it */
  float ring=0.; if(dist<90.&&dpt<.5){ float up2=bed.y-landc(bed.xz).x; float rz=dpt/(.10+.16*smoothstep(.4,.6,w4+.12*sin(t*1.1+p.x*.7))); ring=smoothstep(.10,.22,up2)*max((1.-smoothstep(.12,.30,rz))*.9,smoothstep(.40+.25*rz,.47+.25*rz,tx*.5+fine*.5)*(1.-smoothstep(.7,1.,rz)))*(1.-smoothstep(50.,90.,dist)); }
  float rough=clamp(uSea-1.,0.,1.), cap=smoothstep(.24,.34,lv*mix(1.,.86,rough)+(tx-.5)*.30)*smoothstep(2.5,4.,depth)*step(.52,w3)*mix(.42,.85,rough)*(1.-smoothstep(60.,170.,dist)), f=max(max(max(brk,net),max(edge,cap)),max(max(hugs,wake*.8),ring*.8));
  col+=vec3(.16,.19,.24)*uFlash.z; col=mix(col,vec3(.93,.95,.90)*lum,f*.92); float a=max(smoothstep(-.004,.035,dp0),f);
  float fg=(1.-exp(-uFogD*uFogD*dist*dist))*.94, mk=mistK(eye,vW); vec3 ac=airCol(-V,uFogC); col=mix(col,ac,fg); col=mix(col,ac*1.05+.015,mk); ALBEDO=col; ALPHA=a; }
