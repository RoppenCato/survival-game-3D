/* Smoke over a fire or out of a roof: soft puffs that rise, widen and go with the wind. After world.js smoke. CUSTOM0: when it is born 0..1, three chances */
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "res://shaders/smoke_puff.gdshaderinc"
void fragment(){
  float n=texture(uN,v*.12+q).r, n2=texture(uN,v*.31+q*3.).g, r=length(v)+(n-.5)*.55+(n2-.5)*.35; if(r>.92) discard;
  vec3 c=mix(smoke_col*vec3(.62,.64,.70),smoke_col*.95,smoothstep(-.35,.45,v.y+v.x*-.4+(n-.5)*.9))*burnt;
  c*=1.-.68*uNight; c+=vec3(.62,.25,.07)*over_fire*uNight*exp(-high*.55)*(.5+n); ALBEDO=mix(c,uFogC,k*.28);
  ALPHA=thickAt(n,n2,r);
}
