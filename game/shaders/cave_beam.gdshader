/* Day that falls through a hole in the roof into the old cave, seen in the damp of the air: soft at its sides, brightest at the hole and gone before it is down. high: how long the beam is */
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_front, shadows_disabled, fog_disabled;
#include "res://shaders/common.gdshaderinc"
uniform float high = 20.; uniform float strong = .06;
varying float h; varying vec3 vW;
void vertex(){ h=VERTEX.y; vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
  float f=abs(dot(normalize(NORMAL),VIEW)), a=texture(uN,vec2(vW.x*.05+vW.z*.04+uTime*.003,vW.y*.022-uTime*.006)).r, b=texture(uN,vec2(vW.x*.13-vW.z*.11,vW.y*.05-uTime*.010)).b;
  float down=(1.-h)*high; ALBEDO=vec3(.80,.90,.86); ALPHA=f*f*f*(.45+.75*a+.35*b)*exp(-down*.030)*smoothstep(0.,.16,h)*uCvK.x*uCvK.y*strong*smoothstep(1.5,7.,-(VIEW_MATRIX*vec4(vW,1.)).z);
}
