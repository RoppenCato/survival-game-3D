/* The small beasts of the cave (tools/sculpt/cave_life.py, src/cave_small.gd). They have no bones: the fourth number of a point's colour says what moves it. .05 to .45 a leg, and when it steps; .5 to 1 a tail,
   a fin or a wing, the further out the more. INSTANCE_CUSTOM: how fast its legs go (0 it stands), a number of its own, how far its wings are out, nothing.
   HIP how high its legs begin; STEP how far they reach; TAIL how far the tail swings, in metres, and WAVE how fast; WING its wings beat, so often a second.
   UNDER it swims: laid over the water's own colour, so much of it as shows through (the pool covers what is beneath it almost whole). */
#include "res://shaders/common.gdshaderinc"
uniform vec4 torch;
varying vec3 vW; varying vec3 vC; varying vec3 vN;
void vertex(){ float a=CUSTOM0.a, go=INSTANCE_CUSTOM.x, own=INSTANCE_CUSTOM.y*40.;
#ifdef HIP
  if(a>.03&&a<.47){ float ph=uTime*PACE+own+(a-.10)/.08*PI, k=go*(1.-smoothstep(0.,HIP,VERTEX.y)); VERTEX.z+=sin(ph)*STEP*k; VERTEX.y+=max(0.,cos(ph))*STEP*.45*k; }
  VERTEX.y+=abs(sin(uTime*PACE+own))*STEP*.22*go;
#endif
#ifdef TAIL
  if(a>=.49){ float k=(a-.5)*2.; VERTEX.x+=sin(uTime*WAVE*(.35+go)+own-k*2.6)*k*TAIL*(.35+go*.65); }
#endif
#ifdef WING
  if(a>=.49){ float b=sin(uTime*WING*6.283+own); VERTEX.y+=abs(VERTEX.x)*b*1.25; VERTEX.x*=1.-.35*abs(b); }
#endif
#ifdef SHIVER
  { float k=smoothstep(.93,1.,sin(uTime*.7+own))*sin(uTime*31.+own); VERTEX.x+=k*.0016; VERTEX.z+=-VERTEX.y*sin(uTime*.6+own)*.03; }
#endif
  vC=lin(CUSTOM0.rgb); vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vN=normalize(mat3(MODEL_MATRIX)*NORMAL); }
void fragment(){ vec3 c=vC, n=normalize(vN), from; float day=dayUnder(vW,n,from); vec3 l=underLight(c,vW,n,day,.9), V=normalize(CAMERA_POSITION_WORLD-vW), L=torch.xyz-vW; float d=length(L);
#ifdef SHINE
  l+=vec3(1.,.74,.46)*smoothstep(.30,.9,pow(max(dot(n,normalize(V+L/d)),0.),40.))*torch.w*SHINE/(1.+d*d*.05);
#endif
#ifdef OWN
  l+=c*vec3(1.,.72,.45)*torch.w*OWN/(1.+d*d*1.1);   /* so close to the flame that it lights them through */
#endif
#ifdef UNDER
  c*=vec3(.62,.86,.92); l*=vec3(.62,.86,.92); ALPHA=UNDER;
#endif
  NORMAL=normalize((VIEW_MATRIX*vec4(n,0.)).xyz); ALBEDO=c; EMISSION=l; ROUGHNESS=INK; FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
void light(){ if(!LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT+=lampAt(mix(LIGHT_COLOR,vec3(dot(LIGHT_COLOR,vec3(.33,.50,.17))),.30),ATTENUATION,dot(NORMAL,LIGHT),SPECULAR_AMOUNT,vW,vec3(0.)); else { vec3 so; DIFFUSE_LIGHT+=sunIn(vW,ATTENUATION,so)/PI*toon(dot(NORMAL,LIGHT)); } }
