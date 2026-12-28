shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
/* The brush on the ground: a ring of short strokes. VERTEX.x: how far round, y: the inner or the outer edge. at: x, z, how wide. */

#include "res://shaders/common.gdshaderinc"
#include "res://shaders/land.gdshaderinc"
uniform vec3 at; uniform vec3 tone; varying float vR; varying float vS;
void vertex(){ vR=VERTEX.x; vS=VERTEX.y; float a=vR*6.28318; vec2 p=at.xy+vec2(cos(a),sin(a))*(at.z+vS*.045); vec3 w=vec3(p.x,hAt(p).r+.05,p.y); POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.)); POSITION.z+=.002*POSITION.w; }
void fragment(){ float n=max(14.,floor(at.z*16.)), d=abs(fract(vR*n)-.5); ALBEDO=tone; ALPHA=.85*(1.-smoothstep(.30,.36,d))*(1.-smoothstep(.6,1.,abs(vS))); }
