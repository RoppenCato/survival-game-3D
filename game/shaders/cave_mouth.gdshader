/* The dark inside the cave's mouth: a box round the passage, and whatever is seen in it is the darker the deeper in it lies, from every side alike. src/cave.gd */
shader_type spatial;
render_mode unshaded, depth_draw_never, depth_test_disabled, cull_front, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
uniform sampler2D seen : hint_depth_texture, filter_nearest, repeat_disable;
varying flat vec3 vO;
void vertex(){ vO=MODEL_MATRIX[3].xyz; }
void fragment(){ vec4 v=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,texture(seen,SCREEN_UV).r,1.); vec3 p=(INV_VIEW_MATRIX*vec4(v.xyz/v.w,1.)).xyz-vO;
  float k=smoothstep(.85,-.05,p.z)*smoothstep(2.05,1.55,abs(p.x-.12))*smoothstep(3.75,3.15,p.y)*step(-1.6,p.z)*step(-1.2,p.y); if(k<.004) discard;
  ALBEDO=vec3(.022,.024,.029)*mix(1.,.07,uNight); ALPHA=k; FOG=vec4(0.); }
