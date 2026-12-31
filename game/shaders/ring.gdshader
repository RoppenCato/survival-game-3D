shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
/* a ring that opens on the water: the sea, or a lake at the height it is set at */
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/waves.gdshaderinc"
varying vec3 vW; varying vec2 vQ; varying float vK; varying flat vec3 vO;
void vertex(){ vQ=VERTEX.xz; vK=INSTANCE_CUSTOM.r; vO=MODEL_MATRIX[3].xyz; vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; w.y+=level(w.xz,INSTANCE_CUSTOM.g,INSTANCE_CUSTOM.b,uTime)+.025; vW=w; POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.)); }
/* no white line: a low wave, light from the sky on its outer side and dark behind, broken here and there */
void fragment(){ float br=texture(uN,vQ*.23+vW.xz*.11).r, an=atan(vQ.y,vQ.x), sh=dot(vO,vec3(2.1,0.,1.3)), r=length(vQ)+.022*sin(an*3.+sh)+.014*sin(an*5.-sh*1.7+uTime*.6)+.008*sin(an*9.+sh*.6), hi=exp(-pow((r-.84)/.060,2.))+.40*exp(-pow((r-.54)/.05,2.)), lo=exp(-pow((r-.72)/.075,2.))+.35*exp(-pow((r-.44)/.06,2.)); float k=vK*mix(.35,1.,smoothstep(.38,.62,br)), a=hi*.46*k, b=lo*.22*k; if(a+b<.012) discard; ALBEDO=(uHor*mix(1.,.8,uNight)*a+vec3(.03,.16,.20)*mix(1.,.2,uNight)*b)/(a+b); ALPHA=min(a+b,.6); }
