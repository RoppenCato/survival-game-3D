/* The old rope bridge over the abyss (src/cave_deep.gd): its boards and ropes give under him where he goes, and it sways a little from side to side, most at its middle. CUSTOM0: its colours, and how much
   of what stands up in it goes with the sway. go: x where he is along it (its own measure), y how much of him is on it, z the time of the sway, w how wide it is */
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
#include "res://shaders/common.gdshaderinc"
uniform vec4 go; uniform vec2 ends;
varying vec3 vW; varying vec3 vN; varying vec3 vC;
void vertex(){ float t=clamp((VERTEX.x-ends.x)/(ends.y-ends.x),0.,1.), mid=sin(t*PI), d=VERTEX.x-go.x; VERTEX.y-=go.y*.085*exp(-d*d*.42)*smoothstep(0.,.25,mid)*(1.-.45*CUSTOM0.a); VERTEX.z+=mid*go.w*(sin(go.z+t*3.1)+.35*sin(go.z*1.7+t*7.))*(1.-.35*CUSTOM0.a); VERTEX.y+=mid*go.w*.3*sin(go.z*2.+t*9.);
  vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vN=NORMAL; vC=lin(CUSTOM0.rgb); }
void fragment(){ vec3 n=normalize(vN); if(!FRONT_FACING) n=-n; float q=texture(uN,vec2(vW.z*.35,vW.x*2.3+vW.y)).r, r=texture(uN,vec2(vW.z*1.4,vW.x*7.)).b; vec3 c=vC*(.72+.40*q+.22*(r-.5)); NORMAL=normalize((VIEW_MATRIX*vec4(n,0.)).xyz); ALBEDO=c; ROUGHNESS=.85; EMISSION=skyAt(c,vW,n); FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
void light(){ if(!LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT+=lampAt(LIGHT_COLOR,ATTENUATION,dot(NORMAL,LIGHT),SPECULAR_AMOUNT,vW,vec3(0.)); else { vec3 so; DIFFUSE_LIGHT+=sunIn(vW,ATTENUATION,so)/PI*toon(dot(NORMAL,LIGHT)); } }
