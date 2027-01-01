/* What smoke hides from the ink. The line is drawn last, over the finished picture and by what is solid: behind smoke the trees and stones were gone and their outlines stood there alone. The same puffs once more: nothing of them
   is seen, but the picture's fourth channel (one everywhere, and nobody else's) grows by how much each of them hides, and shaders/ink_m.glsl lets the line sink by that. Added up: exp(-(a-1)) of what lies behind comes through */
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
#define VEIL
#include "res://shaders/smoke_puff.gdshaderinc"
void fragment(){
  float n=texture(uN,v*.12+q).r, n2=texture(uN,v*.31+q*3.).g, r=length(v)+(n-.5)*.55+(n2-.5)*.35; if(r>.92) discard;
  ALBEDO=vec3(0.); ALPHA=sqrt(-log(1.-min(thickAt(n,n2,r),.63)));
}
