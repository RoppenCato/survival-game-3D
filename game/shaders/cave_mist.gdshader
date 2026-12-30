/* What the fall throws up: soft sheets that turn to the eye, rising and thinning. INSTANCE_CUSTOM: four numbers of its own. After src/cave.js */
shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled, skip_vertex_transform, fog_disabled;
#include "res://shaders/common.gdshaderinc"
uniform vec3 at; uniform float open = 1.;
varying vec2 q; varying float f; varying float s;
void vertex(){ vec4 a=INSTANCE_CUSTOM; float t=fract(a.x+uTime*(.022+.02*a.y)); f=smoothstep(0.,.25,t)*(1.-t); s=a.z; q=VERTEX.xy; vec3 c=at+vec3((a.y-.5)*(3.+9.*t),t*17.,(a.z-.35)*(3.+15.*t)); vec3 v=(VIEW_MATRIX*vec4(c,1.)).xyz; v.xy+=q*(1.6+4.6*t); VERTEX=v; NORMAL=vec3(0.,0.,1.); }
void fragment(){ float r=length(q), n=texture(uN,q*.22+s+uTime*.01).r, a=(1.-smoothstep(.15,1.,r))*smoothstep(.34,.66,n+.12)*f*.15; ALBEDO=vec3(.62,.74,.78)*(.12+.75*uCvK.x*open)*uCvK.y; ALPHA=a; }
