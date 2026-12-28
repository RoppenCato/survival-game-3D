shader_type spatial;
render_mode cull_disabled, shadows_disabled, blend_mix, depth_draw_never;
/* a crack in the ice: a white line with dark water at its sides, running out from the middle; and the shards in a hole (UV.y from 2). src/ice.gd */
#include "res://shaders/common.gdshaderinc"
instance uniform float age=1.; varying vec3 vW;
void vertex(){ vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; if(UV.y>1.5){ float b=sin(uTime*1.3+VERTEX.x*3.+VERTEX.z*2.)*.012; VERTEX.y+=b;
  /* the floes drift aside for him who is in the hole */ vec3 o=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz; vec2 m=o.xz+UV2-uHero.xz; float l=max(length(m),.02); VERTEX.xz+=m/l*max(0.,.62-l)*step(abs(uHero.y-o.y),2.2); vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; } }
void fragment(){ vec3 lum=mix(vec3(1.),vec3(.16,.22,.36),uNight)*mix(vec3(1.),uSunC,.35); float a=1.; vec3 c=vec3(.86,.92,.95);
  if(UV.y<1.5){ if(UV.x>age) discard; float w=abs(UV.y), k=1.-smoothstep(.22,.42,w); c=mix(vec3(.10,.22,.30),c,k); a=mix((1.-smoothstep(.55,1.,w))*.75,.95,k); } else { float r=UV.y-2.; /* its middle snowed, its rim clear blue */ c=mix(vec3(.36,.56,.66),c,smoothstep(.10,.24,r+(texture(uN,vW.xz*1.7).r-.5)*.35)); }
  vec4 f=fogAt(vW,CAMERA_POSITION_WORLD); ALBEDO=vec3(0.); EMISSION=mix(c*lum*.92,f.rgb,f.a); ALPHA=a; }
void light(){}
