/* The small beasts of the cave (tools/sculpt/cave_life.py, src/cave_small.gd). They have no bones: the fourth number of a point's colour says what moves it. .05 to .45 a leg, and when it steps; .5 to 1 a tail,
   a fin or a wing, the further out the more. INSTANCE_CUSTOM: how fast its legs go (0 it stands), a number of its own, how far on it is in its step, what its forelegs do (FORE) or how it bends (BEND).
   HIP how high its legs begin; STEP how far they reach, PACE how fast they go by the clock (without it they go by the ground covered); TAIL how far the tail swings, in metres, and WAVE how fast; WING its wings beat, so often a second.
   UNDER it swims: laid over the water's own colour, so much of it as shows through (the pool covers what is beneath it almost whole). */
#include "res://shaders/common.gdshaderinc"
uniform vec4 torch;
varying vec3 vW; varying vec3 vC; varying vec3 vN;
void vertex(){ float a=CUSTOM0.a, go=INSTANCE_CUSTOM.x, own=INSTANCE_CUSTOM.y*40.;
#ifdef HIP
#ifdef PACE
  if(a>.03&&a<.47){ float ph=uTime*PACE+own+(a-.10)/.08*PI, k=go*(1.-smoothstep(0.,HIP,VERTEX.y)); VERTEX.z+=sin(ph)*STEP*k; VERTEX.y+=max(0.,cos(ph))*STEP*.45*k; }
  VERTEX.y+=abs(sin(uTime*PACE+own))*STEP*.22*go;
#else
  /* the foot stands still on the ground while it bears, and is lifted forward: INSTANCE_CUSTOM.z is how far on it is in its step, by the ground it has covered */
  if(a>.03&&a<.47){ float ph=INSTANCE_CUSTOM.z+(a-.10)/.08*PI, k=1.-smoothstep(0.,HIP,VERTEX.y); VERTEX.z+=asin(sin(ph)*.995)*.6366*STEP*k; VERTEX.y+=max(0.,cos(ph))*STEP*.5*k*go; }
  VERTEX.y+=abs(sin(INSTANCE_CUSTOM.z))*STEP*.12*go;
#endif
#endif
#ifdef FORE
  { /* .w over nought: it feels before it with its forelegs; under nought: it draws them through its mouth */
    float w=INSTANCE_CUSTOM.w, r=length(VERTEX.xz), f=(a>.03&&a<.47&&VERTEX.z>abs(VERTEX.x)*1.1)?smoothstep(.008,.048,r):0., s=sign(VERTEX.x);
    if(w>0.){ VERTEX.y+=w*f*(.020+.016*sin(uTime*6.3+own+s*1.7)); VERTEX.z+=w*f*.008*sin(uTime*4.1+own+s); }
    else if(w<0.){ VERTEX.x*=1.+w*f*.75; VERTEX.z+=w*f*(.024+.007*sin(uTime*10.+own+s*1.57)); VERTEX.y+=-w*f*.005; } }
#endif
#ifdef BEND
  { float w=INSTANCE_CUSTOM.w; VERTEX.x+=w*VERTEX.z*VERTEX.z*3.6+sin(INSTANCE_CUSTOM.z*.5+VERTEX.z*70.)*.0016*go; }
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
