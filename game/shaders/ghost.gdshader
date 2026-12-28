shader_type spatial;
render_mode unshaded, cull_back, depth_draw_always, shadows_disabled;
/* A piece not yet laid: its own colours seen a little through, with a tone over them that says whether it would stand; pale when he lacks what it costs. */
#include "res://shaders/common.gdshaderinc"
uniform vec3 tone = vec3(.3,.8,.3); uniform float much = .16; uniform float pale = 0.;
#ifdef CUT
#include "res://shaders/cut.gdshaderinc"
#endif
varying vec3 vC; varying vec3 vN;
void vertex(){
#ifdef CUT
  VERTEX=cutPost(VERTEX,CUSTOM0.a); vO=VERTEX;
#endif
  vC=lin(CUSTOM0.rgb); vN=normalize(MODEL_NORMAL_MATRIX*NORMAL); }
void fragment(){
#ifdef CUT
  if(cutOff()) discard;
#endif
  vec3 n=normalize(vN); float l=toon(dot(n,uSunD)); vec3 c=skyLight(vC,n)*1.15+vC*uSunI/PI*l*.92;
  float g=dot(c,vec3(.3,.6,.1)); c=mix(c,vec3(g)*vec3(.86,.94,1.12)+.03,pale*.80); float rim=1.-abs(dot(normalize(VIEW),NORMAL));
  c=mix(c,tone*(.30+.75*g+.25*l),much); c+=tone*(rim*rim*.28+.02); ALBEDO=c; ALPHA=mix(.84,.55,pale); }
