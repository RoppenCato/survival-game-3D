/* The black water at the bottom of the deep, white where the fall strikes it. After src/cave.js */
shader_type spatial;
render_mode unshaded, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
uniform vec2 at;
varying vec3 vW;
void vertex(){ vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){ vec2 q=vW.xz-at; float T=uTime, d=length(q), n=texture(uN,vW.xz*.10+vec2(T*.02,-T*.03)).b, r=texture(uN,vec2(d*.16-T*.16,atan(q.y,q.x)*.3)).g, f=smoothstep(.50,.66,n*.5+r*.5+.32*exp(-d*.30)); ALBEDO=mix(vec3(.010,.022,.030),vec3(.34,.46,.50)*(.15+.6*uCvK.x),f*exp(-d*.12))*uCvK.y; ROUGHNESS=0.; FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
