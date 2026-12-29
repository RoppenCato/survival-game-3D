shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_back;
/* A rune stone (src/rite.gd): split stone with one worked face, round its edge a band of runes that ends in a serpent's head (ui/art/rite_bands.png, tools/sculpt/rite_bands.py), in the middle one rune, cut deep.
   band, fill: how far the blood has come, along the band from the tail to the head, and down through the rune; look: 0 to 1, he looks at it, and it wakes; hot: 0 to 1, the lightning has just written it; cut: 0 the rune is not there yet;
   mud: how much earth still clings to it. The six pieces it breaks into have the same measure as the whole, so what is cut in it breaks with it */
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/land.gdshaderinc"
#include "res://shaders/lays.gdshaderinc"
uniform sampler2D uBand : filter_linear, repeat_disable; uniform vec4 seg[24]; uniform int segs = 0; uniform float cell = 0.; uniform vec3 mid = vec3(0.,1.04,.047); /* where the rune's middle is, and how large a step of its field */
uniform float band = 0.; uniform float fill = 0.; uniform float look = 0.; uniform float hot = 0.; uniform float cut = 1.; uniform float mud = 0.; uniform float beat = 0.;
varying vec3 vO; varying vec3 vNo; varying vec3 vW; varying vec3 vWN; varying vec3 vC; varying float vWet;
void vertex(){ vO=VERTEX; vNo=NORMAL; vC=lin(CUSTOM0.rgb); vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vWN=normalize(MODEL_NORMAL_MATRIX*NORMAL); }
vec4 bandAt(vec2 p){ vec2 u=vec2(p.x/1.40+.5,1.-(p.y+.10)/2.30); if(u.x<.004||u.x>.996||u.y<.0||u.y>1.) return vec4(1.,0.,0.,1.); return textureLod(uBand,vec2((u.x+cell)/5.,u.y),0.); }
/* how near the rune's lines are: x the distance, yz which way it grows, w how far down the rune the nearest place is */
vec4 signAt(vec2 p){ vec2 q=vec2((p.x-mid.x)/mid.z+5.,7.-(p.y-mid.y)/mid.z); vec4 o=vec4(9.,0.,0.,0.); for(int i=0;i<segs;i++){ vec2 a=seg[i].xy, d=seg[i].zw-a; float t=clamp(dot(q-a,d)/max(dot(d,d),1e-5),0.,1.); vec2 e=q-a-d*t; float l=length(e); if(l<o.x) o=vec4(l,e/max(l,1e-4),(a.y+d.y*t)/14.); } o.x*=mid.z; o.z=-o.z; return o; }
/* what runs down out of the ends of the lines */
float dripAt(vec2 p,float k){ vec2 q=vec2((p.x-mid.x)/mid.z+5.,7.-(p.y-mid.y)/mid.z); float o=0.; for(int i=0;i<segs;i++){ vec2 e=seg[i].y>seg[i].w?seg[i].xy:seg[i].zw; float r=fract(sin(float(i)*12.9+cell*7.)*43758.5), L=(1.2+3.6*r)*k, y=q.y-e.y, x=(q.x-e.x-.18*(r-.5)+(textureLod(uN,vec2(q.y*.09,r*9.),0.).r-.5)*.7)*mid.z; if(y>-.2&&y<L) o=max(o,1.-smoothstep(.0045,.0075,abs(x)-.0035*smoothstep(L-.35,L-.05,y))); } return o; }
void fragment(){ vec3 c=vC, le=vec3(0.), no=normalize(vNo), wn=normalize(vWN); float far=-VERTEX.z; mat3 M=mat3(normalize(MODEL_MATRIX[0].xyz),normalize(MODEL_MATRIX[1].xyz),normalize(MODEL_MATRIX[2].xyz));
  float on=smoothstep(.80,.94,no.z)*smoothstep(.132,.146,vO.z); stoneLay(c,le,vO+vec3(cell*2.3,cell*1.7,0.),no,.62,mix(1.,.62,on),true);
  vec2 p=vO.xy; float g=texture(uN,p*2.7).r-.5, g2=texture(uN,p*9.).g-.5; vec3 em=vec3(0.); float wet=0.;
  /* the earth it came up through */ float so=smoothstep(.42,.60,texture(uN,vO.xz*1.3+vO.y*.31).r*.6+texture(uN,vO.zy*3.1).g*.4+.38*(mud-1.)+.30*(1.-smoothstep(0.,1.4,vO.y)))*mud; c=mix(c,mix(vec3(.085,.055,.034),vec3(.165,.108,.066),smoothstep(-.2,.2,g+g2)),so*.88);
  if(on>.01){ float e=1.2/max(1.,900./max(far,.5)); /* so many metres a point of the picture is */ vec4 b=bandAt(p); float bd=b.r*.030+g2*.0012; vec2 px=vec2(.006,0.); vec2 bg=vec2(bandAt(p+px.xy).r-bandAt(p-px.xy).r,bandAt(p+px.yx).r-bandAt(p-px.yx).r); bg/=max(length(bg),.08);
    vec4 s=signAt(p); float sd=s.x+g2*.0022+g*.0025, WB=.0066, WS=.0185*cut; float cb=1.-smoothstep(WB-e*.5-.0012,WB+e*.5+.0012,bd), cs=(1.-smoothstep(WS-e*.5-.0015,WS+e*.5+.0015,sd))*step(.01,cut); cb*=1.-so*.5;
    float cc=max(cb,cs); vec2 lean=(cs>cb?s.yz*smoothstep(.0,.004,s.x):bg)*cc;
    /* newly split stone is pale in the cut, and its depth is dark */ float deep=cs>cb?1.-smoothstep(.0,WS*.75,sd):(1.-smoothstep(.0,WB,bd))*.8; c=mix(c,c*1.25+vec3(.055,.050,.045),cc*.65); c*=1.-.62*deep*cc; c*=1.-.16*(1.-smoothstep(WS,WS+.035,sd))*cut;
    /* old paint, nearly gone, in the band */ c=mix(c,c*vec3(1.05,.84,.76),b.g*.35);
    float fb=smoothstep(-.012,.012,band*1.04-b.b+g*.03)*step(.002,band), fs=smoothstep(-.03,.03,fill*1.12-s.w+g*.10)*step(.002,fill), dr=dripAt(p,smoothstep(.35,1.,fill))*(1.-cs), bl=max(max(cb*fb,cs*fs),dr*.92);
    /* the stone round the cut has drunk of it */ float soak=max((1.-smoothstep(WB,WB+.012,bd))*fb,(1.-smoothstep(WS,WS+.020,sd))*fs)*.5; c=mix(c,vec3(.120,.022,.016),soak);
    float brim=cs>cb?smoothstep(WS*.45,WS,sd):smoothstep(WB*.4,WB,bd); vec3 bc=mix(vec3(.205,.011,.008),vec3(.075,.004,.004),brim*.7); c=mix(c,bc,bl); wet=bl; le=mix(le,vec3(0.),bl*.9);
    /* the walls of the cut lean in; blood stands level in it, a little higher in the middle */ no=normalize(no+vec3(-lean*mix(1.05,-.42,bl),0.)*mix(1.,.8,bl));
    float pul=.55+.45*sin(beat)*sin(beat*.5); em+=vec3(.95,.060,.022)*look*(cs*fs*(1.-brim*.75)*(.55+.45*pul)+cb*fb*.10)*.62;
    float ht=hot*hot; em+=(mix(vec3(1.5,.20,.02),vec3(1.9,1.35,.75),smoothstep(.55,1.,hot))*cs+vec3(1.1,.16,.03)*(1.-smoothstep(WS,WS+.05*hot,sd))*.55)*ht*1.6; c=mix(c,vec3(.03,.026,.024),(1.-smoothstep(WS,WS+.055,sd))*min(1.,hot*2.)*.7); }
  no=normalize(no+le*.55); wn=normalize(M*no); float op=weatherOn(c,vW,wn,.30*(1.-wet),.9*(1.-on)*dryAt(vW.xz)); NORMAL=normalize((VIEW_MATRIX*vec4(wn,0.)).xyz); ALBEDO=c; ROUGHNESS=1.; vWet=wet; SPECULAR=mix(.55,.0,wet); EMISSION=skyAt(c,vW,wn)+em;
  vec3 vv=normalize(CAMERA_POSITION_WORLD-vW); float fr=pow(1.-clamp(dot(vv,wn),0.,1.),3.); EMISSION+=wet*(uHor*.7+uGlow*.35*uGk*max(0.,dot(reflect(-vv,wn),uSunP)))*(.05+.6*fr); if(op>0.) EMISSION+=wetShine(VIEW,NORMAL,wn.y,op*.8); FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
void light(){ float w=vWet; vec3 h=normalize(LIGHT+VIEW); float gl=w*pow(max(dot(NORMAL,h),0.),42.)*1.9; if(!LIGHT_IS_DIRECTIONAL){ DIFFUSE_LIGHT+=lampAt(LIGHT_COLOR,ATTENUATION,dot(NORMAL,LIGHT),SPECULAR_AMOUNT,vW,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz); SPECULAR_LIGHT+=LIGHT_COLOR*ATTENUATION*gl*.10; } else { vec3 so, s=sunIn(vW,ATTENUATION,so); DIFFUSE_LIGHT+=s*toon(dot(NORMAL,LIGHT))/PI+so/PI; SPECULAR_LIGHT+=s*gl*.16; } }
