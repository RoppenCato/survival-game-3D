shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
/* the rainbow: a ring round the point across from the sun, and a paler one outside it with its colours turned about */
#include "res://shaders/common.gdshaderinc"
uniform float uK; varying vec2 vQ; varying vec3 vV;
void vertex(){ vQ=UV; vV=mat3(MODEL_MATRIX)*VERTEX; POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(vV,0.)); POSITION.z=POSITION.w*.00006; }
void fragment(){ float x=vQ.x, two=step(1.,vQ.y), h=normalize(vV).y; vec3 c=mix(vec3(.42,.34,.80),vec3(.26,.56,.86),smoothstep(.10,.32,x)); c=mix(c,vec3(.34,.72,.40),smoothstep(.30,.48,x)); c=mix(c,vec3(1.,.84,.34),smoothstep(.48,.64,x)); c=mix(c,vec3(1.,.46,.26),smoothstep(.66,.84,x)); float k=smoothstep(0.,.18,x)*(1.-smoothstep(.82,1.,x));
  /* it comes and goes along its way, and stands best low down */ float b=texture(uN,vec2(vQ.y*2.3,.37)).r; k*=(.45+1.0*smoothstep(.38,.62,b))*(1.-.45*smoothstep(.25,.65,h))*smoothstep(-.01,.05,h); ALBEDO=c*1.05; ALPHA=clamp(k*uK*mix(.34,.10,two),0.,1.); }
