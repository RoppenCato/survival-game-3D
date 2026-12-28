shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
/* and the weapon itself, warm along its edges */
instance uniform float ripe=0.; varying float far;
void vertex(){ VERTEX+=NORMAL*.006; }
void fragment(){ float e=1.-abs(dot(normalize(NORMAL),normalize(VIEW))); ALBEDO=vec3(1.,.70,.28); ALPHA=ripe*mix(.28,.85,e*e); }
