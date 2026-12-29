/* What is shut up in the ice (src/stair.gd): a dark shape, blue at its edges, its form just told where the torch is close. */
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
#include "res://shaders/common.gdshaderinc"
uniform vec4 torch;
varying vec3 vW; varying vec3 vN;
void vertex(){ vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vN=normalize((MODEL_MATRIX*vec4(NORMAL,0.)).xyz); }
void fragment(){ vec3 n=normalize(vN), V=normalize(CAMERA_POSITION_WORLD-vW), L=torch.xyz-vW; float d=length(L), on=torch.w*exp(-d*.20), k=max(dot(n,L/d),0.);
  ALBEDO=vec3(0.); EMISSION=vec3(.020,.045,.075)*(.25+on)+vec3(.12,.20,.26)*on*(.25+k)+vec3(.10,.22,.32)*pow(1.-max(dot(n,V),0.),3.)*on; FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
void light(){}
