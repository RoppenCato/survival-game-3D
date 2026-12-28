shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_always, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/waves.gdshaderinc"
#include "res://shaders/water.gdshaderinc"
#include "res://shaders/deep.gdshaderinc"
#include "res://shaders/frost.gdshaderinc"
uniform sampler2D uF : filter_linear, repeat_disable; uniform vec4 FA; uniform float FS;
/* a boat's hull: into her own measure; whether there is one, how fast, half her length and breadth */
global uniform mat4 uBoat; global uniform vec4 uBoatV;
varying vec3 vW; varying float vF;
/* the ground's height under a place and how far off the shore is (metres, under nought on land) */
vec2 landc(vec2 p){ vec2 u=(p-NB.xy)/NB.zw; vec2 f=((p-FA.xy)/FS+.5)/FA.zw; vec2 r=vec2(-20.,160.); if(f.x>=0.&&f.y>=0.&&f.x<=1.&&f.y<=1.){ r=textureLod(uF,f,0.).rg; r.y=-r.y; } vec2 b=min(u,1.-u); float k=smoothstep(.005,.10,min(b.x,b.y)); if(k>0.){ vec2 n=textureLod(uH,((p-NB.xy)/NS.x+.5)/NS.yz,0.).rg; r=mix(r,vec2(n.x,-n.y),n.y>-14.?1.:k*smoothstep(-19.5,-14.,n.y)); } return r; }
float lvl(vec2 p,float t){ vec2 g=landc(p); return level(p,-g.x,g.y,t)*(1.-calmAt(p)); }
void vertex(){ vec3 q=VERTEX+vec3(uEye.x,0.,uEye.z); vF=1.-smoothstep(130.,300.,length(q.xz-uEye.xz)); q.y=vF>0.?lvl(q.xz,uTime)*vF:0.; vW=q; VERTEX=q; }
void fragment(){ vec2 p=vW.xz; float t=uTime; vec3 eye=CAMERA_POSITION_WORLD, V=eye-vW; float dist=length(V), px=length(fwidth(p)); V/=dist;
  /* no water inside a boat; a wet line and a little white along her, the bow's own wave, a wake behind */
  float hugs=0., wake=0.; if(uBoatV.x>.5){ vec3 l=(uBoat*vec4(vW,1.)).xyz; float L=uBoatV.z, B=uBoatV.w/.585, az=abs(l.z)/L; if(az<3.4&&abs(l.x)<4.*B){ float hb=B*clamp(.585+(l.y<0.?1.25:.85)*l.y/B,.30,.76)*max(0.,1.-pow(min(az,1.),2.5)), e=abs(l.x)-hb; if(az<1.&&e<-.004+.28*clamp(l.y,0.,.09)) discard; e=az<1.?e:length(vec2(l.x,(az-1.)*L)); float qn=nz(p*.55+t*.05), v=clamp(uBoatV.y*.42,0.,1.); hugs=(1.-smoothstep(.03,.10+.05*qn,e))*step(.44,qn+.12)*.55+(1.-smoothstep(.0,.05,e))*.35; if(l.z>.18*L) hugs=max(hugs,v*(1.-smoothstep(.02,.10+.16*v,e))*smoothstep(.35,.6,qn+.18)); float bk=(-l.z-.58*L)/B, wd=.30+bk*.26, lx=abs(l.x)/B; if(bk>0.) wake=v*(1.-smoothstep(2.2,6.2,bk))*max(1.-smoothstep(.05,.30,abs(lx-wd)),(1.-smoothstep(.1,.5+.1*bk,lx))*.5)*smoothstep(.46,.60,qn*.5+nz(p*1.3-t*.08)*.5-bk*.012); } }
  float w1=nz(p*.021+t*vec2(.006,.003)), w2=nz(p*.057-t*vec2(.008,-.006)), w3=nz(p*.19+t*vec2(.016,.012)), w4=nz(p*.41-t*vec2(.021,.015));
  vec2 g0=landc(p); float q=g0.y; float still=1.-calmAt(p); vec3 sw=swellAt(p,-g0.x,q,t)*vF*still; float su=surf(p,q,t)*vF*still, lv=sw.x+su, dp0=lv-g0.x;
  if(dp0<-.01){ vec2 nu=(p-NB.xy)/NB.zw; if(nu.x>0.&&nu.y>0.&&nu.x<1.&&nu.y<1.) discard; }
  /* its face: the swell, the shore's waves, and the small ones the wind makes, more under a gust (a dark cat's paw goes over the water) and fewer in the lee of the shore */
  vec2 sl=sw.yz, sea2=vec2(0.,1.); if(q<17.&&dist<160.){ float e=.22+dist*.012; vec2 ga=landc(p+vec2(e,0.)), gb=landc(p+vec2(0.,e)); sl+=(vec2(surf(p+vec2(e,0.),ga.y,t),surf(p+vec2(0.,e),gb.y,t))*vF-su)/e*mix(1.,.55,smoothstep(3.,10.,q)); sea2=vec2(ga.y,gb.y)-q; sea2/=max(length(sea2),.001); }
  float gu=gustAt(p*.72+17.), wi=clamp(length(uWind),.35,2.3), rk=(.35+.65*still)*(.44+.40*wi)*(.62+.62*gu)*mix(.62,1.,smoothstep(2.,26.,q)), lost; vec2 rp=ripples(p+(vec2(w2,w3)-.5)*1.6,t,px,rk,lost); float rr=ringsOf(p,t,dist);
  float sf=smoothstep(260.,900.,dist); /* the swell itself is lost to the eye far out */ lost+=dot(sl,sl)*.4*sf; vec3 n=normalize(vec3(-(sl.x*1.25*(1.-sf)+rp.x)+(w3-.5)*.10,1.,-(sl.y*1.25*(1.-sf)+rp.y)+(w4-.5)*.10+rr*.10));
  /* how deep it is, seen through the water: what stands under it is there too, bent by the waves */
  mat4 ip=INV_PROJECTION_MATRIX; float vz=-VERTEX.z; vec2 uv=SCREEN_UV, du=(VIEW_MATRIX*vec4(n.x,0.,n.z,0.)).xy*vec2(VIEWPORT_SIZE.y/VIEWPORT_SIZE.x,1.)*.16*clamp(dp0,0.,1.)/max(1.,dist*.22); float rd=textureLod(uDep,uv+du,0.).r; /* (nothing that stands before it, and not its edge either) */ vec2 o1=1.6/VIEWPORT_SIZE; float r4=max(max(textureLod(uDep,uv+du+o1,0.).r,textureLod(uDep,uv+du-o1,0.).r),max(textureLod(uDep,uv+du+vec2(o1.x,-o1.y),0.).r,textureLod(uDep,uv+du-vec2(o1.x,-o1.y),0.).r)); if(far_z(max(rd,r4),ip)<vz||dist>70.){ du=vec2(0.); rd=textureLod(uDep,uv,0.).r; }
  vec4 bv=ip*vec4((uv+du)*2.-1.,rd,1.); vec3 bed=(INV_VIEW_MATRIX*vec4(bv.xyz/bv.w,1.)).xyz; float dpt=rd<1e-6?40.:clamp(lv-bed.y,0.,40.), nv=max(dot(n,V),0.);
  vec3 lum=mix(1.,.30,uNight)*mix(vec3(1.),uSunC,.35); float day=clamp(dot(uSunI,vec3(.33)),0.,1.2);
  float dpe=dpt+(dist<70.&&dpt<3.4?max(0.,dropAt(bed.xz)-.25)*smoothstep(.30,1.15,dpt)*(1.-smoothstep(50.,70.,dist)):0.);
  /* the water's own colour: turquoise over the sand, blue-green further out, deep blue beyond, with the light through a wave's top */
  /* (out where it can hardly be seen the bed stops being drawn, and the map's depth jumps: from there on the depth is one, lighter and darker in wide patches, so that no edge shows) */ float bk0=1.-smoothstep(2.8,4.6,dp0), dd=mix(5.7+(w1-.5)*4.4+(nz(p*.0052+3.)-.5)*5.,max(dpe,dp0*.6),bk0)+(w2-.5)*.5; vec3 col=mix(vec3(.190,.570,.505),vec3(.046,.310,.355),smoothstep(.3,3.0,dd)); col=mix(col,vec3(.016,.120,.200),smoothstep(2.2,8.,dd)); col*=1.+(w1-.5)*.22+(gustAt(p*.21-9.)-.35)*.10; float thru=.35+.65*pow(max(dot(normalize(-V.xz+vec2(1e-5)),normalize(uSunD.xz+vec2(1e-5))),0.),2.); col=mix(col,vec3(.115,.470,.440),clamp(lv*1.9,0.,.60)*thru*smoothstep(.3,1.6,dd)); col*=1.+clamp(lv,-.3,.35)*.60;
  col=mix(col*(1.-uSeaK.x),vec3(.042,.091,.117)*(1.-.5*uSeaK.x),uSeaK.y); col*=lum*(1.-.22*uShade*cloudSh(p));
  float P=dpe*(1.+.7*(1.-nv)), k=exp(-P*.34)*max(bk0,smoothstep(.4,1.1,dp0-dpt)); if(k>.012&&dist<420.){ vec3 c=textureLod(uScr,uv+du,0.).rgb; float ne=dist<70.?netOf(bed.xz+n.xz*dpt*.3,t)*smoothstep(.03,.40,dpt)*exp(-dpt*.42)*(1.-smoothstep(30.,70.,dist)):0.; c*=mix(vec3(1.),vec3(.80,.86,.88),smoothstep(0.,.10,dpt)); c+=c*uSunC*ne*day*1.15; col=mix(col,c*exp(-P*vec3(.80,.10,.13)),k); }
  float dk=dist<150.?deepAt(p,V,n)*uDeepB.w*(1.-smoothstep(90.,150.,dist)):0.; col=mix(col,vec3(.006,.034,.052)*lum,dk);
  /* the sky, the clouds and the shore in it */
  float soft=sqrt(lost), fr=.02+.98*pow(1.-sqrt(min(1.,nv*nv+lost*1.7)),5.); vec3 r=reflect(-V,n); r.y=abs(r.y)+soft*.55; r=normalize(r); vec3 sky=skyIn(r,soft*1.2+.20); if(dist<700.&&fr>.03){ vec3 nr=normalize(vec3(n.x*.30,1.,n.z*.30)); vec4 sh=shoreIn(vW,normalize(reflect(-V,nr)),VIEW_MATRIX,PROJECTION_MATRIX,ip); sky=mix(sky,sh.rgb*.92,sh.a*smoothstep(.03,.07,fr)); } col=mix(col,sky,clamp(fr*.96,0.,.76)*smoothstep(.0,.10,dp0)*(1.-.42*dk)); col+=uHor*(rr*.07+uWx.w*.012);
  float gl=uGlint*(1.-uNight*.50); if(gl>.01) col+=uSunC*glitter(V,n,p,t,dist,lost+dot(sl,sl)*.25)*gl*mix(.75,1.15,1.-smoothstep(.10,.62,uSunD.y))*smoothstep(.02,.3,dp0);
  /* foam is no whiter than the hour: at dusk a small pond full of it shone */ vec3 fl=mix(vec3(1.),uSunC,.35)*mix(vec3(1.),uHemS/max(max(uHemS.r,uHemS.g),max(uHemS.b,.001)),.35*(1.-day))*clamp(pow(max(dot(uHemS+uSunI*max(uSunD.y,.0)*.5,vec3(.33))/1.80,0.),.62),.20,1.);
  /* a wave near the shore: it whitens along its front, falls over, runs up as a sheet with a bright thin edge, and leaves lace that opens and is drawn back with the water */
  float w0=surfW(p,q,t), wn=floor(w0), u=w0-wn, ex=surfE(p,wn), fine=nz(p*2.3-t*vec2(.03,.05)), tx=w4*.52+nz(p*.93+t*vec2(.03,-.02))*.36+fine*.12, depth=max(dp0,0.), foam=0., milk=0.;
  if(q<9.&&dist<260.&&still>.5){ float r1=nz(p*.045+wn*vec2(.37,.61)), r2=nz(p*.17+wn*vec2(.71,.23)), own=smoothstep(.34,.62,r1*.6+r2*.4)*smoothstep(.45,.85,ex);
    /* it does not break everywhere at once, nor equally much */ float front=smoothstep(.07+.10*r2,.21,u)*(1.-smoothstep(.25,.34+.16*r2,u)), near=smoothstep(7.5,2.6,q)*smoothstep(.02,.12,depth); /* in a small pool there is no surf to speak of */ float pool=q>1.2?smoothstep(2.5,7.,landc(p+sea2*8.).y):smoothstep(2.5,7.,landc(p+sea2*9.).y); own*=mix(.35,1.,pool); float D=front*near*(.30+.62*own)*mix(.45,1.,pool);
    /* the lace behind it */ D=max(D,smoothstep(.22,.36,u)*(1.-smoothstep(.42+.30*own,1.,u))*smoothstep(6.8,2.2,q)*(.16+.36*own)*(.55+.9*w3));
    float up=smoothstep(0.,.10,u)*(1.-smoothstep(.22,.46,u)), rim=0.; if(q<3.6&&depth<.24){ float ex2=.25; vec2 gs=(vec2(lvl(p+vec2(ex2,0.),t)-landc(p+vec2(ex2,0.)).x,lvl(p+vec2(0.,ex2),t)-landc(p+vec2(0.,ex2)).x)-dp0)/ex2; /* how far behind the edge, in metres */ float far=depth/clamp(length(gs),.030,.32);
      rim=(1.-smoothstep(.012+.030*r2,.035+.075*r2+px,far))*mix(.22,.95,up)*smoothstep(3.6,1.4,q); D=max(D,exp(-far*mix(.9,2.2,r2))*mix(.30,.80,up)*(.50+.50*own)*smoothstep(3.6,1.6,q)*(1.-smoothstep(.55,.95,u))); }
    /* it goes with the water, up and back */ vec2 fp=p+sea2*surfF(u)*.9+wn*vec2(3.1,1.7); foam=max(lace(fp,clamp(D,0.,.80),px)*mix(.62,.97,smoothstep(.05,.6,D)),rim); milk=D*D*.42*smoothstep(.0,.08,depth); }
  /* a thin white line where a stone or a pile stands up out of it: as thin on what slopes gently (measured along the surface), or the flat top of a sunken stone would be a white plate; and round a swimmer hardly more than a wet edge */
  vec3 bn=normalize(cross(dFdx(bed),dFdy(bed))+vec3(0.,1e-7,0.)); float ring=0.; if(dist<90.&&dpt<.5){ float up2=bed.y-landc(bed.xz).x; float rz=dpt*max(1.,1.1*abs(bn.y)/max(length(bn.xz),.02))*mix(3.6,1.,smoothstep(1.0,1.6,length(p-uHero.xz)))/(.10+.16*smoothstep(.4,.6,w4+.12*sin(t*1.1+p.x*.7))); ring=smoothstep(.10,.22,up2)*max((1.-smoothstep(.12,.30,rz))*.9,smoothstep(.40+.25*rz,.47+.25*rz,tx*.5+fine*.5)*(1.-smoothstep(.7,1.,rz)))*(1.-smoothstep(50.,90.,dist)); }
  float rough=clamp(uSea-1.,0.,1.), cap=smoothstep(.24,.34,lv*mix(1.,.86,rough)+(tx-.5)*.30)*smoothstep(2.5,4.,depth)*step(.52,w3)*mix(.42,.85,rough)*(1.-smoothstep(60.,170.,dist)), f=max(max(foam,cap),max(max(hugs,wake*.8),ring*.8));
  col+=vec3(.16,.19,.24)*uFlash.z; col=mix(col,vec3(.52,.72,.68)*fl,milk); col=mix(col,vec3(.90,.93,.89)*fl*(.90+.14*fine)*(1.-.16*uShade*cloudSh(p)),f*.94); float a=max(smoothstep(-.004,.035,dp0),f);
  float fg=(1.-exp(-uFogD*uFogD*dist*dist))*.94, mk=mistK(eye,vW); vec3 ac=airCol(-V,uFogC); col=mix(col,ac,fg); col=mix(col,ac*1.05+.015,mk); ALBEDO=col; ALPHA=a; }
