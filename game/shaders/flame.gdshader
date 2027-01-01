/* Fire (Murray, AD, 2026-12-28; Robin: "The fire needs updating to look better. Now it looks out of place"): tongues that stand among the sticks and are eaten away by the air that rises through
   them, no edge drawn round any of them: white-hot at the foot, yellow, orange, a thin red where they let go. Under them a bed of coals, round them by night a little of their own light in the air; sparks.
   CUSTOM0: where the card stands (x, z), its own number 0..1, and how high it is; 3 a spark, 4 the coals, 5 the light in the air (src/flame.gd) */
shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "res://shaders/common.gdshaderinc"
instance uniform float size = 1.;
instance uniform float turn = 0.;
instance uniform float tall = 1.;       // lower under a kettle, or its tongues came up through the bottom
instance uniform float borne = 0.;      // 1: in somebody's hand, who does not thin out before the eye either
instance uniform float upright = .75;   // how much it rises straight up whatever carries it leans
varying vec2 v; varying flat float k; varying flat float spark; varying flat float sort; varying flat float there;
void vertex(){
  vec4 a=CUSTOM0; v=vec2(VERTEX.x+.5,VERTEX.y); k=fract(a.z+turn); spark=0.; sort=0.;
  vec3 at=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz; mat3 vm=mat3(VIEW_MATRIX); vec3 up=normalize(MODEL_MATRIX[1].xyz); up=normalize(mix(up,vec3(0.,1.,0.),upright));
  /* a fire on a post or in a basket over his head thins out before the eye with what bears it (thing.gdshaderinc, THIN): it hung in the air alone */
  { vec3 fp=at-uEye, ch=uHero+vec3(0.,1.35,0.)-uEye; float cl=max(length(ch),.1); there=borne>.5||at.y<uHero.y+1.5?1.:max(clamp((length(fp)-3.)/.9,0.,1.),smoothstep(cl-.9,cl-.25,dot(fp,ch)/cl)); }
  if(a.w<2.){ vec3 c=at+(MODEL_MATRIX*vec4(a.x*size,0.,a.y*size,0.)).xyz; vec3 r=vec3(VIEW_MATRIX[0].x,VIEW_MATRIX[1].x,VIEW_MATRIX[2].x);
    c+=r*VERTEX.x*.74*(.45+.55*a.w)*size+up*(VERTEX.y*1.18*tall-.05)*a.w*size; VERTEX=(VIEW_MATRIX*vec4(c,1.)).xyz; }
  else if(a.w<3.5){ /* a spark: born in the fire, drawn up and aside, gone after a second or two */
    sort=1.; float t=uTime*(.34+.22*k)+k*7., n=floor(t), f=t-n, s1=fract(sin(n*12.9+k*78.2)*43758.5), s2=fract(s1*57.31), s3=fract(s2*91.7);
    spark=1.-smoothstep(.55,1.,f); spark*=step(s3,.55); float h=f*(1.1+1.5*s2)*size*1.25;
    vec3 c=at+vec3((s1-.5)*.34*size+sin(f*7.+s1*6.)*.10*size*f*2.+uWind.x*h*h*.10,.35*size+h,(s2-.5)*.34*size+cos(f*6.+s2*6.)*.10*size*f*2.+uWind.y*h*h*.10);
    float w=(.007+.009*s3)*(.6+.4*size)*(1.-.5*f); VERTEX=(VIEW_MATRIX*vec4(c,1.)).xyz+vec3(VERTEX.x,VERTEX.y-.5,0.)*w*vec3(1.,1.9,1.); }
  else if(a.w<4.5){ /* only where there is a bed for them: not on a torch, nor on a beast that burns */ sort=2.; float r=step(.5,size)*size*.74; VERTEX=(VIEW_MATRIX*vec4(at+vec3(VERTEX.x*r,.012,(VERTEX.y-.5)*r),1.)).xyz; }
  else { sort=3.; VERTEX=(VIEW_MATRIX*vec4(at+vec3(0.,.42*size,0.),1.)).xyz+vec3(VERTEX.x,VERTEX.y-.5,0.)*size*3.4*step(.004,uNight); }
}
/* what glows, from the red that is nearly out to the white in its heart: four flat washes that run into one another */
vec3 glow(float h){ vec3 c=mix(vec3(.62,.085,.012),vec3(1.18,.36,.045),smoothstep(.10,.30,h)); c=mix(c,vec3(1.50,.80,.17),smoothstep(.36,.56,h)); return mix(c,vec3(1.72,1.42,.78),smoothstep(.70,.95,h)); }
void fragment(){
  PREMUL_ALPHA_FACTOR=1.;
  if(sort>2.5){ float r=length((v-.5)*2.), g=max(1.-r,0.); ALBEDO=vec3(1.,.40,.10)*g*g*g*.20*uNight*(.92+.08*sin(uTime*7.3+k*6.)); ALPHA=0.; }
  else if(sort>1.5){ vec2 p=(v-.5)*2.; float r=length(p); if(r>1.) discard; float b=texture(uN,v*.62+k).r, c=texture(uN,v*1.9+k*2.).g, w=texture(uN,v*.35+vec2(uTime*.021,-uTime*.034)).b, h=(smoothstep(.40,.66,b*.45+c*.55)*.75+.35*w)*(1.-smoothstep(.45,1.,r+(b-.5)*.5)); float al=smoothstep(.08,.34,h); ALBEDO=glow(h*.78)*al*.95; ALPHA=al*.80; }
  else if(sort>.5){ float r=length((v-.5)*2.); if(r>1.) discard; float al=spark*(1.-r*r); ALBEDO=mix(vec3(1.6,.78,.20),vec3(1.0,.26,.05),1.-spark)*al; ALPHA=al*.6; }
  else {
    float y=v.y, t=uTime*(.55+k*.22)+k*9.;
    float n1=texture(uN,vec2(k*3.1+.1,y*.11-t*.42)).r-.5, n2=texture(uN,vec2(v.x*.17+k*1.7,y*.19-t*.86)).g-.5, n3=texture(uN,vec2(v.x*.46+k*2.3,y*.40-t*1.55)).b-.5, n4=texture(uN,vec2(v.x*.95+k*5.1,y*.80-t*2.3)).r-.5;
    float lean=n1*1.9*y+n2*1.1*y*y; lean/=1.+.8*abs(lean);
    float x=(v.x-.5)*2.+lean, w=.60*pow(max(1.-y,0.),.72)*smoothstep(-.16,.20,y)+.02, d=1.-abs(x)/w;
    /* the air bites into it more the higher it is, until only licks are left that have let go of it */
    float h=d*(1.-.30*y)+(n2*1.9+n3*1.5)*smoothstep(.02,.65,y)+n4*.75*y-.62*y*y; h*=1.-smoothstep(.72,1.,abs(v.x-.5)*2.); h=min(h,(1.-y)*3.2);
    if(h<.015) discard;
    float ft=smoothstep(.04,.34,y+n2*.12), al=smoothstep(.015,.26,h)*mix(.10,1.,ft)*smoothstep(0.,.10,y)*mix(.96,.62,y); /* thin and red among the sticks, where it takes its breath */
    ALBEDO=glow(h*mix(1.20,.52,smoothstep(.12,.85,y))*mix(.42,1.,ft))*al; ALPHA=al*mix(.90,.72,uNight);
  }
  ALBEDO*=there; ALPHA*=there;
}
