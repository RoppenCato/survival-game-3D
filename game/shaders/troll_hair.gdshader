shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled, alpha_to_coverage;
#include "res://shaders/troll.gdshaderinc"
/* a card of hair (UV: how far along it, from side to side; UV2.x its own number): locks of unlike length that end in points, cut out of it here. Close by, each lock splits in finer strands */
uniform float locks = 5.; uniform float wave = .16; uniform float sway = .05;
varying vec2 vU; varying float vA;
void vertex(){ float u=UV.x; vec3 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vec3 mv=(lag+vec3(uWind.x,0.,uWind.y)*sway*(.6+.6*sin(uTime*2.1+wp.x*1.7+wp.z*1.3+UV2.x*6.)))*u*u*(1.-stone); VERTEX+=(inverse(mat3(MODEL_MATRIX))*mv); vW=wp+mv; vC=lin(CUSTOM0.rgb); vU=UV; vK=UV2.x; vA=CUSTOM0.a; }
float h1(float x){ return fract(sin(x*127.1+311.7)*43758.5453); }
void fragment(){ if(!IN_SHADOW_PASS&&melted(FRAGCOORD.xy,vW,uEye)) discard;
  float s0=vK*97., u=vU.x, v=vU.y, wav=(sin(u*7.+s0)*.6+sin(u*13.+s0*2.3)*.4)*wave*u; float x=(v+wav/locks)*locks, i=floor(x), f=fract(x)-.5, L=.52+.48*h1(i+s0), k=clamp(u/L,0.,1.), w=.60*(1.-pow(k,2.4)); w*=(1.-smoothstep(.97,1.,k))*smoothstep(.0,.16,u-.10*h1(i*7.+s0*5.)); float fw=max(fwidth(x),1e-4), al=(w-abs(f))/fw+.5;
  /* fine strands within the lock, seen only close by */
  float y=x*5., fy=max(fwidth(y),1e-4), nearK=1.-smoothstep(.25,.7,fy), st=h1(floor(y)+s0*3.), gapp=(.5-abs(fract(y)-.5))*2.; al=min(al,mix(1.,(gapp-(.02+.75*k*k*st))/(fy*2.)+.8,nearK)); if(al<.05) discard;
  float edge=1.-smoothstep(.0,.55,w-abs(f)); vec3 n=normalize(NORMAL); if(!FRONT_FACING) n=n; vec3 wn=normalize((INV_VIEW_MATRIX*vec4(n,0.)).xyz); float nz=textureLod(uN,vW.xz*.05,0.).r;
  vec3 c=vC*(.78+.42*h1(i*3.+s0))*(.90+.22*st*nearK)*mix(1.,.58,edge*.8); float so=stoneAt(wn,vec3(0.),h1(s0)*.4+.3); c=mix(c,ROCK*(.5+dot(c,vec3(.3,.55,.15))*3.),so); if(rime>0.) c=mix(c,vec3(.80,.835,.88),smoothstep(.95-rime*.7,1.2-rime*.7,wn.y*.7+h1(i+s0)*.4+.1)); weatherOn(c,vW,wn,.25,.8);
  c=mix(c,vec3(1.,.93,.84),flash); vec3 e=skyAt(c,vW,wn)*mix(1.25,mix(1.06,1.7,uNight),step(uCvK.x,0.))*mix(.55,1.,vA)+rimOf(c,n,wn,VIEW)*.7+nightFur(c,n,wn,VIEW,vW);
  NORMAL=n; ALBEDO=c; EMISSION=onBoard(e,c,n,CAMERA_VISIBLE_LAYERS); ROUGHNESS=mix(.10,.35,step(.0001,uCvK.x)); FOG=fogAt(vW,CAMERA_POSITION_WORLD); ALPHA=.5+(clamp(al,0.,1.)-.5)*.0001; ALPHA_SCISSOR_THRESHOLD=.4; ALPHA_ANTIALIASING_EDGE=.1; ALPHA_TEXTURE_COORDINATE=vec2(0.); }
void light(){ float nl=dot(NORMAL,LIGHT); if(!LIGHT_IS_DIRECTIONAL){ float m=max(LIGHT_COLOR.r,max(LIGHT_COLOR.g,LIGHT_COLOR.b))*ATTENUATION/PI*.28; DIFFUSE_LIGHT+=lampAt(LIGHT_COLOR,ATTENUATION/(1.+m*sqrt(m)),nl*.70+.22,SPECULAR_AMOUNT,vW,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz); }
  else { vec3 so, s=sunIn(vW,ATTENUATION,so)/PI; DIFFUSE_LIGHT+=s*toon(nl*.8+.12)+so/PI; float bk=max(dot(-VIEW,LIGHT),0.), rf=1.-clamp(dot(VIEW,NORMAL),0.,1.); SPECULAR_LIGHT+=s*(ALBEDO*1.1+.018)*smoothstep(.5,.84,rf)*smoothstep(.10,.8,bk)*1.2; }}
