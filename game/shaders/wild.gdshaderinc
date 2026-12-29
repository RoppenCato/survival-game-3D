/* The small life, one shape for many: BIRD (finch, wader), FLY (butterfly), DRAGON (dragonfly), LEAFLET (a leaf let go), HARE, FISH, SEAL, SHAG (a cormorant). The twelve numbers of each one's transform are not a transform: src/wild.gd says where it is and what it does.
   CUSTOM0: where a corner lies when it is folded; UV.x: which part it is of */
#include "res://shaders/common.gdshaderinc"
varying vec3 vC; varying vec3 vW; varying vec3 vWN; varying vec2 vQ;
#ifdef SEAL
varying vec3 vO; varying vec2 vS;
#endif
#ifdef BIRD
uniform vec3 uBack[7]; uniform vec3 uWing[7]; uniform vec3 uBelly[7]; uniform vec3 uHead[7]; uniform vec3 uLeg[7]; uniform vec3 uMade[7];
#endif
#ifdef HARE
uniform float uWhite=0.;
#endif
vec3 yawed(vec3 p,float a){ float c=cos(a), s=sin(a); return vec3(p.x*c+p.z*s,p.y,-p.x*s+p.z*c); }
/* nose down */ vec3 nosed(vec3 p,float a){ float c=cos(a), s=sin(a); return vec3(p.x,p.y*c-p.z*s,p.y*s+p.z*c); }
vec3 banked(vec3 p,float a){ float c=cos(a), s=sin(a); return vec3(p.x*c-p.y*s,p.x*s+p.y*c,p.z); }
vec3 swung(vec3 p,vec3 o,float a){ return o+nosed(p-o,a); }
void vertex(){ mat4 m=transpose(MODEL_MATRIX); vec4 A=m[0], B=m[1], C=m[2]; vec3 p=VERTEX, n=NORMAL; float part=UV.x; vQ=vec2(0.);
#if defined(BIRD)
  /* A where and how big; B yaw, nose down, bank, how folded; C the wing's beat, the kind */
  int k=int(C.y+.5); vec3 M=uMade[k]; bool wing=part>.5&&part<1.5; float x=abs(p.x);
  if(wing){ float a=C.x*(1.-B.w); vec3 o=p; o.y+=a*x*.95+(x>.46?-(x-.46)*a*.6:0.); o.x*=1.-.16*abs(a); p=mix(o,CUSTOM0.xyz,B.w); n=normalize(mix(vec3(-sign(VERTEX.x)*a*.6,1.,0.),vec3(sign(VERTEX.x),.5,0.),B.w)); }
  if(part>3.45&&part<3.9) p.z+=M.x; else if(part>3.25&&part<3.45) p.y=-.12+(p.y+.12)*M.y; bool leg=part>3.15&&part<3.4; if(leg) p.y=mix(-.10,p.y,B.w);
  vC=part<.5?mix(uBelly[k],uBack[k],smoothstep(-.02,.05,p.y+p.z*.10)):part<1.5?mix(uWing[k],vec3(.78,.73,.62),M.z*(1.-B.w)*step(VERTEX.z,-.05)*step(x,.7)*step(.3,x)):part<2.5?mix(uHead[k],uBelly[k],M.z*.6*step(p.y,.09)):part<3.9?uLeg[k]:mix(uWing[k],uBelly[k],step(p.y,0.)*.4);
  if(k==6){ if(part>1.5&&part<2.5) vC=mix(uBack[k],uBelly[k],smoothstep(-.20,.12,n.z-.50*n.y)); if(part<.5) vC=mix(vC,vec3(.62,.58,.48),smoothstep(.05,-.09,p.z)*smoothstep(.02,-.05,p.y)); }      /* a robin: brown over the crown, the face and the breast red, pale behind */
  if(part>3.95) p=swung(p,vec3(0.,.03,-.24),-C.z);      /* the tail, up and down */
  if(!leg){ p=nosed(p,B.y); n=nosed(n,B.y); } p=yawed(banked(p*A.w,B.z),B.x); n=yawed(banked(n,B.z),B.x);
#elif defined(FLY)
  /* B yaw, how far shut, colour */
  vQ=vec2(abs(p.x),p.z); p=vec3(p.x*cos(B.y),abs(p.x)*sin(B.y),p.z)*A.w; n=vec3(-sign(VERTEX.x)*sin(B.y),cos(B.y),0.); p=yawed(p,B.x); n=yawed(n,B.x); vC=vec3(B.zw,C.x);
#elif defined(DRAGON)
  /* B yaw, nose down, colour */
  if(part>.5){ float a=sin(uTime*70.+(part>1.5?1.6:0.))*.55*step(.02,abs(p.x)); p.y+=abs(p.x)*a; vQ=vec2(1.,0.); } p=yawed(nosed(p*A.w,B.y),B.x); n=yawed(nosed(n,B.y),B.x); vC=part>.5?vec3(.62,.70,.72):vec3(B.zw,C.x)*(part<.1?1.:.35);
#elif defined(LEAFLET)
  /* B how it is turned (three), colour */
  vQ=p.xy; vec3 u=vec3(cos(B.x)*cos(B.y),sin(B.y),sin(B.x)*cos(B.y)), w=normalize(vec3(-sin(B.x),sin(B.z)*.6,cos(B.x))); vC=mix(vec3(.12,.19,.035),mix(vec3(.50,.34,.05),vec3(.44,.13,.03),fract(B.w)),step(1.,B.w))*(.8+.4*fract(B.w*7.)); n=normalize(cross(u,w)); n*=n.y<0.?-1.:1.; p=(u*p.y+w*p.x*.62)*A.w;
#elif defined(HARE)
  /* A where and how big; B yaw, nose down, the bound's clock, how much it runs; C how far it sits up, how far the ears stand, its tint.
     Parts: 0 the body, 1 a hind leg, 2 a fore leg, 3 an ear, 4 the tail, 5 an eye, 6 the head */
  float g=B.w, s=sin(B.z), c=cos(B.z); vec3 hip=vec3(0.,.15,-.15), neck=vec3(0.,.235,.165);
  vC=mix(vec3(.60,.54,.44),mix(vec3(.250,.170,.095),vec3(.31,.225,.135),fract(sin(dot(floor(VERTEX.xz*46.),vec2(12.9,78.2)))*437.5)),smoothstep(-.75,-.15,n.y+(part==0.?(p.y-.15)*3.:.3)));
  if(part>2.5&&part<3.5){ float t=clamp(CUSTOM0.x,0.,1.); vC=mix(vC,vec3(.030,.022,.018),smoothstep(.56,.74,t)); p=swung(p,vec3(p.x,.345,.215),mix(-.95,.12,C.y)); } if(part>3.5&&part<4.5) vC=vec3(.80,.78,.72); vC=mix(vC,vec3(.80,.81,.82),uWhite*(part>2.5&&part<3.5?1.-smoothstep(.56,.74,CUSTOM0.x):1.)); if(part>4.5&&part<5.5) vC=vec3(.02,.014,.01);
  /* the bound: the back bends and straightens, the hind legs come through ahead of the fore legs */
  if(part>.5&&part<1.5){ p=swung(p,hip,g*(s*1.05-.15)); n=nosed(n,g*(s*1.05-.15)); } if(part>1.5&&part<2.5){ vec3 o=vec3(0.,.17,.12); float a=-g*(s*.95+.1)+C.x*.70; p=swung(p,o,a); n=nosed(n,a); }
  p.z*=1.-g*s*.16; p.y+=g*s*.055*(1.-smoothstep(.0,.26,abs(p.z)))*2.;
  /* it sits up on its hind legs, the head level */
  if(part>1.5||part<.5){ bool head=part>2.5&&part!=4.; if(head){ float a=C.x*.62; p=swung(p,neck,a); n=nosed(n,a); } if(part!=4.){ float k=part<.5?smoothstep(-.20,.02,p.z):1., a=-C.x*.85*k; p=swung(p,hip,a); n=nosed(n,a); } }
  p=yawed(nosed(p*A.w,B.y+g*c*.20),B.x); n=yawed(nosed(n,B.y),B.x); vC*=C.z;
#elif defined(FISH)
  /* B yaw, nose down, the tail's swing, bank */
  p.x+=sin(B.z-p.z*4.2)*.13*smoothstep(.30,-.5,p.z); vC=mix(vec3(.62,.68,.68),vec3(.085,.13,.12),smoothstep(-.02,.075,VERTEX.y)); 
#ifdef PORPOISE
  vC=mix(vec3(.60,.63,.62),vec3(.052,.066,.080),smoothstep(-.075,.012,VERTEX.y+.05*sin(p.z*7.))); vC=mix(vC,vec3(.045,.056,.068),step(.5,part)); p.x=VERTEX.x; p.y+=sin(B.z-p.z*3.4)*.075*smoothstep(.20,-.5,p.z);
#else
  vC=mix(vC,vec3(.52,.28,.16),step(.5,part)*.55);
#endif
  p=yawed(nosed(banked(p*A.w,B.w),B.y),B.x); n=yawed(nosed(banked(n,B.w),B.y),B.x);
#elif defined(SEAL)
  /* A where and how long; B yaw, nose down, bank, where in its going; C how high the head, how far round it is turned, the tail lifted, how much it goes */
  vO=vec3(p.xy,p.z); vS=vec2(fract(A.w*37.7),part); float z=p.z;
  bool foot=part>.5&&part<1.5; float up=foot?C.x*(1.-smoothstep(.088,.13,abs(p.x))):C.x, h=smoothstep(.06,.37,z), dh=up*.55*(1.-smoothstep(.32,.40,z))*smoothstep(.06,.15,z); p.y+=up*.125*h; p.z-=up*.025*h; n=nosed(n,-dh); 
  { float a=C.y*smoothstep(.16,.38,z); vec3 o=vec3(0.,0.,.22); p=o+yawed(p-o,a); n=yawed(n,a); }
  { float l=smoothstep(.20,.52,-z); p.y+=C.z*.13*l; n=nosed(n,C.z*.4*l); }
  p.y+=C.w*(.045*max(0.,sin(B.w+z*4.5))+.01)*smoothstep(-.45,-.1,z); if(part>.5&&part<1.5) p.y+=C.w*.03*sin(B.w);
  vC=vec3(0.); p=yawed(nosed(banked(p*A.w,B.z),B.y),B.x); n=yawed(nosed(banked(n,B.z),B.y),B.x);
#elif defined(SHAG)
  /* A where and how high; B yaw, nose down (upright 0, in flight 1.4), bank, how far the wings are open; C their beat, the head turned */
  bool wing=part>.5&&part<1.5; if(wing){ vec3 o=p; float x=max(abs(p.x)-.05,0.); o.z-=C.x*x*.9; o.y-=abs(C.x)*x*.12; p=mix(CUSTOM0.xyz,o,B.w); n=mix(vec3(sign(VERTEX.x)*.8,.1,-.5),vec3(-sign(VERTEX.x)*C.x*.5,.15,-1.),B.w); n=normalize(n); }
  if(part>1.5&&part<3.5){ vec3 o=vec3(0.,.745,.012); p=o+yawed(p-o,C.y); n=yawed(n,C.y); p=swung(p,o,-B.y*.95); n=nosed(n,-B.y*.95); } if(part>4.5) p=swung(p,vec3(0.,.15,-.165),-B.y*.32); vQ=vec2(abs(VERTEX.x)-abs(VERTEX.y-.45)*.12,wing?B.w:0.); if(part>3.5&&part<4.5) p=mix(p,vec3(p.x*.8,.17,-.12-p.y*.4),smoothstep(.4,1.,B.y));
  vC=part>2.5&&part<3.5?vec3(.40,.33,.17):part>3.5&&part<4.5?vec3(.05,.045,.04):vec3(.030,.040,.042); if(part>1.5&&part<2.5) vC=mix(vC,vec3(.62,.56,.40),smoothstep(.040,.057,VERTEX.z)*step(VERTEX.y,.767)); if(wing) vC=mix(vec3(.050,.055,.050),vec3(.085,.075,.055),step(.40,VERTEX.y)*B.w);
  p=yawed(banked(nosed(p*A.w,B.y),B.z),B.x); n=yawed(banked(nosed(n,B.y),B.z),B.x);
#endif
  vec3 q=A.xyz+p; vW=q; vWN=n; VERTEX=(VIEW_MATRIX*vec4(q,1.)).xyz; NORMAL=mat3(VIEW_MATRIX)*n; }
void fragment(){ vec3 c=vC, n=normalize(vWN); if(!FRONT_FACING) n=-n;
#if defined(FLY)
  c=mix(c,c*.22,smoothstep(.62,.8,length(vQ-vec2(0.,-.1)))); if(vQ.x<.09) c=vec3(.03,.024,.022); n=normalize(n*vec3(.4,1.,.4)+vec3(0.,.3,0.));
#elif defined(LEAFLET)
  if(abs(vQ.x)>1.-vQ.y*vQ.y) discard; c*=1.-.3*(1.-smoothstep(0.,.12,abs(vQ.x)));
#elif defined(DRAGON)
  if(vQ.x>.5&&fract(52.9829189*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))))<.30) discard;
#endif
#ifdef SHAG
  /* the feathers of the open wing */ c*=1.-.45*vQ.y*(1.-smoothstep(.04,.13,abs(fract(vQ.x*17.)-.5)))*step(.08,vQ.x);
#endif
#ifdef SEAL
  /* a pale coat with dark spots, or a dark one with pale; darker on the back; what is wet is dark and smooth */
  { float up=smoothstep(-.05,.06,vO.y), a=texture(uN,vO.xz*vec2(3.9,3.1)+vS.x*7.).r, b=texture(uN,vO.zy*vec2(8.1,9.3)+vS.x*3.).r, sp=smoothstep(.52,.58,a*.5+b*.5); bool dark=vS.x>.55;
    c=dark?mix(vec3(.105,.098,.092),vec3(.205,.192,.176),sp*.75):mix(vec3(.310,.296,.276),vec3(.132,.124,.118),sp*.80); c=mix(c*1.18+.03,c*.84,up); float wt=1.-smoothstep(.16,.34,vW.y); c*=1.-.45*wt;
    c=mix(c,c*.6,smoothstep(.462,.485,vO.z)*.6); if(vS.y>.5&&vS.y<2.5) c=vec3(.070,.064,.058); if(vS.y>2.5) c=vec3(.010,.009,.010); }
#endif
  weatherOn(c,vW,n,.15,0.); NORMAL=normalize((VIEW_MATRIX*vec4(n,0.)).xyz); ALBEDO=c; ROUGHNESS=INK; EMISSION=roofed(skyLight(c,n),roomAt(vW,n).x); FOG=fogAt(vW,CAMERA_POSITION_WORLD);
#ifdef FISH
  EMISSION+=uHor*.20*pow(1.-abs(dot(VIEW,NORMAL)),2.);
#endif
#ifdef SEAL
  EMISSION+=uHor*(1.-smoothstep(.16,.40,vW.y))*.14*pow(1.-abs(dot(VIEW,NORMAL)),2.); if(vS.y>2.5&&vS.y<3.5) EMISSION+=uHor*.35*smoothstep(.75,.95,dot(NORMAL,normalize(vec3(-.3,.8,.6))));
#endif
}
void light(){ vec3 so, s=sunIn(vW,ATTENUATION,so)/PI; float l=toon(dot(NORMAL,LIGHT));
#if defined(FLY) || defined(LEAFLET) || defined(DRAGON)
  l=max(l,toon(-dot(NORMAL,LIGHT))*.75); l=max(l,.35);
#endif
  DIFFUSE_LIGHT+=s*l+so/PI; }
