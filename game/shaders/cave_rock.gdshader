/* The rock of the cave: its beds aslant in grey, blue-grey and rust, a line where one bed ends and along the cracks, dripstone pale and streaked, earth where feet have gone, moss where the day falls.
   CUSTOM0: how open the spot is, moss, wet, and on a wall dripstone (over .5) or on the floor how trodden it is (under .5). After src/shade.js, ROCK and CAVEX. */
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/lays.gdshaderinc"
uniform vec4 pool;             /* where it lies, and how wide */
uniform vec4 torch;            /* where he holds it, and whether it burns */
varying vec3 vW; varying vec3 vN; varying vec4 vK;
void vertex(){ vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vN=NORMAL; vK=CUSTOM0; }
float nc(vec2 p){ return texture(uN,p).r; } float nd(vec2 p){ return texture(uN,p).b; }
float t3(vec3 p,vec3 w,float k){ return nc(p.zy*k)*w.x+nc(p.xz*k)*w.y+nc(p.xy*k)*w.z; }
float t4(vec3 p,vec3 w,float k){ return nd(p.zy*k)*w.x+nd(p.xz*k)*w.y+nd(p.xy*k)*w.z; }
float bedAt(vec3 p){ return (p.y+.20*p.x-.13*p.z)/1.05+(nc(p.xz*.021)-.5)*2.6+(nc(p.xz*.09+p.y*.05)-.5)*.5; }
float relief(vec3 p,vec3 w,float flo){ float s=bedAt(p), f=fract(s*2.); float l=smoothstep(0.,.16,f)*(1.-smoothstep(.90,1.,f)); float a=t3(p,w,.23), b=t4(p,w,.31); float cr=smoothstep(.0,.012,abs(a-.5)); return mix(l*.030+cr*.008+b*.036+t4(p,w,1.4)*.003,b*.05+a*.03,flo); }
/* the same without what is fine in it: a crack runs on in short straight pieces, and does not curl */
float t3s(vec3 p,vec3 w,float k){ return textureLod(uN,p.zy*k,3.).r*w.x+textureLod(uN,p.xz*k,3.).r*w.y+textureLod(uN,p.xy*k,3.).r*w.z; }
/* a line m metres wide where v goes through nought; it grows with "grows", which has no jumps in it. px: how much of the rock a point of the picture covers. Where that hardly changes the line would be a wide smear: there is none */
float drawn(float v,float grows,float m,vec2 px){ vec2 g=vec2(dFdx(grows),dFdy(grows))/px; float s=length(g), q=max(px.x,px.y); return (1.-smoothstep(m*.5,m*.5+q*1.3,abs(v)/max(s,.01)))*smoothstep(.22,.45,s)*min(1.,.35+m/q); }
/* the painted sheet of stone laid on close to the eye: what it adds to the light and the dark, its two tints (slate and lime here), and how it leans */
void sheet(inout vec3 c,out vec3 lean,vec3 p,vec3 w,float k,float much){ vec4 s=texture(uSh,vec3(p.zy*vec2(1.,-1.)*k,5.))*w.x+texture(uSh,vec3(p.xz*k,5.))*w.y+texture(uSh,vec3(p.xy*vec2(1.,-1.)*k,5.))*w.z; vec2 l=s.ba*2.-1.; lean=vec3(l.x*(w.y+w.z),-l.y*(w.x+w.z),l.x*w.x+l.y*w.y)*much; lay(c,s,much,vec3(.150,.172,.205),vec3(.430,.420,.385),.95); }
vec3 rockCol(vec3 p,vec3 n,vec4 k,vec2 px,out float line){ vec3 w=pow(abs(n),vec3(5.)); w/=w.x+w.y+w.z; float s=bedAt(p), i=floor(s), f=s-i, h=fract(sin(i*12.9898)*43758.5453), h2=fract(sin(i*78.233)*12543.123), a=t3(p,w,.055), b=t3(p,w,.23), c=t4(p,w,.33), d=t4(p,w,1.1);
  float flo=k.w<.5?smoothstep(.45,.72,n.y):0.;
  vec3 col=mix(vec3(.165,.172,.198),vec3(.285,.272,.258),smoothstep(.25,.75,h*.75+(a-.5)*1.3+.12)); col=mix(col,vec3(.345,.232,.142),smoothstep(.70,.80,h2+(a-.5)*.5)*.75); col=mix(col,vec3(.355,.338,.312),smoothstep(.70,.74,fract(h*7.3))*.55);
  float e1=t4(p,w,2.6), e2=t3(p,w,5.3); col*=.78+.40*smoothstep(.34,.64,c*.5+d*.3+e1*.2); col*=.86+.24*step(.5,b*.62+d*.25+e1*.13); col*=.90+.20*smoothstep(.40,.60,e1*.55+e2*.45);
  /* whole stretches of the rock are cool and grey */ col=mix(col,vec3(dot(col,vec3(.30,.50,.20)))*vec3(.84,.98,1.20),smoothstep(.44,.58,t3(p+31.,w,.036))*.85);
  float wv=.35+1.1*d, cr1=t3s(p,w,.23)-.5, cr2=t3s(p+17.,w,.47)-.5; line=max(drawn(cr1,cr1,.009*wv,px)*smoothstep(.50,.58,a), max(drawn(fract(s+.5)-.5,s,.007*wv,px)*smoothstep(.56,.70,c+a*.3)*.85,drawn(cr2,cr2,.004*wv,px)*smoothstep(.60,.68,c)*.6)); line*=1.-flo;
  /* rust and lime run down from the cracks */ float run=nd(vec2((abs(n.x)>abs(n.z)?p.z:p.x)*.42,p.y*.035)); col=mix(col,vec3(.36,.205,.105),smoothstep(.62,.78,run)*(1.-flo)*.55*smoothstep(.46,.58,a)); col=mix(col,vec3(.50,.475,.43),smoothstep(.66,.84,1.-run)*(1.-flo)*.26);
  float dr=smoothstep(.62,.88,k.w)*(1.-flo); vec3 pale=mix(vec3(.36,.315,.25),vec3(.585,.535,.445),smoothstep(.35,.65,nd(vec2((p.x+p.z)*.9,p.y*.16))*.6+c*.4)); pale=mix(pale,vec3(.42,.27,.15),smoothstep(.60,.74,nc(vec2((p.x-p.z)*.5,p.y*.10)))*.6); col=mix(col,pale,dr); line*=1.-dr*.8;
  /* the floor: grit and dust, trodden earth down the middle of the way */ vec3 grit=mix(vec3(.185,.165,.150),vec3(.300,.270,.235),smoothstep(.35,.65,c*.5+d*.5)), earth=mix(vec3(.275,.190,.118),vec3(.385,.282,.180),smoothstep(.40,.62,b*.4+d*.6)); float tr=smoothstep(.06,.40,k.w+(c-.5)*.14); col=mix(col,mix(grit,earth,tr*.85),flo); col*=1.-.22*flo*step(.60,nd(p.xz*1.9));
  vec3 mo=mix(vec3(.105,.175,.050),vec3(.245,.330,.090),smoothstep(.38,.62,c*.6+d*.4)); float m=smoothstep(.30,.62,k.y+(c-.5)*.5+(d-.5)*.35); col=mix(col,mo,m); line*=1.-m; col*=1.-.36*smoothstep(.35,.9,k.z)*(1.-m*.7); return col; }
void fragment(){ float line; vec2 px=max(vec2(length(dFdx(vW)),length(dFdy(vW))),vec2(.0001)); vec3 rN=normalize(vN), n=rN, c=rockCol(vW,rN,vK,px,line), w=pow(abs(rN),vec3(5.)), lean=vec3(0.); w/=w.x+w.y+w.z; { float by=1.-smoothstep(9.,24.,-VERTEX.z); if(by>0.) sheet(c,lean,vW,w,.62,by*.85*(1.-.8*smoothstep(.62,.88,vK.w))*(1.-.6*smoothstep(.3,.6,vK.y))); } c*=1.-.74*line;
  /* the beds and the cracks stand out near by */ { float fl=vK.w<.5?smoothstep(.45,.72,rN.y):0., near=1.-smoothstep(14.,34.,-VERTEX.z); if(near>0.){ vec3 T=normalize(abs(rN.y)>.9?cross(rN,vec3(1.,0.,0.)):cross(rN,vec3(0.,1.,0.))), B=cross(rN,T); float e=.055, r0=relief(vW,w,fl), r1=relief(vW+T*e,w,fl), r2=relief(vW+B*e,w,fl); n=normalize(rN-(T*(r1-r0)+B*(r2-r0))/e*1.05*near); } n=normalize(n+lean*.55); }
  float ao=vK.x*(1.-.5*line); vec3 from, V=normalize(CAMERA_POSITION_WORLD-vW); float day=dayUnder(vW,n,from); vec3 l=underLight(c,vW,n,day,ao);
  /* wet rock has a sheen towards the day */ vec3 h2=normalize(V+normalize(from+vec3(0.,.001,0.))); l+=vec3(.72,.90,1.)*pow(max(dot(n,h2),0.),26.)*pow(day,.6)*smoothstep(.22,.80,vK.z)*(vK.w<.5?.45:1.)*.55*uCvK.x*uCvK.y*ao;
  /* and gives back the torch in small hard lights */ { vec3 L=torch.xyz-vW; float d=length(L), sp=pow(max(dot(n,normalize(V+L/d)),0.),70.); l+=vec3(1.,.72,.42)*smoothstep(.35,.9,sp)*torch.w*smoothstep(.30,.85,vK.z)*(vK.w<.5?.12:1.)*.32/(1.+d*d*.05); }
  /* the pool throws its ripples up on the walls and the roof over it */ { vec3 pd=vW-pool.xyz; float pr=length(pd.xz), up=pd.y; if(pr<pool.w*3.4&&up>-.05){ float t=uTime, r1=1.-abs(2.*t3(vW+vec3(t*.055,t*.09,-t*.04),w,.215)-1.), r2=1.-abs(2.*t3(vW.zyx+vec3(-t*.05,t*.07,t*.045)+9.,w.zyx,.29)-1.), cs=smoothstep(.86,1.,r1*.5+r2*.5+.02); cs=cs*cs*(.35+.65*smoothstep(.40,.58,t3(vW-t*.03,w,.07)));
    float face=.25+.75*max(0.,dot(n,normalize(vec3(0.,.2,0.)-pd))), fa=exp(-max(0.,pr-pool.w)*.20-up*.075)*smoothstep(-.05,.35,up)*(n.y>.6?.25:1.); l+=c*cs*face*fa*(vec3(.62,.98,.94)*2.1*uCvK.x+vec3(1.,.55,.24)*1.1*torch.w*exp(-distance(torch.xyz,pool.xyz)*.16))*uCvK.y/PI; } }
  NORMAL=normalize((VIEW_MATRIX*vec4(n,0.)).xyz); ALBEDO=c; EMISSION=l; ROUGHNESS=.9; FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
/* grey rock stays grey in the light of a torch: some of its orange is taken out */
void light(){ if(!LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT+=lampAt(mix(LIGHT_COLOR,vec3(dot(LIGHT_COLOR,vec3(.33,.50,.17))),.30),ATTENUATION,dot(NORMAL,LIGHT),SPECULAR_AMOUNT,vW,vec3(0.));
  else { vec3 so; DIFFUSE_LIGHT+=sunIn(vW,ATTENUATION,so)/PI*toon(dot(NORMAL,LIGHT)); } }
