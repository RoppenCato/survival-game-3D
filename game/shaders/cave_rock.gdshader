/* The rock of the cave: its beds aslant in grey, blue-grey and rust, some of them of a hundred thin leaves; joints that part it in two ways, short and nearly straight; here and there a vein of quartz; wet running
   down in dark streaks; dripstone pale and streaked; lichen and moss where the day falls. The floor is what tools/world/cave_lay.js says: trodden earth, clay, sand, leaves, the droppings of the bats, wet;
   the clay stands up against the foot of the walls. CUSTOM0: how open the spot is, moss, wet, and on a wall dripstone (over .5) or on the floor how trodden it is (under .5). After src/shade.js, ROCK and CAVEX. */
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/lays.gdshaderinc"
#include "res://shaders/cave_lime.gdshaderinc"
uniform vec4 pool;             /* where it lies, and how wide */
uniform vec4 torch;            /* where he holds it, and whether it burns */
uniform sampler2D kinds : filter_linear, repeat_disable;   /* clay, sand, leaves (under .5) or droppings (over it), wet */
uniform sampler2D lies : filter_linear, repeat_disable;    /* how high the floor lies there, and how pale the rock is in that part of the cave */
uniform vec4 plan;             /* where those begin, and how far they reach */
uniform float under;           /* what the cave's own nought is in the world */
varying vec3 vW; varying vec3 vN; varying vec4 vK;
void vertex(){ vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vN=NORMAL; vK=CUSTOM0; }
float nc(vec2 p){ return texture(uN,p).r; } float nd(vec2 p){ return texture(uN,p).b; }
float t3(vec3 p,vec3 w,float k){ return nc(p.zy*k)*w.x+nc(p.xz*k)*w.y+nc(p.xy*k)*w.z; }
float t4(vec3 p,vec3 w,float k){ return nd(p.zy*k)*w.x+nd(p.xz*k)*w.y+nd(p.xy*k)*w.z; }
float bedAt(vec3 p){ return (p.y+.20*p.x-.13*p.z)/1.05+(nc(p.xz*.021)-.5)*2.6+(nc(p.xz*.09+p.y*.05)-.5)*.5; }
/* the leaves of a bed: how far in or out the rock stands for them */
float leaves(float s,float n){ return sin(s*31.+n*7.)*.5+sin(s*73.+n*15.)*.3; }
float relief(vec3 p,vec3 w,float flo,float even){ float s=bedAt(p), f=fract(s*2.); float l=smoothstep(0.,.16,f)*(1.-smoothstep(.90,1.,f)); float a=t3(p,w,.23), b=t4(p,w,.31); return mix(l*.030+leaves(s,a)*.0045+b*.036+t4(p,w,1.4)*.003,(b*.05+a*.03)*even,flo); }
/* a line m metres wide where v goes through nought; it grows with "grows", which has no jumps in it. px: how much of the rock a point of the picture covers. Where that hardly changes the line would be a wide smear: there is none */
float drawn(float v,float grows,float m,vec2 px){ vec2 g=vec2(dFdx(grows),dFdy(grows))/px; float s=length(g), q=max(px.x,px.y); return (1.-smoothstep(m*.5,m*.5+q*1.3,abs(v)/max(s,.01)))*smoothstep(.12,.30,s)*min(1.,.35+m/q); }
/* the painted sheet of stone laid on close to the eye: what it adds to the light and the dark, its two tints (slate and lime here), and how it leans */
void sheet(inout vec3 c,out vec3 lean,vec3 p,vec3 w,float k,float much){ vec4 s=texture(uSh,vec3(p.zy*vec2(1.,-1.)*k,5.))*w.x+texture(uSh,vec3(p.xz*k,5.))*w.y+texture(uSh,vec3(p.xy*vec2(1.,-1.)*k,5.))*w.z; vec2 l=s.ba*2.-1.; lean=vec3(l.x*(w.y+w.z),-l.y*(w.x+w.z),l.x*w.x+l.y*w.y)*much; lay(c,s,much,vec3(.150,.172,.205),vec3(.430,.420,.385),.95); }
/* K: what the floor is made of there; high: how far over the floor; pale: which part of the cave; day: how much of it falls there. wet and even come back: how wet, how smooth */
vec3 rockCol(vec3 p,vec3 n,vec4 k,vec2 px,vec4 K,float high,float pale,float day,out float line,out float wet,out float even){ vec3 w=pow(abs(n),vec3(5.)); w/=w.x+w.y+w.z; float s=bedAt(p), i=floor(s), f=s-i, h=fract(sin(i*12.9898)*43758.5453), h2=fract(sin(i*78.233)*12543.123), a=t3(p,w,.055), b=t3(p,w,.23), c=t4(p,w,.33), d=t4(p,w,1.1);
  float flo=k.w<.5?smoothstep(.45,.72,n.y):0., wall=1.-flo; wet=k.z; even=1.;
  vec3 col=mix(vec3(.165,.172,.198),vec3(.285,.272,.258),smoothstep(.25,.75,h*.75+(a-.5)*1.3+.12)); col=mix(col,vec3(.345,.232,.142),smoothstep(.70,.80,h2+(a-.5)*.5)*.75); col=mix(col,vec3(.355,.338,.312),smoothstep(.70,.74,fract(h*7.3))*.55);
  float e1=t4(p,w,2.6), e2=t3(p,w,5.3); col*=.78+.40*smoothstep(.34,.64,c*.5+d*.3+e1*.2); col*=.86+.24*step(.5,b*.62+d*.25+e1*.13); col*=.90+.20*smoothstep(.40,.60,e1*.55+e2*.45);
  /* two beds in three are leaved: light and dark, a rusty one now and then */ { float lv=leaves(s,b)*(.45+1.1*c), some=smoothstep(.30,.42,fract(h*3.7))*wall*(1.-smoothstep(.10,.45,max(px.x,px.y)*8.)); col*=1.+lv*.24*some; col=mix(col,vec3(.37,.225,.125),smoothstep(.45,.75,sin(s*11.+b*9.))*some*.30*step(.45,h2)); }
  /* whole stretches of the rock are cool and grey */ col=mix(col,vec3(dot(col,vec3(.30,.50,.20)))*vec3(.84,.98,1.20),smoothstep(.44,.58,t3(p+31.,w,.036))*.85);
  /* and each part of the cave has its own: slate in the deep, pale stone about the pool */ col*=mix(vec3(.66,.70,.80),vec3(1.20,1.15,1.05),pale);
  /* the joints: two families of them, nearly upright, each nearly straight and none going on for long; and the seams between the beds */
  float j1=dot(p,vec3(.36,.05,.25))+(b-.5)*.13+(a-.5)*1.1, j2=dot(p,vec3(-.21,.09,.44))+(b-.5)*.17+(a-.5)*1.2, wv=.35+1.1*d; line=max(drawn(fract(j1)-.5,j1,.010*wv,px)*smoothstep(.52,.60,c*.55+a*.45),max(drawn(fract(s+.5)-.5,s,.009*wv*smoothstep(.46,.62,c+a*.3-.12)+.0005,px)*smoothstep(.44,.66,c+a*.3-.12),drawn(fract(j2*1.3)-.5,j2*1.3,.006*wv,px)*smoothstep(.54,.62,c*.6+b*.4)*.8)); line*=wall;
  /* a vein of white quartz, seldom */ { float q=dot(p,vec3(.19,.24,-.16))+(b-.5)*.30+(d-.5)*.05; col=mix(col,vec3(.60,.585,.55)*(.75+.5*e1),drawn(fract(q)-.5,q,.035*smoothstep(.35,.75,d)+.006,px)*smoothstep(.545,.60,a*.7+c*.3)*wall*.9); }
  /* rust, lime and wet run down from the seams */ float run=runsAt(p,w,.42,.035), thin=runsAt(p+3.,w,.92,.060); col=mix(col,vec3(.36,.205,.105),smoothstep(.62,.78,run)*wall*.50*smoothstep(.46,.58,a)); col=mix(col,vec3(.50,.475,.43),smoothstep(.66,.84,1.-run)*wall*.26); { float dark=smoothstep(.52,.74,thin*.65+run*.35+(d-.5)*.10)*smoothstep(.50,.66,c*.35+a*.65+k.z*.22)*wall; col*=1.-.42*dark; wet=max(wet,dark*.9); }
  float dr=smoothstep(.62,.88,k.w)*wall, bump; if(dr>.01) col=mix(col,limeCol(p,w,bump),dr); line*=1.-dr*.85;
  /* lichen in small round patches, where day comes but no water runs */ { float li=smoothstep(.030,.16,day)*smoothstep(-.35,.1,n.y)*(1.-wet*.8); if(li>.01){ float r=c*.35+e1*.40+d*.25; col=mix(col,mix(vec3(.300,.340,.250),vec3(.400,.420,.330),e2),smoothstep(.535,.575,r)*li*.75); col=mix(col,vec3(.470,.340,.085),smoothstep(.625,.655,r)*li*.55); } }
  /* the floor: grit and dust, trodden earth down the middle of the way */ vec3 grit=mix(vec3(.185,.165,.150),vec3(.300,.270,.235),smoothstep(.35,.65,c*.5+d*.5)), earth=mix(vec3(.275,.190,.118),vec3(.385,.282,.180),smoothstep(.40,.62,b*.4+d*.6)); float tr=smoothstep(.06,.40,k.w+(c-.5)*.14); vec3 fl=mix(grit,earth*.90,tr*.42); fl*=1.-.22*step(.60,nd(p.xz*1.9));
  float foot=smoothstep(.62*(.35+1.3*c),.02,high)*wall*(1.-dr*.6), cl=smoothstep(.22,.62,K.r+(c-.5)*.30+(d-.5)*.16); /* clay: smooth, grey-brown, dark where it is wet, with the marks of small runnels */ vec3 clay=mix(vec3(.118,.086,.060),vec3(.232,.176,.124),smoothstep(.34,.66,b*.6+c*.4))*(.90+.16*d); fl=mix(fl,clay,cl); col=mix(col,clay*1.05,foot*smoothstep(.12,.55,K.r+.18));
  float sa=smoothstep(.30,.60,K.g+(d-.5)*.25); /* sand */ vec3 sand=mix(vec3(.300,.252,.190),vec3(.425,.368,.285),smoothstep(.34,.66,b*.55+c*.45))*(.92+.16*d); fl=mix(fl,sand,sa); col=mix(col,sand*.85,foot*sa);
  float dung=smoothstep(.55,.95,K.b), leaf=smoothstep(.08,.42,K.b)*(1.-step(.5,K.b)); /* what the leaves have turned to; what the bats have dropped */ fl=mix(fl,mix(vec3(.062,.042,.026),vec3(.170,.112,.062),smoothstep(.35,.65,e1)),leaf*smoothstep(.36,.56,c*.4+d*.6)*.85); fl=mix(fl,mix(vec3(.050,.036,.026),vec3(.110,.078,.052),e1),dung*smoothstep(.30,.52,c*.5+e1*.5)*.92); fl=mix(fl,vec3(.52,.50,.44),dung*smoothstep(.665,.70,e1*.5+e2*.5)*.8);
  col=mix(col,fl,flo); float dw=smoothstep(.25,.70,K.a+(c-.5)*.3)*max(flo,foot*.7); wet=max(wet*mix(1.,.45,flo),dw); even=mix(1.,.45,max(cl,sa)*flo);
  vec3 mo=mix(vec3(.080,.130,.042),vec3(.180,.235,.075),smoothstep(.38,.62,c*.6+d*.4)); float m=smoothstep(.34,.66,k.y+(c-.5)*.6+(d-.5)*.55); mo*=.62+.76*smoothstep(.35,.65,e1); col=mix(col,mo,m); line*=1.-m; col*=1.-.40*smoothstep(.30,.9,wet)*(1.-m*.7); return col; }
void fragment(){ float line, wet, even; vec2 px=max(vec2(length(dFdx(vW)),length(dFdy(vW))),vec2(.0001)); vec3 rN=normalize(vN), from; vec2 at=(vW.xz-plan.xy)/plan.zw; vec4 K=texture(kinds,at); vec2 G=texture(lies,at).rg; float day=dayUnder(vW,rN,from); vec3 n=rN, c=rockCol(vW,rN,vK,px,K,vW.y-under-G.r,G.g,day,line,wet,even), w=pow(abs(rN),vec3(5.)), lean=vec3(0.); w/=w.x+w.y+w.z; { float by=1.-smoothstep(9.,24.,-VERTEX.z); if(by>0.) sheet(c,lean,vW,w,.62,by*.85*(1.-.8*smoothstep(.62,.88,vK.w))*(1.-.6*smoothstep(.3,.6,vK.y))*mix(1.,.35,smoothstep(1.,.45,even))); } c*=1.-.74*line;
  /* the beds stand out near by, and the runs of the dripstone */ { float fl=vK.w<.5?smoothstep(.45,.72,rN.y):0., near=1.-smoothstep(14.,34.,-VERTEX.z); if(near>0.){ vec3 T=normalize(abs(rN.y)>.9?cross(rN,vec3(1.,0.,0.)):cross(rN,vec3(0.,1.,0.))), B=cross(rN,T); float e=.055, r0=relief(vW,w,fl,even), r1=relief(vW+T*e,w,fl,even), r2=relief(vW+B*e,w,fl,even); n=normalize(rN-(T*(r1-r0)+B*(r2-r0))/e*1.05*near); } n=normalize(n+lean*.55*even); }
  float ao=vK.x*(1.-.5*line); vec3 V=normalize(CAMERA_POSITION_WORLD-vW); day=dayUnder(vW,n,from); vec3 l=underLight(c,vW,n,day,ao);
  /* wet rock has a sheen towards the day */ vec3 h2=normalize(V+normalize(from+vec3(0.,.001,0.))); l+=vec3(.72,.90,1.)*pow(max(dot(n,h2),0.),26.)*pow(day,.6)*smoothstep(.22,.80,wet)*(vK.w<.5?.55:1.)*.55*uCvK.x*uCvK.y*ao;
  /* and gives back the torch in small hard lights */ { vec3 L=torch.xyz-vW; float d=length(L), sp=pow(max(dot(n,normalize(V+L/d)),0.),70.); l+=vec3(1.,.72,.42)*smoothstep(.35,.9,sp)*torch.w*smoothstep(.30,.85,wet)*(vK.w<.5?.40:1.)*.32/(1.+d*d*.05); }
  /* the pool throws its ripples up on the walls and the roof over it */ { vec3 pd=vW-pool.xyz; float pr=length(pd.xz), up=pd.y; if(pr<pool.w*3.4&&up>-.05){ float t=uTime, r1=1.-abs(2.*t3(vW+vec3(t*.055,t*.09,-t*.04),w,.215)-1.), r2=1.-abs(2.*t3(vW.zyx+vec3(-t*.05,t*.07,t*.045)+9.,w.zyx,.29)-1.), cs=smoothstep(.86,1.,r1*.5+r2*.5+.02); cs=cs*cs*(.35+.65*smoothstep(.40,.58,t3(vW-t*.03,w,.07)));
    float face=.25+.75*max(0.,dot(n,normalize(vec3(0.,.2,0.)-pd))), fa=exp(-max(0.,pr-pool.w)*.20-up*.075)*smoothstep(-.05,.35,up)*(n.y>.6?.25:1.); l+=c*cs*face*fa*(vec3(.62,.98,.94)*2.1*uCvK.x+vec3(1.,.55,.24)*1.1*torch.w*exp(-distance(torch.xyz,pool.xyz)*.16))*uCvK.y/PI; } }
  NORMAL=normalize((VIEW_MATRIX*vec4(n,0.)).xyz); ALBEDO=c; EMISSION=l; ROUGHNESS=.9; FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
/* grey rock stays grey in the light of a torch: some of its orange is taken out */
void light(){ if(!LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT+=lampAt(mix(LIGHT_COLOR,vec3(dot(LIGHT_COLOR,vec3(.33,.50,.17))),.30),ATTENUATION,dot(NORMAL,LIGHT),SPECULAR_AMOUNT,vW,vec3(0.));
  else { vec3 so; DIFFUSE_LIGHT+=sunIn(vW,ATTENUATION,so)/PI*toon(dot(NORMAL,LIGHT)); } }
