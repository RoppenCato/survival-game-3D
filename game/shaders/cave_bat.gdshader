/* A bat: a small dark body, two wings that beat, each at its own pace. After src/cave.js */
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
void vertex(){ float h=float(INSTANCE_ID)*1.7, f=sin(uTime*(21.+mod(h,5.))+h); VERTEX.y+=abs(VERTEX.x)*f*.95; VERTEX.x*=1.-.25*abs(f); }
void fragment(){ ALBEDO=vec3(.013,.010,.010)*(.5+.8*uCvK.x); ROUGHNESS=0.; }
