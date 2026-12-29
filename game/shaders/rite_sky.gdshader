shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
/* The sky of the rite (src/rite.gd): one great wheel of cloud that turns slowly about an open eye, behind the altar as he stands before it. Below it the last red of the day, and it takes some of that on its belly.
   much: 0 a few arms of cloud, 1 a whole lid; eye: how wide the eye is (1 as it is; it opens until the sky is clear); fade: whether it is there at all; hub: its middle (x, z); turn: how far it has gone round; warm: how red the day's last light is; root: how bright it is lit from within, and from: where (x, z, from its middle): there the strokes of lightning come out of it */
#include "res://shaders/common.gdshaderinc"
uniform vec2 hub; uniform float much = 0.; uniform float eye = 1.; uniform float fade = 0.; uniform float turn = 0.; uniform float warm = 1.; uniform vec3 back = vec3(0.,0.,-1.); uniform float root = 0.; uniform vec2 from = vec2(0.);
varying vec3 vP;
void vertex(){ vP=VERTEX+vec3(hub.x,uEye.y+235.,hub.y); POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(vP,1.)); POSITION.z=POSITION.w*.000056; }
float nz(vec2 p){ return texture(uN,p).r; }
vec2 rot(vec2 q,float a){ float c=cos(a), s=sin(a); return vec2(q.x*c-q.y*s,q.x*s+q.y*c); }
void fragment(){ vec2 q=(vP.xz-hub)/400.; float r=length(q); if(r>5.2||fade<.004) discard; float ey=.21*eye, lr=log(r+.05);
  /* two layers, the inner one a little quicker: each is a picture wound up round the middle */
  vec2 a=rot(q/max(r,.001),2.15*lr-turn), b=rot(q/max(r,.001),1.75*lr-turn*1.22+2.); float rr=pow(r,.42);
  float n1=nz(a*rr*.23+.31), n2=nz(b*rr*.52+.77), n3=nz(a*rr*1.15+.13), n4=nz(rot(q,-turn*.7)*.33); float arm=.5+.5*sin(atan(a.y,a.x)*4.+n1*5.+n4*2.);
  float d=n1*.42+n2*.30+n3*.16+arm*.22, x=clamp((d-.36)/.42,0.,1.); /* how high the lid is here: its ridges hang low, its furrows go up into the dark */
  float cov=mix(smoothstep(.50,.66,d),1.,smoothstep(.35,1.,much))*smoothstep(0.,.25,much), wall=smoothstep(ey*.80,ey*1.22,r+(n2-.5)*.10*eye+(n3-.5)*.05*eye);
  float far=clamp(dot(normalize(q+vec2(.0001)),back.xz)*.5+.5,0.,1.), out_=smoothstep(.5,3.4,r);
  vec3 c=mix(vec3(.010,.013,.022),vec3(.040,.047,.070),smoothstep(.18,.52,x)); c=mix(c,vec3(.090,.100,.135),smoothstep(.52,.86,x)); 
  /* strokes along the way it turns, as a brush would lay them */ c*=.84+.42*nz(vec2(lr*2.6+n1*.3,(atan(a.y,a.x)/TAU)*3.));
  /* the red under it, on the ridges that look at the horizon */ float red=warm*pow(far,2.2)*smoothstep(.35,3.2,r); c=mix(c,mix(vec3(.23,.052,.038),vec3(.62,.19,.085),smoothstep(.45,.9,x)),red*smoothstep(.22,.80,x)*.86); c+=vec3(.060,.013,.010)*red;
  /* round the eye the cloud stands as a wall, pale on its inner side */ float lip=exp(-pow((r-ey*1.28)/(ey*.30),2.)); c+=vec3(.070,.092,.135)*lip*(.35+.9*x)*smoothstep(.2,.8,much); c*=1.-.45*exp(-pow((r-ey*1.95)/(ey*.42),2.));
  if(uFlash.z>.004){ vec2 v=normalize(vP.xz-uEye.xz+vec2(.001)); float s=max(dot(v,uFlash.xy),0.); c+=vec3(.40,.47,.64)*uFlash.z*(.07+.95*s*s*s*s)*(.30+1.1*x); }
  float rf=length((vP.xz-hub-from)/400.), in_=root*(.80*exp(-rf*rf*16.)+.34*exp(-rf*rf*2.2)); vec3 lit=mix(vec3(.17,.19,.46),vec3(.66,.72,.98),smoothstep(.34,1.05,in_*(.45+.9*(1.-x)+.3*n3))); c=mix(c,lit*(.55+.75*n2+.35*lip),clamp(in_*1.15,0.,.94));      /* the thin cloud is brighter than the thick: the light stands behind it */
  float low=smoothstep(4.9,3.5,r+(n1-.5)*1.5+(n3-.5)*.6); vec3 v=normalize(vP-uEye); c=mix(c,airCol(v,uFogC),(1.-smoothstep(.10,.30,v.y))*.38);
  ALBEDO=c; ALPHA=clamp(max(cov*wall,smoothstep(.02,.45,in_)*(.55+.45*n2))*low*fade,0.,1.); }
