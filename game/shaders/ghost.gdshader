shader_type spatial;
render_mode unshaded, cull_back, depth_draw_always, shadows_disabled;
/* A piece not yet laid: its own colours seen a little through, with a tone over them that says whether it would stand; pale when he lacks what it costs. */
#include "res://shaders/common.gdshaderinc"
uniform vec3 tone = vec3(.3,.8,.3); uniform float much = .16; uniform float pale = 0.;
uniform vec4 lit = vec4(0.);      /* the point he holds it by, in the world; w: 1 there is one */
#ifdef CUT
#include "res://shaders/cut.gdshaderinc"
#endif
varying vec3 vC; varying vec3 vN; varying vec3 vP;
void vertex(){
#ifdef CUT
  VERTEX=cutPost(VERTEX,CUSTOM0.a); vO=VERTEX; VERTEX=leanOut(VERTEX);
#endif
  vC=lin(CUSTOM0.rgb); vN=normalize(MODEL_NORMAL_MATRIX*NORMAL); vP=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
#ifdef CUT
  if(cutOff()) discard;
#endif
  vec3 n=normalize(vN); float l=toon(dot(n,uSunD)); vec3 c=skyLight(vC,n)*1.15+vC*uSunI/PI*l*.92;
  float g=dot(c,vec3(.3,.6,.1)); c=mix(c,vec3(g)*vec3(.86,.94,1.12)+.03,pale*.80); float rim=1.-abs(dot(normalize(VIEW),NORMAL)); vec3 told=tone*mix(1.,.45,uNight);
  c=mix(c,told*(.30+.75*g+.25*l),much); c+=told*(rim*rim*.28+.02); if(lit.w>0.){ float q=1.-smoothstep(.05,.62,distance(vP,lit.xyz)); c=mix(c,(c*vec3(1.75,1.45,1.05)+vec3(.20,.115,.03)),q*q); } ALBEDO=c; ALPHA=mix(.84,.55,pale); }
