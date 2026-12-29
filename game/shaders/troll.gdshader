shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_back;
#include "res://shaders/troll.gdshaderinc"
/* hide: r, g how the skin rises along the two ways of the plane, b the fine creases and pores, a the great cracks, for what is more stone than skin */
uniform sampler2D hide : repeat_enable, filter_linear_mipmap_anisotropic; uniform float grain = 1.6; uniform float rough = 1.;
varying vec3 vB; varying float vA;
void vertex(){ vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vC=lin(CUSTOM0.rgb); vR=vec3(UV,UV2.x); vK=UV2.y; vA=CUSTOM0.a; }
void fragment(){ if(!IN_SHADOW_PASS&&melted(FRAGCOORD.xy,vW,uEye)) discard;
  vec3 n=normalize(NORMAL), wn=normalize((INV_VIEW_MATRIX*vec4(n,0.)).xyz), c=vC; float wet=smoothstep(1.2,2.8,vK), much=clamp(vK,0.,1.)*(1.-wet);
  /* the hide on three planes, by the way the skin looked as it was made (its own derivatives tell that) */
  vec3 dx=dFdx(vR), dy=dFdy(vR), rn=abs(normalize(cross(dx,dy)+vec3(1e-9))); vec3 w=pow(rn,vec3(4.)); w/=w.x+w.y+w.z; vec3 q=vR*grain;
  vec4 a=textureGrad(hide,q.zy,dx.zy*grain,dy.zy*grain), b=textureGrad(hide,q.xz+.37,dx.xz*grain,dy.xz*grain), d=textureGrad(hide,q.xy+.71,dx.xy*grain,dy.xy*grain); a.rg=a.rg*2.-1.; b.rg=b.rg*2.-1.; d.rg=d.rg*2.-1.;
  vec3 g=vec3(0.,a.g,a.r)*w.x+vec3(b.r,0.,b.g)*w.y+vec3(d.rg,0.)*w.z; float cr=a.b*w.x+b.b*w.y+d.b*w.z, gc=a.a*w.x+b.a*w.y+d.a*w.z, nz=textureLod(uN,vR.xy*.35+vR.z*.21,0.).r;
  float st=stoneAt(wn,vR,nz), ed=edgeAt(wn,nz); much=mix(much,1.1,st);
  vec3 sx=dFdx(VERTEX), sy=dFdy(VERTEX), r1=cross(sy,n), r2=cross(n,sx); float dt=dot(sx,r1); vec3 bump=sign(dt)*(dot(g,dx)*r1+dot(g,dy)*r2)/max(abs(dt),1e-12); vB=normalize(n-bump*.055*rough*much*grain/1.6);
  float plate=max(smoothstep(.68,.98,vK)*(1.-wet),st); c*=1.+(.32-cr)*.55*much; c=mix(c,c*vec3(.50,.42,.42),cr*.45*much); c=mix(c,c*vec3(.34,.30,.30),gc*.85*plate);
  if(st>0.){ float l=dot(c,vec3(.3,.55,.15)); vec3 rk=ROCK*(.45+l*3.6)*(.80+.45*nz); rk=mix(rk,rk*.35,gc*.9); rk=mix(rk,vec3(.30,.30,.20),smoothstep(.62,.74,nz)*.35); c=mix(c,rk,st); c=mix(c,vec3(.50,.47,.40),ed*.6); }
  if(rime>0.){ float s=smoothstep(.95-rime*.62,1.18-rime*.62,wn.y*.80+(nz-.5)*.55+.12); c=mix(c,vec3(.80,.835,.88),s); }
  float open_=weatherOn(c,vW,wn,.18,1.);
  c=mix(c,vec3(1.,.93,.84),flash); vec3 e=skyAt(c,vW,normalize((INV_VIEW_MATRIX*vec4(vB,0.)).xyz))*mix(1.25,mix(1.06,1.7,uNight),step(uCvK.x,0.))*mix(.55,1.,vA); e+=rimOf(c,n,wn,VIEW)+nightFur(c,n,wn,VIEW,vW);
  e+=skyAt(vec3(.05),vW,wn)*wet*smoothstep(.3,.9,1.-dot(VIEW,n));
  ALBEDO=c; EMISSION=onBoard(e,c,n,CAMERA_VISIBLE_LAYERS); ROUGHNESS=mix(.42,1.,max(uNight,step(.0001,uCvK.x))); FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
void light(){ vec3 nb=vB; float wet=smoothstep(1.2,2.8,vK), gl=pow(max(dot(nb,normalize(LIGHT+VIEW)),0.),46.)*wet;
  if(!LIGHT_IS_DIRECTIONAL){ float m=max(LIGHT_COLOR.r,max(LIGHT_COLOR.g,LIGHT_COLOR.b))*ATTENUATION/PI*.28, nr=smoothstep(.10,.50,m), nl=dot(nb,LIGHT); DIFFUSE_LIGHT+=lampAt(LIGHT_COLOR,ATTENUATION/(1.+m*sqrt(m)),nl*mix(.86,.66,nr)+mix(.10,.22,nr),SPECULAR_AMOUNT,vW,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz)*smoothstep(-.30,.30,dot(NORMAL,LIGHT)); SPECULAR_LIGHT+=LIGHT_COLOR*ATTENUATION/PI*gl*.10; }
  else { vec3 so, s=sunIn(vW,ATTENUATION,so)/PI; DIFFUSE_LIGHT+=s*toon(dot(nb,LIGHT))*smoothstep(-.12,.12,dot(NORMAL,LIGHT))+so/PI; float bk=max(dot(-VIEW,LIGHT),0.), rf=1.-clamp(dot(VIEW,NORMAL),0.,1.); SPECULAR_LIGHT+=s*((ALBEDO*.95+.018)*smoothstep(.62,.84,rf)*smoothstep(.10,.8,bk)*1.1+gl*.35); }}
