/* A cloud of earth thrown up from the ground: soft cards that fly out the way they were thrown, stop in the air, widen and thin away. It needs nobody to look after it:
   its age is reckoned from when it was born. CUSTOM0: four chances of each card's own (src/dust.gd) */
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "res://shaders/common.gdshaderinc"
instance uniform float born = -99.;
instance uniform float size = 1.;
instance uniform float snow = 0.; instance uniform float lit = 0.; /* fires burn round it: how much of their light it takes */
instance uniform vec3 way = vec3(0.);
varying vec2 v; varying float k; varying vec3 vW; varying flat float q;
void vertex(){
  vec4 a=CUSTOM0; float life=.75+a.z*.65, t=(uTime-born)/life; k=t; q=a.y; v=VERTEX.xy;
  float go=(1.-exp(-t*life*4.5))/4.5; vec2 u=vec2(cos(a.x*6.28),sin(a.x*6.28));
  vec3 p=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz+way*go*(.45+a.y*.9)+vec3(u.x,0.,u.y)*go*(.4+a.w*1.1)*size+vec3(uWind.x,0.,uWind.y)*t*t*.25+vec3(0.,(.06+go*(.25+a.z*.75)+t*.06)*size,0.);
  float r=(t<0.||t>1.)?0.:(.08+.24*sqrt(t)+a.w*.08)*size, s=a.w*6.28+t*(a.x-.5)*2.; vW=p; vec4 c=VIEW_MATRIX*vec4(p,1.);
  VERTEX=c.xyz+vec3(mat2(vec2(cos(s),sin(s)),vec2(-sin(s),cos(s)))*VERTEX.xy*r,0.);
}
void fragment(){
  float n=texture(uN,v*.14+q).r, n2=texture(uN,v*.33+q*3.).g, r=length(v)+(n-.5)*.55+(n2-.5)*.35; if(r>.92) discard;
  float up=smoothstep(-.5,.6,v.y+(n-.5)*.9);
  vec3 c=mix(mix(vec3(.24,.165,.075),vec3(.52,.40,.21),up),mix(vec3(.56,.66,.80),vec3(.90,.94,1.),up),snow);
  ALBEDO=skyAt(c,vW,vec3(0.,1.,0.))*1.2+c*sunOn(vW)*.30+c*vec3(1.,.56,.24)*lit; ALPHA=smoothstep(0.,.06,k)*(1.-smoothstep(.30,1.,k))*mix(.62,.40,step(.1,snow)*step(snow,.9))*(1.-smoothstep(.22,.92,r))*mix(1.,smoothstep(1.5,6.5,distance(vW,uEye)),smoothstep(1.1,1.8,size)); /* a great cloud is thin right before the eye: one sees through it what comes next; the dust of a stone (.42) is thinner */
}
