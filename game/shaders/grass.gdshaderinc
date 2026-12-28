/* The grass: tufts on a square that travels with the eye, each standing on the ground and taking its colour. SPAN, TALL, RING (the outer ring starts there) */
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/land.gdshaderinc"
#include "res://shaders/seed.gdshaderinc"
varying vec3 vCol; varying vec3 vW; varying float vTip;
void vertex(){ vec4 seed=seedOf(INSTANCE_ID,SEED); float tip=UV.x; vec2 c0=uEye.xz, gp=mod(seed.xy*SPAN-c0+SPAN*.5,SPAN)-SPAN*.5+c0; vec2 hc=hAt(gp); float dist=length(gp-c0); vec3 t=vec3(0.,-900.,0.); vCol=vec3(0.); vec3 pos=VERTEX;
  bool on=dist<SPAN*.49;
#ifdef RING
  on=on&&dist>RING*.32;
#endif
  if(on&&inView(gp,hc.r,VIEW_MATRIX,PROJECTION_MATRIX)){ vec2 hx=vec2(hAt(gp+vec2(.5,0.)).r-hc.r,hAt(gp+vec2(0.,.5)).r-hc.r); float up=1./sqrt(1.+dot(hx,hx)*4.); Ground g; vec3 base=groundCol(gp,hc.r,hc.g,up,g); float gw=g.grass, fade=1.-smoothstep(SPAN*.36,SPAN*.49,dist);
#ifdef RING
    fade*=smoothstep(RING*.32,RING*.47,dist);
#endif
    vec4 a4=aoAt(gp); float lush=smoothstep(.30,.68,nz(gp*.03+.11)*.65+nz(gp*.12)*.35); gw*=1.-a4.g; float sz=(.55+.45*smoothstep(.45,.9,gw))*smoothstep(.26,.50,gw+(fract(seed.x*37.)-.5)*.3)*(1.+.45*smoothstep(.10,.45,a4.r))*smoothstep(.5,2.4,dist)*fade*(.42+.75*lush+.35*seed.z)*TALL*(1.-.60*uWx.y)*(1.-.28*uSpring)*(1.-.35*uWinter); if(sz>=.02){
      float a=seed.w*6.283, ca=cos(a), sa=sin(a); vec3 q=pos; q.xz=mat2(vec2(ca,sa),vec2(-sa,ca))*q.xz*WIDE; t=vec3(gp.x+q.x*min(1.,sz*3.),hc.r+dot(q.xz,hx)*2.+q.y*sz-.02,gp.y+q.z*min(1.,sz*3.));
      float t2=tip*tip, gu=gustAt(gp)*(.72+.56*nz(gp*.031+uCs*.05)), gust=.42+.80*gu; /* neighbours swing nearly together, slowly, at one pace always: the pace went by the gust once, times the clock, and after a while of play the blades trembled (Robin, 2026-12-28: "kinda flickering") */ t.xz+=uWind*t2*sz*(gust*.62+(.030+.050*gu)*sin(uTime*1.7+gp.x*.62+gp.y*.47+seed.z*1.4)); t.y-=t2*sz*.20*gu*min(1.2,length(uWind)); vec2 aw=gp-uHero.xz; float al=length(aw), hi=1.-smoothstep(.3,.9,uHero.y-hc.r); t.xz+=aw/max(al,.05)*(1.-smoothstep(.15,.75,al))*.30*tip*hi; t.y-=(1.-smoothstep(.1,.6,al))*sz*.45*tip*hi;
      base=mix(g.C,base,.25+.75*gw); vCol=mix(base*.82,base*1.28+vec3(.035,.045,.004),tip); vCol*=.92+.2*seed.z; /* a gust turns the blades' pale side up */ vCol*=1.+.13*gu*t2*min(1.3,length(uWind)); vCol*=1.-.20*uWx.x; vCol=mix(vCol,vec3(.82,.85,.88),uWx.y*(.42+.52*tip)*smoothstep(.12,.45,fract(seed.x*37.)+.25)); } }
  VERTEX=t; vW=t; vTip=tip; }
void fragment(){ vec3 up=vec3(0.,1.,0.); NORMAL=(VIEW_MATRIX*vec4(up,0.)).xyz; ALBEDO=vCol; ROUGHNESS=0.; EMISSION=skyLight(vCol,up)+uHor*uWx.x*vTip*vTip*.035; FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
void light(){ if(!LIGHT_IS_DIRECTIONAL){ DIFFUSE_LIGHT+=lampAt(LIGHT_COLOR,ATTENUATION,dot(NORMAL,LIGHT),SPECULAR_AMOUNT,vW,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz); } else { vec3 so, s=sunIn(vW,ATTENUATION,so); DIFFUSE_LIGHT+=s*toon(dot(NORMAL,LIGHT))/PI+so/PI; } }
