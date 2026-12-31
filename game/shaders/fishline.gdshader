shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
/* The line: a thread of twisted horsehair through the points `at` (src/fish.gd), never thinner than the eye can follow. Pale over dark water and dark over a pale sky, as a hair is seen against the light. UV.x: which point, UV.y: which side */
#include "res://shaders/common.gdshaderinc"
uniform float uLast=39.; uniform vec4 at[40]; /* xyz, and how much is seen of it there */
varying float vA; varying float vS; varying vec3 vW; varying float vT;
void vertex(){ int i=int(UV.x+.5); vec3 p=at[i].xyz, a=at[max(i-1,0)].xyz, b=at[min(i+1,int(uLast))].xyz, way=normalize(b-a+vec3(0.,1e-5,0.)), v=p-CAMERA_POSITION_WORLD; float d=length(v), px=d*2./(abs(PROJECTION_MATRIX[1][1])*VIEWPORT_SIZE.y); vec3 s=normalize(cross(way,v)); float h=max(.0030,px*1.7); vA=at[i].w*clamp(.0052/(px*.62),.55,1.); vS=UV.y; p+=s*UV.y*h; vW=p; vT=UV.x; POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(p,1.)); }
void fragment(){ vec3 n=normalize(vW-CAMERA_POSITION_WORLD); /* what stands behind it: the bright sky or the darker land and water */ float over=smoothstep(-.02,.06,n.y)*(1.-uNight); vec3 pale=vec3(.88,.83,.70)*clamp(uHor*1.12,vec3(.24,.28,.36),vec3(1.)), dark=vec3(.16,.13,.10); vec4 fg=fogAt(vW,CAMERA_POSITION_WORLD); /* the thread itself, and at its sides the line of ink all else is drawn with, so that it is seen on foam as on dark water */ float in_=1.-smoothstep(.30,.62,abs(vS)); ALBEDO=mix(mix(dark*.8,mix(pale,dark,over*.85),in_),fg.rgb,fg.a*.7); ALPHA=vA*mix(.38*(1.-smoothstep(.70,1.,abs(vS))),1.,in_); }
