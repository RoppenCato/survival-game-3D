/* The dark inside the cave's mouth, in front of the cliff's own face. After src/cave.js */
shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
void fragment(){ vec2 q=vec2((UV.x-.5)*2.,max(0.,(1.-UV.y)*1.12-.12)); ALBEDO=vec3(.030,.034,.042); ALPHA=smoothstep(1.02,.62,length(vec2(q.x,q.y*.94))); FOG=vec4(0.); }
