/* What is cut into the rock: a picture laid on it (tools/world/cave_dress.js) */
shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
uniform sampler2D mark : source_color, filter_linear_mipmap, repeat_disable; uniform vec4 torch;
varying vec3 vW;
void vertex(){ vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){ vec4 c=texture(mark,UV); vec3 from; float d=distance(vW,torch.xyz); ALBEDO=c.rgb*(.05+2.2*pow(dayUnder(vW,NORMAL,from),.7)*uCvK.x+torch.w*1.1/(1.+d*d*.12))*uCvK.y; ALPHA=c.a; FOG=vec4(0.); }
