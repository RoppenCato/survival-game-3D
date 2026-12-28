shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
/* Flames on a card that always faces the eye. INSTANCE_CUSTOM: which flame it is, how large. */
global uniform float uTime; global uniform sampler2D uN : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec2 v; varying float k;
void vertex(){ v=vec2(VERTEX.x+.5,VERTEX.y); k=INSTANCE_CUSTOM.r; vec4 c=VIEW_MATRIX*vec4(MODEL_MATRIX[3].xyz,1.); c.xy+=vec2(VERTEX.x*.78,VERTEX.y*.98)*INSTANCE_CUSTOM.g; POSITION=PROJECTION_MATRIX*c; }
void fragment(){ float y=v.y, t=uTime*(.42+k*.16); float w1=texture(uN,vec2(k*3.1+.1,y*.10-t*.55)).r-.5, w2=texture(uN,vec2(v.x*.22+k*1.7,y*.16-t)).g-.5, w3=texture(uN,vec2(v.x*.5+k,y*.30-t*1.5)).b-.5;
  float x=(v.x-.5)*2.+(w1*2.2+w2*.8)*y*y+w1*.35*y; float hw=.62*pow(max(1.-y,0.),.62)*smoothstep(-.10,.24,y); float s=(hw-abs(x))/.62+w2*1.15*smoothstep(.12,.8,y)+w3*.35*y; float e=fwidth(s)*.9+.012; if(s<.02-e) discard;
  vec3 c=mix(vec3(1.02,.30,.05),vec3(1.38,.66,.14),smoothstep(.20-e*2.,.24+e*2.,s)); c=mix(c,vec3(1.55,1.20,.58),smoothstep(.50+y*.30-e*2.,.55+y*.30+e*2.,s)); c=mix(c,vec3(.80,.20,.06),smoothstep(.55,1.,y)*.5); ALBEDO=c; ALPHA=.92*smoothstep(.02-e,.02+e,s); }
