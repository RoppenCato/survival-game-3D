/* Fire: a handful of cards turned to the eye, each a tongue that licks upwards, in three flat colours; and sparks that rise out of it. After world.js flame.
   CUSTOM0: where the card stands (x, z), its own number 0..1, how high it is; over 2: a spark */
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "res://shaders/common.gdshaderinc"
instance uniform float size = 1.;
instance uniform float turn = 0.;
varying vec2 v; varying flat float k; varying flat float spark;
void vertex(){
  vec4 a=CUSTOM0; v=vec2(VERTEX.x+.5,VERTEX.y); k=fract(a.z+turn); spark=0.;
  vec3 at=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz; mat3 vm=mat3(VIEW_MATRIX); vec3 up=normalize(MODEL_MATRIX[1].xyz); up=normalize(mix(up,vec3(0.,1.,0.),.75));
  if(a.w<2.){ vec3 c=at+(MODEL_MATRIX*vec4(a.x*size,0.,a.y*size,0.)).xyz; vec3 r=vec3(VIEW_MATRIX[0].x,VIEW_MATRIX[1].x,VIEW_MATRIX[2].x);
    c+=r*VERTEX.x*.78*a.w*size+up*VERTEX.y*1.12*a.w*size; VERTEX=(VIEW_MATRIX*vec4(c,1.)).xyz; }
  else { /* a spark: born in the fire, drawn up and aside, gone after a second or two */
    float t=uTime*(.34+.22*k)+k*7., n=floor(t), f=t-n, s1=fract(sin(n*12.9+k*78.2)*43758.5), s2=fract(s1*57.31), s3=fract(s2*91.7);
    spark=1.-smoothstep(.55,1.,f); spark*=step(s3,.55); float h=f*(1.1+1.5*s2)*size*1.25;
    vec3 c=at+vec3((s1-.5)*.34*size+sin(f*7.+s1*6.)*.10*size*f*2.+uWind.x*h*h*.10,.35*size+h,(s2-.5)*.34*size+cos(f*6.+s2*6.)*.10*size*f*2.+uWind.y*h*h*.10);
    float w=(.010+.012*s3)*(.6+.4*size)*(1.-.5*f); VERTEX=(VIEW_MATRIX*vec4(c,1.)).xyz+vec3(VERTEX.x,VERTEX.y-.5,0.)*w*vec3(1.,1.7,1.); }
}
void fragment(){
  if(spark>0.){ float r=length((v-.5)*2.); if(r>1.) discard; ALBEDO=mix(vec3(1.35,.62,.14),vec3(.95,.24,.05),1.-spark); ALPHA=spark*(1.-r*r); }
  else {
    float y=v.y, t=uTime*(.42+k*.16);
    float w1=texture(uN,vec2(k*3.1+.1,y*.10-t*.55)).r-.5, w2=texture(uN,vec2(v.x*.22+k*1.7,y*.16-t)).g-.5, w3=texture(uN,vec2(v.x*.5+k,y*.30-t*1.5)).b-.5;
    float lean=(w1*2.2+w2*.8)*y*y+w1*.35*y; lean/=1.+.85*abs(lean);      // however it leans it stays on its card, which would cut it off straight
    float x=(v.x-.5)*2.+lean, hw=.62*pow(max(1.-y,0.),.62)*smoothstep(-.10,.24,y), s=(hw-abs(x))/.62+w2*1.15*smoothstep(.12,.8,y)+w3*.35*y-.80*y*y*y-.9*smoothstep(.76,1.,abs(v.x-.5)*2.), e=fwidth(s)*.9+.012;
    if(s<.02-e) discard;
    vec3 c=mix(vec3(1.02,.30,.05),vec3(1.38,.66,.14),smoothstep(.20-e*2.,.24+e*2.,s)); c=mix(c,vec3(1.55,1.20,.58),smoothstep(.50+y*.30-e*2.,.55+y*.30+e*2.,s)); c=mix(c,vec3(.80,.20,.06),smoothstep(.55,1.,y)*.5);
    ALBEDO=c; ALPHA=.92*smoothstep(.02-e,.02+e,s);
  }
}
