shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, shadows_disabled;
/* A breath of colour on the piece he looks at. */
uniform vec3 tone = vec3(.3,.8,.3);
uniform float much = .15;   /* more on what is in the way of the piece in his hand */
global uniform float uNight;     /* by night it is no brighter than what lies about it */
#include "res://shaders/cut.gdshaderinc"
void vertex(){ VERTEX=cutPost(VERTEX,CUSTOM0.a); vO=VERTEX; VERTEX=leanOut(VERTEX); POSITION=PROJECTION_MATRIX*(MODELVIEW_MATRIX*vec4(VERTEX,1.)); POSITION.z+=.00002*POSITION.w; }
void fragment(){ if(cutOff()) discard; ALBEDO=tone*mix(1.,.30,uNight); ALPHA=much; }
