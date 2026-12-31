/* What every shader shares: the light and the air of the hour (set each frame by src/sky.gd), and the land the hero walks on. Ported from the browser version's src/shade.js. */
global uniform float uTime; global uniform vec2 uWind; global uniform float uSea; global uniform vec3 uHero; global uniform vec3 uEye; global uniform vec4 uShow;
global uniform sampler2D uN : repeat_enable, filter_linear_mipmap_anisotropic;
global uniform vec3 uSunD; global uniform vec3 uSunI; global uniform vec3 uSunC; global uniform vec3 uHemS; global uniform vec3 uHemG; global uniform vec3 uBounce;
global uniform vec3 uSunP; global uniform vec3 uTop; global uniform vec3 uHor; global uniform vec3 uFogC; global uniform float uFogD; global uniform vec3 uGlow; global uniform vec3 uBelt; global uniform float uGk; global uniform float uNight;
global uniform vec2 uCs; global uniform float uShade;
/* the weather: uWx wet, snow lying, how hard the clouds' shadows are, rain; uMist how much and how high it lies; uFlash the lightning: which way (x, z) and how bright; uAutumn, uWinter, uSpring 0..1 (none: summer) */
global uniform vec4 uWx; global uniform vec2 uMist; global uniform vec4 uFlash; global uniform float uAutumn; global uniform float uWinter; global uniform float uSpring;
float toon(float l){ return smoothstep(-.02,.1,l)*.62+smoothstep(.38,.54,l)*.38; }
/* two numbers by lot, 0 to 1, for a square of a grid, always the same ones. By whole numbers: with fract(sin(..)) a square some hundred metres out was given another number by each of its neighbours (what is rounded there differs), and every stone of a street was torn at the grid's lines */
vec2 lots(vec2 i){ uvec2 u=uvec2(ivec2(i))*1664525u+1013904223u; u.x+=u.y*1664525u; u.y+=u.x*1664525u; u^=u>>uvec2(16u); u.x+=u.y*1664525u; u.y+=u.x*1664525u; u^=u>>uvec2(16u); return vec2(u&uvec2(65535u))/65535.; }
vec3 lin(vec3 c){ return mix(pow((c+.055)/1.055,vec3(2.4)),c/12.92,step(c,vec3(.04045))); }
/* the air far off takes the sun's glow on his side of the sky and the blue across from it */
vec3 airCol(vec3 v,vec3 c){ float a=clamp(dot(normalize(v.xz+vec2(.00001)),normalize(uSunP.xz+vec2(.00001)))*.5+.5,0.,1.), l=1.-smoothstep(.05,.55,abs(v.y)); c=mix(c,uBelt,(1.-a)*(1.-a)*.55*uGk*l); return mix(c,uGlow,pow(a,5.)*.62*uGk*l); }
/* the mist lies low and in drifts, thick in the hollows: how much of it there is between the eye and a place. uMist: how much, how high it lies */
float mistK(vec3 e,vec3 p){ if(uMist.x<.004) return 0.; const float H=3.4; float L=distance(e,p), a=max(e.y-uMist.y,0.), b=max(p.y-uMist.y,0.), d=b-a, m=abs(d)<.05?exp(-a/H):(exp(-a/H)-exp(-b/H))*H/d; m*=.62+.76*smoothstep(.36,.64,textureLod(uN,p.xz*.0091+uTime*vec2(.0021,.0008),0.).r); return (1.-exp(-uMist.x*.040*max(L-7.,0.)*m))*.93; }
vec4 fogAt(vec3 p,vec3 eye){ vec3 rd=p-eye; float d=length(rd); vec3 ac=airCol(rd/d,uFogC); float f=(1.-exp(-uFogD*uFogD*d*d))*.86+.14*(1.-exp(-d*.0009)), m=mistK(eye,p); return vec4(mix(ac,ac*1.05+.015,m),1.-(1.-f)*(1.-m)); }
/* the shadows of the clouds, going over the land */
float cloudSh(vec2 p){ vec2 q=p+uCs; float a=textureLod(uN,q*.0037,0.).r*.68+textureLod(uN,q*.0113+.3,0.).r*.32; return smoothstep(.50,.60,a); }
/* the great shade of the fells over the land, further than the engine's own shadows go, in a water that has it written down (the north: tools/world/north_lay.py, src/cold.gd): how high over a place the sun begins, hour by hour. uFellT under nought: none */
global uniform sampler3D uFell : filter_linear, repeat_disable; global uniform vec4 uFellB; global uniform float uFellT;
float inSun(vec3 p){ if(uFellT<0.) return 1.; vec2 u=(p.xz-uFellB.xy)/uFellB.zw; vec2 e=smoothstep(vec2(0.),vec2(.03),u)*smoothstep(vec2(0.),vec2(.03),1.-u); float h=textureLod(uFell,vec3(u,uFellT),0.).r; return mix(1.,smoothstep(h-3.,h+7.,p.y),e.x*e.y); }
vec3 sunAt(vec2 p){ return uSunI*(1.-uShade*cloudSh(p)); }
/* in the wood: how much leaf stands over a place (land.gd's map; src/sky.gd hands it on). The crowns let the sun through in flecks that lie the same way on all they fall on, and the light between them is green and soft */
global uniform sampler2D uLeaf : filter_linear, repeat_disable; global uniform vec4 uLeafB;
float leafAt(vec2 p){ vec2 u=(p-uLeafB.xy)/uLeafB.zw; return u.x<.002||u.y<.002||u.x>.998||u.y>.998?0.:textureLod(uLeaf,u,0.).r; }
/* k: how far they slide along for each metre up. In the air (shaft.gdshaderinc) that is the sun's own way. On a trunk it may not be: with the sun level one metre up is seven along, and round flecks are pressed into level stripes, a barcode on every tree; so there it stops where they are still about as high as they are wide */
float fleckAt(vec3 p,vec2 k){ vec2 q=p.xz-k*p.y; q+=sin(uTime*vec2(.83,.71)+q.yx*.45)*.09*clamp(length(uWind),0.,2.); return smoothstep(.555,.635,textureLod(uN,q*.21,0.).r*.60+textureLod(uN,q*.67+.4,0.).r*.40); }
float fleck(vec3 p){ return fleckAt(p,uSunD.xz/max(uSunD.y,.14)); }
float fleckOn(vec3 p){ vec2 k=uSunD.xz/max(uSunD.y,.14); return fleckAt(p,k*min(1.,1.1/max(length(k),.001))); }
/* under the ground (src/cave.gd): the daylight worked out there beforehand (uCv: whence it comes, and how much of it), where the sun itself reaches (uCvS); uCvK.x how bright the day is outside, 0 when he is not in the cave, .y how far his eyes have got used to the dark */
global uniform sampler3D uCv : filter_linear, repeat_disable; global uniform sampler3D uCvS : filter_linear, repeat_disable; global uniform vec3 uCvA; global uniform vec3 uCvB; global uniform vec3 uCvC; global uniform vec2 uCvK;
float dayUnder(vec3 p,vec3 n,out vec3 from){ vec4 l=textureLod(uCv,(p+n*.42-uCvA)/uCvB,0.); from=l.rgb*2.-1.; return l.a*l.a*.9*max(.10,1.+1.75*dot(n,from)); }
/* how much of the sun comes through a hole to a place, the leaves over it moving in it */
float sunUnder(vec3 p){ vec2 q=p.xz-vec2(.300,-.240)*p.y; float a=textureLod(uN,q*.105+uTime*.0012,0.).r, b=textureLod(uN,q.yx*.21-uTime*.0016,0.).b, d=textureLod(uN,q*.62+uTime*vec2(.006,-.004),0.).r; return smoothstep(.10,.50,textureLod(uCvS,(p+uSunD*.40-uCvA)/uCvC,0.).r)*(.25+1.05*smoothstep(.40,.62,a*.55+b*.45)+.55*smoothstep(.46,.60,d))*uCvK.y; }
/* by night he sees less of the ground the further off it lies: a very wide, soft falling off, no edge to it */
float nearNight(vec3 p){ if(uNight<.01||uCvK.x>0.) return 1.; vec3 d=p-uHero; return 1.-.42*uNight*(1.-.5*uWx.y)*(1.-exp(-dot(d,d)*.0075)); }
/* the sun at a place in the trees' shade or out of it (att), and the green light under them */
vec3 sunIn(vec3 p,float att,out vec3 soft){ soft=vec3(0.); if(uCvK.x>0.) return uSunI*att*sunUnder(p); vec3 s=sunAt(p.xz)*nearNight(p)*inSun(p); if(uNight>.6) return s*att; float lf=smoothstep(.05,.36,leafAt(p.xz)); if(lf<=0.) return s*att; soft=s*vec3(.52,.68,.26)*.20*lf*(1.-att*.6)*(1.-uNight*1.6); float d=length(p-uEye); if(att<.96&&d<70.) att=max(att,fleckOn(p)*lf*.80*(1.-smoothstep(40.,70.,d))); return s*att; }
/* a gust goes over the land with the wind: 0 between them, 1 in the middle of one. The grass lies down under it, then the bushes, then the trees */
float gustAt(vec2 p){ vec2 q=p+uCs*1.8; float a=.5+.5*sin(dot(q,vec2(.046,.020))+1.5*sin(dot(q,vec2(-.013,.037)))), b=.5+.5*sin(dot(q,vec2(.017,.009))+1.1*sin(dot(q,vec2(.007,-.019)))+.8); return a*a*(.30+.70*b); }
/* under a roof (src/lights.gd lays the map): x how much of the sky the place sees, y whether a roof is over it */
global uniform sampler2D uRoom : filter_linear, repeat_disable; global uniform vec3 uRoomAt;
vec2 roomAt(vec3 p,vec3 n){ vec2 q=(p.xz+n.xz*.34-uRoomAt.xy)/uRoomAt.z; if(q.x<.005||q.y<.005||q.x>.995||q.y>.995) return vec2(1.,0.); vec4 m=textureLod(uRoom,q,0.); return vec2(p.y<m.g+.06?m.r:1.,p.y<m.g-.14?smoothstep(.25,.75,m.b):0.); }
/* how open to the weather a place lies: 0 in a house, and under a stall's awning or a shed's roof, which stands in the fourth place of the map and takes no light away */
float openTo(vec3 p){ vec2 q=(p.xz-uRoomAt.xy)/uRoomAt.z; if(q.x<.005||q.y<.005||q.x>.995||q.y>.995) return 1.; vec4 m=textureLod(uRoom,q,0.); float o=p.y<m.g-.14?1.-smoothstep(.25,.75,m.b):1.;
#ifdef OWN_LAND
  /* (on the ground it drives in further here than there) */ m.a=textureLod(uRoom,q+((texture(uN,p.xz*.21).rg-.5)*1.5+(texture(uN,p.zx*1.1).rg-.5)*.5)/uRoomAt.z,0.).a;
#endif
  return o*smoothstep(-.22,-.08,p.y-m.a); }
/* The same for a face that looks along n. The map's squares are half a metre, and a wall stands on the edge between two of them: its inner side was half out of doors, and snow lay on every log within. So a face
   asks a step before itself, the inner side in the room and the outer in the yard; what looks up (a floor along the wall, the plate under the roof) is within if anything close by it is. The ground asks for itself. */
float openBy(vec3 p,vec3 n){
#ifdef OWN_LAND
  return openTo(p);
#else
  float h=length(n.xz); if(h>.15) return openTo(p+vec3(n.x,0.,n.z)*(.34/h));
  return min(min(openTo(p+vec3(.28,0.,0.)),openTo(p-vec3(.28,0.,0.))),min(openTo(p+vec3(0.,0.,.28)),openTo(p-vec3(0.,0.,.28))));
#endif
}
/* what the weather leaves on a thing out of doors: darker and richer when wet, white on what faces up in snow. wet, snow: how much of each this thing takes. Gives back how open to the weather it lies */
float weatherOn(inout vec3 c,vec3 p,vec3 n,float wet,float snow){ if(uWx.x+uWx.y<.002) return 0.; float o=openBy(p,n); c*=1.-wet*uWx.x*o; if(uWx.y>.002){ float ns=texture(uN,p.xz*.23).r*.6+texture(uN,p.xz*.9+p.y*.3).g*.4, s=smoothstep(.95-uWx.y*.80,1.18-uWx.y*.80,n.y*.78+(ns-.5)*.55+.12)*o*smoothstep(-.03,.12,n.y); /* (none on an upright wall: it ran down the boards there in white streaks) */ c=mix(c,mix(vec3(.74,.79,.88),vec3(.84,.865,.89),smoothstep(.3,.7,ns)),s*snow); } return o; }
/* the sky in the wet skin of what faces up */
vec3 wetShine(vec3 view,vec3 vn,float up,float k){ float fw=pow(1.-clamp(dot(view,vn),0.,1.),3.); return uHor*(fw*fw*.30+.018)*smoothstep(.15,.9,up)*uWx.x*k; }
/* the leaves turn, each tree to a colour of its own: yellow, ochre, rust. What is evergreen (pine, juniper, heather) has more blue in its green, and stays */
/* in spring they are new and light, in winter what still hangs is withered */
vec3 turned(vec3 c,vec2 p){ if(uAutumn+uWinter+uSpring<.001) return c; float gr=smoothstep(.012,.05,c.g-max(c.r,c.b)*1.02)*smoothstep(3.9,4.5,c.g/max(c.b,.001)), t=fract(sin(dot(floor(p*.16),vec2(12.99,78.23)))*43758.5); vec3 a=mix(vec3(.62,.36,.06),mix(vec3(.55,.20,.05),vec3(.66,.46,.10),step(.66,t)),step(.33,t))*(c.g*2.6+.10); c=mix(c,a,gr*uAutumn*.82); c=mix(c,mix(vec3(.40,.60,.085),vec3(.55,.66,.12),t)*(c.g*1.5+.40),gr*uSpring*.84); return mix(c,vec3(.36,.23,.14)*(c.g*1.6+.35),gr*uWinter*.80); }
/* the light that is not the sun's: the sky over it, the ground under it, and the warmth the sunlit ground throws back up */
vec3 roofed(vec3 l,float sk){ return l*mix(mix(vec3(.70,.575,.455),vec3(.62,.60,.62),uNight),vec3(1.),smoothstep(0.,.65,sk)); }
/* the light of a fire or a torch: soft, warm, round the corners a little. where: 0 the lamp stands under a roof and lights only what is under one, .5 in the open, 1 it throws shadows, which see to that (src/lights.gd) */
vec3 lampAt(vec3 c,float att,float l,float where,vec3 p,vec3 n){ float k=smoothstep(-.35,.90,l); if(where<.75){ float r=roomAt(p,n).y; k*=where<.25?r:1.-.85*r; } /* at the edge of what it reaches by night the eye sees that it is lighter, and hardly what colour it is: brown earth went blood red there */ if(uCvK.x<=0.) c=mix(c,dot(c,vec3(.30,.55,.15))*vec3(1.14,.98,.80),.94*uNight*(1.-smoothstep(.06,.75,c.r*att/PI))); return c*att*k/PI; }
/* (while the sun is low the glow round him lights what leans his way, so that the ground has its forms under a bright evening sky and is not one flat dark green) */
/* (by night the eye sees little colour: what is green by day is a dark blue-grey, until a light falls on it, which comes to its own colour in lampAt) */
vec3 byNight(vec3 a){ return mix(a,dot(a,vec3(.25,.60,.15))*vec3(.66,.94,1.40),.55*uNight*(1.-.6*uWx.y)); }
vec3 skyLight(vec3 a,vec3 n){ a=byNight(a); float up=n.y*.5+.5, lo=uGk*(1.-smoothstep(.10,.34,abs(uSunP.y)))*(uFellT<0.?1.:.12); vec3 l=mix(uHemG,uHemS,up)+uBounce*(1.-up); if(lo>.01){ vec2 s=normalize(uSunP.xz+vec2(.00001)); float w=clamp(.32+dot(n.xz,s)*1.9,0.,1.); l+=mix(vec3(dot(uGlow,vec3(.30,.50,.20))),uGlow,.45)*vec3(1.,.96,.80)*lo*w*w*.85; } return a*l/PI; }
/* that light on a thing of the colour a, and the little a man's eye makes out round himself; ao: how open the spot is */
vec3 underLight(vec3 a,vec3 p,vec3 n,float day,float ao){ vec3 toH=uHero+vec3(0.,1.5,0.)-p; float hd=length(toH), own=exp(-hd*hd*.022)*(.62+.38*dot(n,toH/max(hd,.1)));
  vec3 d=mix(vec3(.60,.86,1.26),vec3(1.12,1.02,.80),smoothstep(.015,.30,day))*pow(day,.70)*8.8*uCvK.x, dim=vec3(.026,.034,.054)*(.78+.22*n.y)+vec3(.21,.235,.28)*own; return a*(d*ao+dim*mix(ao,1.,.25))*uCvK.y/PI; }
/* the sun on what stands clear of the leaves' shade: people */
vec3 sunOn(vec3 p){ return uCvK.x>0.?uSunI*sunUnder(p):sunAt(p.xz)*inSun(p); }
/* he on the board of what he wears (src/ui/figure.gd, whose eye sees only the layer 1<<18) stands in daylight at all hours. e: his light as it is out there; n: seen from the eye */
vec3 onBoard(vec3 e,vec3 a,vec3 n,uint layers){ return layers==262144u?mix(e,a/PI*(mix(vec3(.55,.52,.40),vec3(.70,.84,1.06),n.y*.5+.5)+vec3(1.75,1.55,1.25)*toon(dot(n,normalize(vec3(-.50,.62,.60))))),uNight*step(uCvK.x,0.)):e; }
/* the light that is not the sun's, out of doors or under the ground */
vec3 skyAt(vec3 a,vec3 p,vec3 n){ if(uCvK.x>0.){ vec3 from; float day=dayUnder(p,n,from); return underLight(a,p,n,day,1.); } return skyLight(a,n)*nearNight(p); }
/* four round places where the grass is short or gone (src/rite.gd): x, z, how wide, how much of it is gone */
global uniform mat4 uBare;
/* and one where no snow lies on anything (the cairn on Vardey): the fourth, how wide it is below nought */
float dryAt(vec2 p){ return uBare[3].z<0.?smoothstep(.85,1.,distance(p,uBare[3].xy)/-uBare[3].z):1.; }
float bareAt(vec2 p){ if(uBare[0].z<=0.) return 1.; float k=1., w=(textureLod(uN,p*.31,0.).r-.5)*1.4; for(int i=0;i<4;i++) if(uBare[i].z>0.) k*=1.-uBare[i].w*(1.-smoothstep(uBare[i].z*.62,uBare[i].z,distance(p,uBare[i].xy)+w*uBare[i].z*.35)); return k; }
