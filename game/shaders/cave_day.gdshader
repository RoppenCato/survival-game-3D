/* The day outside, seen back out of the mouth: a picture taken as he went in, a little blurred */
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D view : source_color, filter_linear, repeat_disable;
void fragment(){ vec3 c=vec3(0.); for(int i=-1;i<=1;i++) for(int j=-1;j<=1;j++) c+=texture(view,UV+vec2(float(i),float(j))*.0035).rgb; ALBEDO=c/9.*1.55+.05; ROUGHNESS=0.; }
