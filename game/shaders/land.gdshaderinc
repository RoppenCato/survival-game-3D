/* The ground's height, its paint and its colour at a place (the browser version's LAND). OWN_LAND: a land with pictures of its own; else the one he walks on. */
#ifdef OWN_LAND
uniform sampler2D uH : filter_linear, repeat_disable; uniform sampler2D uS : filter_linear, repeat_disable; uniform sampler2D uT : filter_linear, repeat_disable; uniform sampler2D uA : filter_linear, repeat_disable; uniform vec4 NB; uniform vec3 NS;
#else
global uniform sampler2D uH : filter_linear, repeat_disable; global uniform sampler2D uS : filter_linear, repeat_disable; global uniform sampler2D uT : filter_linear, repeat_disable; global uniform sampler2D uA : filter_linear, repeat_disable; global uniform vec4 NB; global uniform vec3 NS;
#endif
vec2 hAt(vec2 p){ return textureLod(uH,((p-NB.xy)/NS.x+.5)/NS.yz,0.).rg; }
vec4 paintAt(vec2 p){ return textureLod(uS,(p-NB.xy)/NB.zw,0.); }
/* the other kinds of ground, in waters that have them: snow, heath, cobble, flagstones (tools/world/water.py) */
vec4 layAt(vec2 p){ return textureLod(uT,(p-NB.xy)/NB.zw,0.); }
vec4 aoAt(vec2 p){ return textureLod(uA,(p-NB.xy)/NB.zw,0.); }
float nz(vec2 p){ return texture(uN,p).r; }
struct Ground { float E; float G; float R; float S; float L; float K; float F; float grass; vec3 J; vec3 C; };
/* sand by the water, grass in three greens laid in strokes, moss in the woods, earth, gravel, ash; rock where it is steep */
vec3 groundCol(vec2 p,float h,float coast,float up,out Ground o){
  float a=nz(p*.011), b=nz(p*.043+.3), c=nz(p*.17+.7), d=nz(vec2(p.x*.9+p.y*.25,p.y*.33-p.x*.1)*.35);
  vec4 s=paintAt(p), t=layAt(p); vec4 a4=aoAt(p); float ao=a4.r, j=(b-.5)*.55+(c-.5)*.5+(nz(p*.71+.21)-.5)*.34;
  vec3 g=mix(vec3(.128,.212,.060),vec3(.225,.318,.088),smoothstep(.34,.62,a*.6+b*.4)); g=mix(g,vec3(.345,.392,.138),smoothstep(.56,.74,b*.5+d*.5)*.65); g*=.88+.24*step(.52,d*.6+c*.4);
  g=mix(g,vec3(.096,.176,.062),smoothstep(.25,.62,s.a+j*.4)*.75);
  /* autumn: the open grass gone to straw and rust, the woods' floor to fallen leaves */ g=mix(g,mix(vec3(.330,.270,.095),mix(vec3(.420,.300,.100),vec3(.330,.150,.050),smoothstep(.5,.75,s.a+j*.6)),smoothstep(.35,.7,b*.55+d*.45))*(.78+1.0*dot(g,vec3(.33))),uAutumn*.72);
  /* winter: what the snow leaves bare is withered straw. Spring: the old straw still lies there, and the new green comes up through it in patches */ if(uWinter+uSpring>.001){ vec3 st=mix(vec3(.330,.265,.120),vec3(.450,.375,.180),smoothstep(.35,.7,b*.55+d*.45))*(.80+.9*dot(g,vec3(.33))); g=mix(g,mix(st,mix(vec3(.225,.375,.060),vec3(.330,.470,.095),smoothstep(.35,.65,b*.5+d*.5))*(.84+.7*dot(g,vec3(.33))),uSpring*smoothstep(.30,.60,a*.18+b*.34+c*.30+d*.22)),clamp(uWinter*.88+uSpring*.86,0.,1.)); }
  /* up the mountain: heath from some 50 metres, bare stone from 95, and in the hollows of the top snow that never went */
  float heath=0., bald=0., old=0.; if(h>30.){ float ht=h+(a-.5)*46.+(b-.5)*22.+(c-.5)*9.; heath=smoothstep(48.,72.,ht); bald=smoothstep(90.,112.,ht)*(.35+.65*smoothstep(.36,.52,c*.6+d*.4+(ht-100.)*.006)); }
  heath=max(heath,smoothstep(.30,.62,t.g+j*.40)); if(heath>.001)
    g=mix(g,mix(mix(vec3(.196,.214,.082),vec3(.318,.262,.118),smoothstep(.4,.6,b*.5+d*.5)),vec3(.262,.176,.150),smoothstep(.54,.68,c*.7+a*.3)*.7)*(.82+.34*d),heath*(1.-.6*uAutumn));
  if(h>80.) old=smoothstep(.0,.035,nz(p*.027+.2)*.62+c*.30+d*.08-.545+(h-122.)*.0055)*smoothstep(.50,.66,up)*smoothstep(88.,108.,h);
  old=max(old,smoothstep(.38,.56,t.r+j*.44)*smoothstep(.42,.58,up));
  vec3 earth=mix(vec3(.268,.168,.090),vec3(.372,.250,.142),smoothstep(.4,.65,c*.5+d*.5)), grav=mix(vec3(.300,.272,.232),vec3(.455,.420,.360),step(.55,nz(p*.62))), ash=mix(vec3(.050,.042,.040),vec3(.135,.122,.115),smoothstep(.35,.7,c*.6+b*.4));
  float we=smoothstep(.42,.56,s.r+j*.42), wg=smoothstep(.42,.56,s.g+j*.42), wa=smoothstep(.34,.6,s.b+j*.42);
  float tr=max(smoothstep(.10,.42,s.r+j*.30),smoothstep(.10,.42,s.g+j*.30)); g=mix(g,vec3(.330,.330,.150)*(.86+.3*c),tr*.62);
  float wl=max(smoothstep(.40,.48,a4.b*.50+s.a*.26*step(.02,a4.b)+j*.62),we*smoothstep(.35,.60,a4.b+j*.3)); vec3 lit=mix(vec3(.180,.128,.066),vec3(.262,.188,.092),smoothstep(.4,.62,c*.5+d*.5)); lit=mix(lit,vec3(.390,.200,.066),uAutumn*.55);
  float mid=smoothstep(.72,1.,s.r+j*.25); earth=mix(earth,vec3(.445,.318,.196),mid*.45*(.6+.8*d)); earth*=1.-.20*(1.-smoothstep(.42,.80,s.r+j*.42));
  float p1=nz(p*.83+.5), p2=nz(p.yx*1.37+.13); grav*=.84+.34*smoothstep(.35,.65,p1*.5+p2*.5); grav*=1.-.18*(1.-smoothstep(.45,.85,s.g+j*.42));
  vec3 col=mix(g,earth,we); col=mix(col,grav,wg); col=mix(col,ash,wa); wl*=(1.-wg)*(1.-wa); col=mix(col,lit,wl);
  col=mix(col,mix(vec3(.268,.262,.255),vec3(.425,.408,.378),smoothstep(.38,.62,d*.5+c*.5))*(.86+.3*nz(p*.55)),bald*(1.-wg)*(1.-we));
  float wk=smoothstep(.40,.54,t.b+j*.16), wf=smoothstep(.40,.54,t.a+j*.10); col=mix(col,vec3(.310,.292,.262)*(.88+.24*c),wk); col=mix(col,vec3(.372,.356,.326)*(.88+.24*c),wf); wl*=(1.-wk)*(1.-wf);
  float sandE=coast/1.5+(b-.5)*3.2+(c-.5)*1.6; float sand=(1.-smoothstep(3.7,4.25,sandE))*(1.-smoothstep(1.7,3.,h+(c-.5)*1.2));
  vec3 sc=mix(vec3(.640,.480,.290),vec3(.770,.610,.390),smoothstep(.35,.65,d*.5+c*.5)); sc=mix(vec3(.330,.240,.150),sc,smoothstep(-.14,.10,h+(c-.5)*.10)); sc=mix(sc,vec3(.86,.72,.50),(1.-smoothstep(.0,.05,abs(h-.52-(b-.5)*.3)))*.35);
  float pathk=max(we*smoothstep(.60,.95,s.r),wg*smoothstep(.60,.95,s.g))*.92;
  pathk=max(pathk,max(wk,wf)); col=mix(col,sc,sand*(1.-pathk)); float rock=smoothstep(.30,.42,(1.-up)+(c-.5)*.16)*(1.-sand*.6); vec3 rc=mix(vec3(.205,.205,.212),vec3(.365,.350,.325),smoothstep(.38,.62,nz(vec2(p.x*.12,h*.22+p.y*.05)))); rc=mix(rc,vec3(.19,.24,.08),smoothstep(.55,.7,b)*.6); col=mix(col,rc,rock);
  col=mix(col,mix(vec3(.60,.70,.86),vec3(.88,.91,.94),smoothstep(.35,.62,d)),old);
  col=mix(col,col*vec3(.44,.50,.66),ao*.8); o.grass=(1.-we)*(1.-wg)*(1.-.55*tr)*(1.-wa)*(1.-sand)*(1.-rock)*(1.-wl*.92)*(1.-.45*heath)*(1.-bald)*(1.-old)*(1.-wk)*(1.-wf)*(uFellT<-.5?1.:.45*(1.-smoothstep(24.,60.,h)));
  o.R=sand*(1.-rock)*(1.-pathk); o.S=rock; o.E=we*(1.-o.R)*(1.-rock)*(1.-wg)*(1.-wl); o.G=max(wg,bald*.30)*(1.-o.R)*(1.-rock); o.S=max(o.S,bald*.75*(1.-wg)); o.L=wl*(1.-o.R)*(1.-rock); o.K=wk*(1.-o.R)*(1.-rock); o.F=wf*(1.-o.R)*(1.-rock); o.E*=(1.-wk)*(1.-wf); o.G*=(1.-wk)*(1.-wf); { float k=1.-old; o.R*=k; o.S*=k; o.E*=k; o.G*=k; o.L*=k; o.K*=k; o.F*=k; } o.J=vec3(b,c,d); o.C=g*mix(vec3(1.),vec3(.44,.50,.66),ao*.8); return col; }
