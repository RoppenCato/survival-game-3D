/* A block of old ice (src/stair.gd): blue-black where one looks far in, pale along its edges, cracked within; the torch gleams on its faces and lights it a little from inside, so that what is in it is seen close to and hardly before. */
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, depth_draw_opaque, cull_back;
#include "res://shaders/common.gdshaderinc"
uniform vec4 torch;
varying vec3 vW; varying vec3 vN;
void vertex(){ vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vN=normalize((MODEL_MATRIX*vec4(NORMAL,0.)).xyz); }
float n3(vec3 p,vec3 w,float k){ return texture(uN,p.zy*k).r*w.x+texture(uN,p.xz*k).r*w.y+texture(uN,p.xy*k).r*w.z; }
void fragment(){ vec3 n=normalize(vN), V=normalize(CAMERA_POSITION_WORLD-vW), w=pow(abs(n),vec3(4.)); w/=w.x+w.y+w.z;
  float a=n3(vW,w,.55), b=n3(vW+3.,w,1.7), f=pow(1.-max(dot(n,V),0.),2.2);
  /* the cracks lie in it, not on it: seen a hand's breadth down */ vec3 q=vW-V*.22; float c1=abs(fract(dot(q,vec3(.71,.33,-.52))+(a-.5)*.8)-.5), c2=abs(fract(dot(q,vec3(-.41,.52,.66))*1.4+(b-.5)*.5)-.5), cr=max(1.-smoothstep(.0,.022,c1),(1.-smoothstep(.0,.014,c2))*.7)*smoothstep(.40,.58,a);
  float d=distance(torch.xyz,vW), on=torch.w*exp(-d*.17), day=.10*uCvK.x*uCvK.y;
  vec3 ic=mix(vec3(.05,.15,.27),vec3(.34,.56,.70),clamp(f*.9+(a-.5)*.7,0.,1.)); ic=mix(ic,vec3(.70,.85,.92),cr*.55);
  vec3 l=ic*(vec3(.80,1.10,1.35)*on*.85+vec3(.5,.9,1.4)*day);
  vec3 L=normalize(torch.xyz-vW); float sp=pow(max(dot(n,normalize(V+L)),0.),60.); l+=vec3(1.,.78,.50)*sp*on*1.3*smoothstep(.35,.55,b);
  ALBEDO=vec3(0.); EMISSION=l; ALPHA=clamp(.50+.42*f+.35*cr+(a-.5)*.5-.24*on,.30,.96); FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
void light(){}
