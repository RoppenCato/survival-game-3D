/* The water in a trough within doors: dark, a slow glint of the door's light. src/indoors.gd (_water) */
shader_type spatial;
render_mode unshaded, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
varying vec3 vW;
void vertex(){ vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){ vec3 v=normalize(CAMERA_POSITION_WORLD-vW); float a=texture(uN,vW.xz*.9+uTime*.011).r-texture(uN,vW.zx*.8-uTime*.009).r, fr=.05+.95*pow(1.-clamp(v.y,0.,1.),4.);
  ALBEDO=skyLight(vec3(.050,.066,.060),vec3(0.,1.,0.))*.6+uHor*fr*.30*smoothstep(-.25,.35,a); ROUGHNESS=0.; FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
