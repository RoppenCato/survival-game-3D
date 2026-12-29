/* The smoke of a village as it is seen from another island (src/sights.gd): one tall soft column to a place, that melts in where the smoke of its own fires (smoke.gdshader) is let go of, and stands in the same haze as the land under it.
   All of them are one drawing. CUSTOM0: when a puff is born 0..1, three chances. INSTANCE_CUSTOM: x its turn, y how thick, z how much of a fire's light lies on its foot by night */
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "res://shaders/common.gdshaderinc"
uniform vec3 smoke_col = vec3(.6);
const float TALL = 74.; const vec2 NEAR = vec2(230., 430.);
varying vec2 v; varying float k; varying float nr; varying flat float q; varying flat float fire; varying vec3 vW;
void vertex(){
  vec4 a=CUSTOM0; vec3 o=MODEL_MATRIX[3].xyz; float d=length(uEye.xz-o.xz), t=fract(a.x+uTime*.013+INSTANCE_CUSTOM.x), h=t*TALL; k=t; q=a.y; v=VERTEX.xy; fire=INSTANCE_CUSTOM.z;
  nr=INSTANCE_CUSTOM.y*smoothstep(NEAR.x,NEAR.y,d);
  vec2 w=uWind/max(1.,length(uWind)*1.4); vec3 p=o+vec3(w.x*h*h*.0062+sin(uTime*.11+t*8.)*t*2.4,h,w.y*h*h*.0062+cos(uTime*.09+t*7.)*t*2.2);
  float r=(1.1+pow(t,.8)*8.4+a.z*1.6)*(nr>.004?1.:0.), s=a.w*6.28+t*.9; vec4 c=VIEW_MATRIX*vec4(p,1.); vW=p;
  VERTEX=c.xyz+vec3(mat2(vec2(cos(s),sin(s)),vec2(-sin(s),cos(s)))*VERTEX.xy*r,0.);
}
void fragment(){
  float n=texture(uN,v*.11+q).r, r=length(v)+(n-.5)*.5; if(r>.92) discard;
  vec3 c=mix(smoke_col*vec3(.62,.64,.70),smoke_col*.95,smoothstep(-.35,.45,v.y+v.x*-.4+(n-.5)*.9)); vec4 g=fogAt(vW,uEye); c=mix(c,g.rgb*.80,.30+.62*uNight); /* a shade darker than the haze behind it, by night hardly more than that */ c+=vec3(.62,.25,.07)*fire*uNight*exp(-k*TALL*.13)*(.5+n);
  ALBEDO=mix(c,g.rgb,g.a*.8); ALPHA=smoothstep(0.,.05,k)*(1.-smoothstep(.45,1.,k))*.46*nr*(1.-.45*uNight)*(1.-smoothstep(.18,.92,r));
}
