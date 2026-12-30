/* What is laid in the cave (tools/world/cave_lay.js, src/cave_dress.gd): dripstone, fallen stone, moss, roots, bones, what men left. Its colours are in the points (CUSTOM0: sRGB; the fourth number is how
   wet it is, or with SWAY how much it swings, or with POOLS where water stands in it), and each has four numbers of its own: how light, how much wetter, how brown, a number by itself.
   LIME it is dripstone and has the colour of all dripstone here, its own only a little; ROCKY broken rock, with the painted sheet of stone on it; GRAIN how rough the colour; INK how much of the drawn line it takes; LEAF both sides are lit alike; FOOT how far up it is dirty from the floor. */
#include "res://shaders/common.gdshaderinc"
#ifdef ROCKY
#include "res://shaders/lays.gdshaderinc"
#endif
#ifdef LIME
#include "res://shaders/cave_lime.gdshaderinc"
#endif
uniform vec4 torch;
uniform vec4 ice;              /* the north's hall of ice, as in cave_rock: what stands there has the light of the ice on it */
varying vec3 vW; varying vec3 vC; varying vec3 vN; varying float vWet; varying float vUp;
void vertex(){ float a=CUSTOM0.a; vec3 c=lin(CUSTOM0.rgb); c=mix(c,c*vec3(1.10,.86,.62),INSTANCE_CUSTOM.b*.7)*INSTANCE_CUSTOM.r; vC=c; vec3 q=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vUp=VERTEX.y*length(MODEL_MATRIX[1].xyz);
#ifdef SWAY
  { float ph=uTime*.9+INSTANCE_CUSTOM.a*40.; vec3 t=vec3(sin(ph)+.4*sin(ph*2.3+q.y*2.),0.,cos(ph*.8)+.4*sin(ph*1.9+q.y*2.))*a*SWAY; /* and they give way before him */ vec2 d=q.xz-uHero.xz; float l=length(d), k=smoothstep(.75,.15,l)*step(abs(q.y-uHero.y-1.2),1.4); t.xz+=d/max(l,.05)*k*.30*min(1.,a*2.+.2); VERTEX+=inverse(mat3(MODEL_MATRIX))*t; q+=t; a=0.; }
#endif
  vWet=clamp(a+INSTANCE_CUSTOM.g,0.,1.); vW=q; vN=normalize(mat3(MODEL_MATRIX)*(NORMAL/vec3(dot(MODEL_MATRIX[0].xyz,MODEL_MATRIX[0].xyz),dot(MODEL_MATRIX[1].xyz,MODEL_MATRIX[1].xyz),dot(MODEL_MATRIX[2].xyz,MODEL_MATRIX[2].xyz)))); }
void fragment(){
  /* it thins out right before the eye, and where it would hide him */
  if(!IN_SHADOW_PASS){ vec3 fp=vW-uEye, ch=uHero+vec3(0.,1.25,0.)-uEye; if(dot(fp,fp)<60.){ float cl=length(ch), al=dot(fp,ch)/cl, keep=clamp((length(fp)-.55)/.7,0.,1.); if(al>0.&&al<cl-.45) keep=min(keep,clamp((length(fp-ch*(al/cl))-.45)/.55,0.,1.)); if(keep<1.&&fract(52.9829189*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))))>keep-.002) discard; } }
  vec3 c=vC, n=normalize(vN);
#ifdef LEAF
  if(!FRONT_FACING) n=-n;
#endif
#ifdef LIME
  { vec3 w=pow(abs(n),vec3(5.)); w/=w.x+w.y+w.z; float bump; vec3 k=limeCol(vW,w,bump); float lum=dot(c,vec3(.33,.50,.17)), of=LIME;
#ifdef POOLS
    of*=smoothstep(.75,.55,vWet);
#endif
    c=mix(c,k*clamp(lum/.30,.45,1.35),of); }
#endif
  { float q=texture(uN,vec2(vW.x+vW.z*.6,vW.y*1.3+vW.z*.3)*.31).r*.6+texture(uN,vec2(vW.z-vW.x*.4,vW.y*.5)*1.3).r*.4; c*=1.+(q-.5)*GRAIN; 
#ifdef FOOT
    c=mix(c,vec3(.150,.112,.074)*(.75+.5*q),smoothstep(FOOT*(.4+1.2*q),0.,vUp)*.75);
#endif
  }
#ifdef ROCKY
  /* the same sheet, slate and lime, as on the rock it fell from */ { c=mix(c,vec3(dot(c,vec3(.30,.50,.20)))*vec3(.93,.98,1.07),.45); vec3 w=pow(abs(n),vec3(5.)); w/=w.x+w.y+w.z; vec4 s=texture(uSh,vec3(vW.zy*vec2(1.,-1.)*.62,5.))*w.x+texture(uSh,vec3(vW.xz*.62,5.))*w.y+texture(uSh,vec3(vW.xy*vec2(1.,-1.)*.62,5.))*w.z; vec2 k=s.ba*2.-1.; lay(c,s,ROCKY,vec3(.150,.172,.205),vec3(.430,.420,.385),.95); n=normalize(n+vec3(k.x*(w.y+w.z),-k.y*(w.x+w.z),k.x*w.x+k.y*w.y)*ROCKY*.5); }
#endif
  float wet=vWet; c*=1.-.24*wet;
  vec3 V=normalize(CAMERA_POSITION_WORLD-vW), from; float day=dayUnder(vW,n,from); vec3 l=underLight(c,vW,n,day,.92);
  if(ice.z>0.){ float k=1.-smoothstep(ice.z*.80,ice.z*1.04,length(vW.xz-ice.xy)); vec3 m=normalize(vec3(ice.x,vW.y+6.,ice.y)-vW); l+=c*k*vec3(.50,.78,1.05)*(.35+.65*smoothstep(-.6,.9,dot(n,m)))*uCvK.x*uCvK.y*.20; }
#ifdef THROUGH
  /* a thin skin of stone lets the torch through */ { vec3 L=torch.xyz-vW; float d=length(L); l+=c*vec3(1.,.50,.20)*max(0.,-dot(n,L/d))*torch.w*THROUGH/(1.+d*d*.16)*uCvK.y; }
#endif
#ifdef POOLS
  float still=smoothstep(.55,.95,vWet); if(still>0.){ c=mix(c,vec3(.020,.022,.020),still); vec2 q=vec2(texture(uN,vW.xz*.7+uTime*.01).r,texture(uN,vW.zx*.8-uTime*.012).r)-.5; n=normalize(mix(n,vec3(q.x*.05,1.,q.y*.05),still)); l=mix(l,underLight(c,vW,n,day,.92),still);
    /* the roof as his torch lights it, upside down in it */ vec3 r=reflect(-V,n), o=vW+r*min(3.2/max(r.y,.12),9.), L=torch.xyz-o; float fr=.16+.84*pow(1.-max(dot(n,V),0.),1.9), g=texture(uN,o.xz*.13).r*.6+texture(uN,o.zx*.47+o.y*.2).b*.4; l+=(vec3(.62,.40,.22)*torch.w/(1.+dot(L,L)*.10)*mix(.18,1.7,smoothstep(.36,.64,g))+vec3(.60,.86,1.26)*pow(day,.8)*1.4*uCvK.x)*fr*still*uCvK.y; }
#endif
  if(wet>.02){ vec3 h=normalize(V+normalize(from+vec3(0.,.001,0.))); l+=vec3(.72,.90,1.)*pow(max(dot(n,h),0.),30.)*pow(day,.6)*wet*.5*uCvK.x*uCvK.y; vec3 L=torch.xyz-vW; float d=length(L), sp=pow(max(dot(n,normalize(V+L/d)),0.),64.); l+=vec3(1.,.72,.42)*smoothstep(.30,.9,sp)*torch.w*wet*.34/(1.+d*d*.05); }
  NORMAL=normalize((VIEW_MATRIX*vec4(n,0.)).xyz); ALBEDO=c; EMISSION=l; ROUGHNESS=INK; FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
void light(){ if(!LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT+=lampAt(mix(LIGHT_COLOR,vec3(dot(LIGHT_COLOR,vec3(.33,.50,.17))),.22),ATTENUATION,dot(NORMAL,LIGHT),SPECULAR_AMOUNT,vW,vec3(0.));
  else { vec3 so; DIFFUSE_LIGHT+=sunIn(vW,ATTENUATION,so)/PI*toon(dot(NORMAL,LIGHT)); } }
