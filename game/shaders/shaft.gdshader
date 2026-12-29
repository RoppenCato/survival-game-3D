/* Daylight falling through the smoke hole of a roof, seen in the smoke of the hearth. After village.js */
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
#include "res://shaders/common.gdshaderinc"
uniform float uDim=1.;      /* the north: a blue dusk falls in, not the noon of home (Terry, QA: "like lamps") */
varying float h;
void vertex(){ h=VERTEX.y; }
void fragment(){
  float f=abs(dot(normalize(NORMAL),VIEW)), s=texture(uN,vec2(UV.x*2.+uTime*.004,UV.y*.5-uTime*.016)).r, d=texture(uN,vec2(UV.x*3.,.3)).g;
  ALBEDO=lin(mix(vec3(.80,.88,1.),vec3(1.,.914,.753),uDim*2.-1.)); ALPHA=pow(f,1.8)*(.55+.9*s*d*2.)*smoothstep(0.,.35,h)*mix(1.,.55,1.-h)*(1.-uNight)*(1.-.6*uWx.w)*smoothstep(.6,2.2,length(VERTEX))*.075*uDim;
}
