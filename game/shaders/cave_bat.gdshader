/* A bat: a small dark body, two wings that beat, each at its own pace. After src/cave.js */
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform vec4 torch; varying vec3 vW;
#include "res://shaders/common.gdshaderinc"
void vertex(){ float h=float(INSTANCE_ID)*1.7, f=sin(uTime*(21.+mod(h,5.))+h); VERTEX.y+=abs(VERTEX.x)*f*.95; VERTEX.x*=1.-.25*abs(f); vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){ float d=distance(vW,torch.xyz); ALBEDO=(vec3(.004,.004,.005)*(.3+.7*uCvK.x)+vec3(.075,.042,.024)*torch.w/(1.+d*d*.10))*uCvK.y; ROUGHNESS=0.; }
