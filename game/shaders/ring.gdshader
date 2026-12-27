shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
/* a ring that opens on the water */
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/waves.gdshaderinc"
varying vec2 vQ; varying float vK;
void vertex(){ vQ=VERTEX.xz; vK=INSTANCE_CUSTOM.r; vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; w.y=level(w.xz,INSTANCE_CUSTOM.g,INSTANCE_CUSTOM.b,uTime)+.025; POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.)); }
void fragment(){ float r=length(vQ)+(texture(uN,vQ*.35+uTime*.02).r-.5)*.16; float a=(1.-smoothstep(.0,.10,abs(r-.82)))+.45*(1.-smoothstep(.0,.07,abs(r-.52))); a*=vK; if(a<.02) discard; ALBEDO=vec3(.86,.93,.92)*mix(1.,.38,uNight); ALPHA=min(a,.8); }
