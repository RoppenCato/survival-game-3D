/* The fall in the deep: strips of water that thin out and break up as they go down. After src/cave.js */
shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
uniform float speed = .62; uniform float thick = .92; uniform vec4 torch; uniform float open = 1.;
varying vec3 vW;
void vertex(){ vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){ vec2 u=UV; float h=u.y, y=pow(h,.62), e=1.-abs(u.x-.5)*2., T=uTime, k=uCvK.x*open; float a=texture(uN,vec2(u.x*.62,y*1.5-T*speed)).b, b=texture(uN,vec2(u.x*1.7+.3,y*2.6-T*speed*1.35)).g, c=texture(uN,vec2(u.x*3.6,y*3.2-T*speed*1.6)).b; float s=a*.5+b*.3+c*.2; float rg=texture(uN,vec2(y*.9-T*.10,u.x*.3)).r; e=smoothstep(.02+.5*(rg-.35),.55+.5*(rg-.35),e);
  float al=smoothstep(.40-.08*e,.66,s+.16*e-.08+.10*(rg-.5))*e*thick; float lit=mix(.075,.12,open)+.62*k*mix(1.,.22,smoothstep(.25,.85,h)); vec3 col=mix(vec3(.30,.46,.52),vec3(.86,.95,.96),smoothstep(.50,.70,s))*lit*uCvK.y; float d=distance(vW,torch.xyz); col+=vec3(1.,.66,.36)*torch.w*.05/(1.+d*d*.04);
  ALBEDO=col; ALPHA=al*mix(smoothstep(.0,.05,h),1.,open)*(1.-smoothstep(.86,1.,h)*.8); FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
