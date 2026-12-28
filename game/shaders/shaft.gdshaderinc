/* Light that falls in between the trees: sheets that stand along the way the sun shines, in the wood round the eye. The trees' own shadows cut them into beams (ATTENUATION), so a beam is where the sun really comes in. */
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/seed.gdshaderinc"
global uniform sampler2D uH : filter_linear, repeat_disable; global uniform sampler2D uA : filter_linear, repeat_disable; global uniform vec4 NB; global uniform vec3 NS;
uniform sampler2D uDep : hint_depth_texture, filter_nearest, repeat_disable; uniform float uK=0.;
varying vec3 vW; varying float a; varying vec2 q; varying float sd;
float leafOver(vec2 p){ vec2 u=(p-NB.xy)/NB.zw; return u.x<.001||u.y<.001||u.x>.999||u.y>.999?0.:textureLod(uA,u,0.).r; }
void vertex(){ vec4 s=seedOf(INSTANCE_ID,SEED); const float B=44.; vec2 c=mod(s.xy*B-uEye.xz+B*.5,B)-B*.5+uEye.xz; vec3 S=uSunD; q=VERTEX.xy; sd=s.z; a=0.; vW=uEye; POSITION=vec4(2.,2.,2.,1.); NORMAL=vec3(0.,0.,1.);
  vec2 u=(c-NB.xy)/NB.zw; if(uK>.002&&u.x>0.&&u.y>0.&&u.x<1.&&u.y<1.){ /* only where leaves stand over it and round it */ float lf=leafOver(c)*.3+(leafOver(c+vec2(3.,1.))+leafOver(c+vec2(-1.,3.))+leafOver(c+vec2(-3.,-1.))+leafOver(c+vec2(1.,-3.)))*.175; float d=length(c-uEye.xz);
    a=smoothstep(.10,.34,lf)*smoothstep(2.5,7.,d)*(1.-smoothstep(15.,B*.49,d))*uK; if(a>.004){ float h=textureLod(uH,((c-NB.xy)/NS.x+.5)/NS.yz,0.).r, L=11./max(S.y,.42); vec3 o=vec3(c.x,h-.3,c.y), m=o+S*L*.5, w=normalize(cross(S,uEye-m)); vW=m+S*L*.5*q.y+w*q.x*(2.6+2.4*s.w); VERTEX=(VIEW_MATRIX*vec4(vW,1.)).xyz; POSITION=PROJECTION_MATRIX*vec4(VERTEX,1.); } } }
void fragment(){ float z=textureLod(uDep,SCREEN_UV,0.).r; z=-(INV_PROJECTION_MATRIX[2][2]*z+INV_PROJECTION_MATRIX[3][2])/(INV_PROJECTION_MATRIX[2][3]*z+INV_PROJECTION_MATRIX[3][3]);
  float e=1.-q.x*q.x, k=a*e*e*smoothstep(-1.,-.55,q.y)*(1.-smoothstep(.15,.95,q.y))*smoothstep(0.,1.3,z+VERTEX.z)*smoothstep(1.2,4.,-VERTEX.z); /* thicker and thinner, and slowly on its way */ k*=.45+1.1*smoothstep(.35,.65,texture(uN,vW.xz*.05+vec2(vW.y*.03,sd)+uTime*vec2(.004,.002)).r);
  float ph=max(dot(-VIEW,(VIEW_MATRIX*vec4(uSunD,0.)).xyz),0.); FOG=vec4(0.); ALBEDO=uSunC*vec3(1.,.93,.74); ALPHA=clamp(k*(.40+.75*ph*ph)*mix(.42,1.,smoothstep(.10,.42,uSunD.y)),0.,1.); if(ALPHA<.002) discard;
  /* the shadow is asked for a little to the side, another way for each point: along the light a needle's shadow is a stripe with an edge like a knife's */
  float j=fract(52.9829189*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))))*2.-1.; LIGHT_VERTEX=VERTEX+normalize(cross((VIEW_MATRIX*vec4(uSunD,0.)).xyz,VIEW))*j*abs(j)*.55; }
void light(){ DIFFUSE_LIGHT+=vec3(max(ATTENUATION*.8,fleck(vW))*(1.-uShade*cloudSh(vW.xz))); }
