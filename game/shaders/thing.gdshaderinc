/* Trees, plants, rocks, wood: vertex colours (CUSTOM0: sRGB, and how much it sways). CROWN (a tree far off: its lumps broken into leaves), LEAF, SWAY, FADE (thins out right before the eye), THIN, ROCK, CRAG (the rock under a castle, in beds and blocks), SLIM (posts, lanterns, roofed lanes: they go whole and early), GRAIN, INK (how much of the line it takes), SHADOWS (only throws a shadow), PLAIN (few faces with a picture on them of all that is there: tools/sculpt/plain.py), GLOW (the faint rim of light round what he can use, so many points of the picture broad at 1440 high; 0. marks out the thing itself, which stays free of it: src/glow.gd) */
#include "res://shaders/common.gdshaderinc"
#if defined(ROCK) || !defined(MULTI)
#include "res://shaders/land.gdshaderinc"
#endif
#ifdef ROCK
#include "res://shaders/lays.gdshaderinc"
varying vec4 vFoot;
#endif
#ifndef MULTI
#ifdef GLOW
#ifndef GLOW_Z
#define GLOW_Z .00008
#endif
instance uniform float glow = 0.;
#endif
instance uniform vec4 tint = vec4(1.);
/* What stands on a slope follows it with its foot: x how high up the bending reaches (0: a thing that moves, not bent), y the ground's height where it stands, z 1: only drawn down to the ground, never lifted (stones), w how much of it. x under 0: a felled tree, cut off that high up, y how thick it is there: the roots stay with the stump */
instance uniform vec4 foot = vec4(0.);
/* one shape melts into the next while he goes, none leaps out or in: x how far off it comes, y over how many metres, z how far off it goes, w over how many (things.gd, _add) */
instance uniform vec4 melt = vec4(0.);
instance uniform vec3 heart = vec3(0.); /* where that is measured to, if not to its foot (a house's middle) */
#ifndef SHADOWS
varying flat vec2 vMelt;
#endif
#ifdef CUT
#include "res://shaders/cut.gdshaderinc"
#endif
/* a plant bent aside: xy how far it leans for each metre up, z how far it is parted, w along what way */
instance uniform vec4 push = vec4(0.);
global uniform vec2 uDrag;
#ifdef SHADOWS
#define LEAF_MID VERTEX
#else
#define LEAF_MID CUSTOM1.xyz
#endif
float footAt(vec3 q,vec3 at){ float h=q.y-at.y; if(foot.x<=0.||h>foot.x) return 0.; vec2 u=(q.xz-NB.xy)/NB.zw; if(u.x<=.001||u.y<=.001||u.x>=.999||u.y>=.999) return 0.; float d=hAt(q.xz).r-foot.y; if(foot.z>.5) d=min(d,0.); return clamp(d,-1.6,1.6)*foot.w*(1.-smoothstep(foot.x*.12,foot.x,h)); }
/* foot.z 2: a shelf of a cliff. What looks down in it is drawn to the wall under it, so that it grows out of the rock as a rib and is no block hung there */
float ribAt(vec3 q,float up){ vec2 u=(q.xz-NB.xy)/NB.zw; if(up>.05||u.x<=.001||u.y<=.001||u.x>=.999||u.y>=.999) return 0.; return clamp(hAt(q.xz).r-.04-q.y,-1.4,0.)*smoothstep(.05,-.35,up); }
/* a move in the world, turned back into the thing's own measure */
vec3 inOwn(vec3 d,mat3 m){ return vec3(dot(m[0],d)/dot(m[0],m[0]),dot(m[1],d)/dot(m[1],m[1]),dot(m[2],d)/dot(m[2],m[2])); }
#endif
/* TWIG: CUSTOM1 is a leaf's way to the twig it hangs on (tools/export/twigs.gd): in winter it is off, in spring it unfolds */
#ifdef NEEDLE
varying vec2 vNd; /* along a spruce twig's card (0: no such card) and across it */
#endif
varying vec3 vW; varying vec3 vC; varying vec3 vWN; varying flat float vLf;
#ifdef PLAIN
uniform sampler2D plain:source_color,filter_linear_mipmap_anisotropic,repeat_disable; varying vec2 vPl; varying flat vec2 vPlAt; /* where on the sheet (under 0: it has its own colour) */
#endif
#ifdef LIT
varying float vLit; /* a pane of horn or gut with a light behind it: how much it shines by itself; about .03: indoors, where no snow or wet ever lies, though the same log's outer side is out in the weather */
#endif
#ifdef MOSSY
varying float vMo; /* a village's house in one shape: how much moss may grow on its thatch there, 0 what is not thatched (.98 as for MARKED). Straw of many years and moss lie over the whole roof as they please, by where in the world it is: they end at no piece's edge */
varying float vUp; /* how high on the house */
varying vec2 vSheet; /* from afar its thatch and sod are drawn from sheets, pictures from above of the player's own roofs (tests/homes_thatch.gd): x: twice the sheet's number and where in it; nought: the corner's own colour. A half is as light as the corner */
uniform sampler2DArray sheets:filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D burnt:filter_linear,repeat_disable,hint_default_black; uniform vec4 burnAt=vec4(0.); /* what has burnt of it in a raid (src/raid_fire.gd): from x and z, one over its width, and whether there is any */
#endif
#ifdef BURNS
varying float vMo; /* the shadow of such a house once something burns: where the straw is gone the light comes in (src/raid_fire.gd) */
uniform sampler2D burnt:filter_linear,repeat_disable,hint_default_black; uniform vec4 burnAt=vec4(0.);
#endif
#if defined(FADE) && !defined(LEAF) && !defined(SWAY) && !defined(ROCK) && !defined(LIT) && !defined(CROWN) && !defined(MULTI)
#define MARKED
varying flat float vMark; /* what he builds with: .91 its thatch, .98 what lies under a roof of its own, black with soot, where no snow comes (src/shades.gd) */
varying vec3 vMoon; /* how much of its colour the moon finds there */
#endif
#ifdef MULTI
varying float vBare; /* a crown far off without its leaves: ragged, a haze of twigs */
#endif
#ifdef CROWN
varying float vCrown; /* a lump or a spray of leaves of a tree far off: no wood, no snow */
#endif
#ifdef SPRING
varying float vTw; /* a bush's bare twig: how much of the wood shows through the snow */
#endif
#ifdef SHIP
/* a ship he builds (tools/sculpt/ships.py, src/vessel.gd). CUSTOM1.x: when each piece is laid; y: whose colour it takes, 0 its own, 1 the tar, 2 the painted strake, 3 its own with its grain upright, 4 and 5 the shields' */
uniform float laid = 9.; uniform vec3 inks[6]; varying flat float vInk; varying vec3 vOwn; varying flat vec3 vLie;
#endif
#ifdef BENDS
/* a fishing rod: x and z which way it is bent, in its own measure, and as long as its tip has turned (radians). It keeps its length; little of a bend sits in its tip, a great one runs down to his hands. The same sum as FishShape.bent */
uniform vec3 bends = vec3(0.);
#endif
void vertex(){ float sway=CUSTOM0.a, cutf=0.;
#ifdef PLAIN
  vPl=UV; vPlAt=MODEL_MATRIX[3].xz;
#ifdef SHADOWS
  VERTEX-=NORMAL*.05; /* or it would lie in its own shadow, shingle by shingle */
#endif
#endif
#ifdef SHIP
  { float o=CUSTOM1.x*7.96875, st=floor(o), n=clamp((laid-o)*9.,0.,1.); vInk=floor(CUSTOM1.y*255.+.5); vOwn=VERTEX; vLie=NORMAL; if(laid<=o) VERTEX=vec3(0.,.3,0.); else if(n<1.){ n=(1.-n)*(1.-n); VERTEX+=vec3((st==1.||st==3.)?sign(VERTEX.x)*.45*n:0.,.30*n,0.); } }
#endif
#ifdef BENDS
  { float th=length(bends.xz), u=clamp(VERTEX.y/2.62,0.,1.); if(th>1e-4&&u>0.){ vec2 d=bends.xz/th; float k=mix(2.4,1.15,clamp(th/1.5,0.,1.)), s=0., c=0., a=th*pow(u,k); for(int i=0;i<10;i++){ float q=th*pow((float(i)+.5)*.1*u,k); s+=sin(q); c+=cos(q); }
    float t=dot(VERTEX.xz,d), n=dot(NORMAL.xz,d); VERTEX.xz+=d*(s*.262*u+t*(cos(a)-1.)); VERTEX.y+=c*.262*u-2.62*u-t*sin(a); NORMAL=vec3(NORMAL.x+d.x*(n*(cos(a)-1.)+NORMAL.y*sin(a)),NORMAL.y*cos(a)-n*sin(a),NORMAL.z+d.y*(n*(cos(a)-1.)+NORMAL.y*sin(a))); } }
#endif
#if !defined(MULTI) && !defined(SHADOWS)
  vMelt=vec2(0.,1.); if(melt.y+melt.w>0.){ float d=distance(uEye,(MODEL_MATRIX*vec4(heart,1.)).xyz); if(melt.y>0.) vMelt.x=1.-clamp((d-melt.x)/melt.y+.5,0.,1.); if(melt.w>0.) vMelt.y=1.-clamp((d-melt.z)/melt.w+.5,0.,1.); }
#if defined(LEAF) && defined(SPRING)
  /* he holds a fish up (fish.gd, _shows; uShow: x, z, half its length, how much): reeds and bushes between the eye and it thin away, each whole, for cut off halfway their tops would hang in the air */
  if(uShow.w>0.){ vec2 pe=MODEL_MATRIX[3].xz-uEye.xz, ae=uShow.xy-uEye.xz; float al=length(ae)+.001, ax=dot(pe,ae)/al, sd=length(pe-ae*(ax/al)), r=uShow.z+.90;
    vMelt.x=max(vMelt.x,uShow.w*(1.-smoothstep(r,r+.08,sd))*smoothstep(-1.4,-1.32,ax)*(1.-smoothstep(al+.35,al+.43,ax))); }
#endif
#endif
#ifdef MOSSY
#ifdef MULTI
  const float farOff=1.;
#else
  float farOff=step(.001,melt.y);
#endif
  /* the shape for afar is baked with its roof 12 cm lower, so that the shadow it throws lies under the near one's straw (tests/homes_make.gd, bake). Where it is seen it stands as high as the near one: row melts into row */
  VERTEX.y+=farOff*.12*clamp((VERTEX.y-1.6)/.68,0.,1.);
#endif
#ifdef CUT
  VERTEX=cutPost(VERTEX,CUSTOM0.a);
  vO=VERTEX; VERTEX=leanOut(VERTEX);
#endif
#ifdef NEEDLE
  vNd=CUSTOM1.xy;
#endif
#ifdef TWIG
  float bare=0.; if(CUSTOM1.w>0.){ float o=CUSTOM1.w>1.?0.:CUSTOM1.w*.7; bare=smoothstep(o,o+.3,uWinter); VERTEX+=CUSTOM1.xyz*max(bare,uSpring*(CUSTOM1.w>1.?1.:.15+.45*CUSTOM1.w)); sway*=1.-.65*bare; }
#endif
#ifdef SPRING
  /* no berries in winter (gather.gd, NO_WINTER) */ if(uWinter>.5&&CUSTOM0.r>.2&&CUSTOM0.r>max(CUSTOM0.g,CUSTOM0.b)*2.3) VERTEX=vec3(0.);
  /* a bush's leaves go to their twigs as a tree's do; what has none (fern, heather) keeps its leaves */ float bare=0.; if(dot(CUSTOM2.xyz,CUSTOM2.xyz)>0.){ float o=min(CUSTOM2.w,1.)*.7; bare=smoothstep(o,o+.3,uWinter); VERTEX+=CUSTOM2.xyz*max(bare,uSpring*(.10+.40*min(CUSTOM2.w,1.))); sway*=1.-.6*bare; }
#endif
  vec3 q=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
#ifndef MULTI
  if(foot.x<0.&&VERTEX.y<-foot.x&&length(VERTEX.xz)<foot.y*4.5){ /* the roots, not the tips of low branches */ float r=length(VERTEX.xz); cutf=1.; VERTEX.xz*=min(1.,foot.y/max(r,.001)); VERTEX.y=-foot.x; q=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
  { float fd=foot.z>1.5?ribAt(q,normalize(MODEL_NORMAL_MATRIX*NORMAL).y):footAt(q,MODEL_MATRIX[3].xyz); if(fd!=0.){ VERTEX+=inOwn(vec3(0.,fd,0.),mat3(MODEL_MATRIX)); q.y+=fd; } }
#endif
#ifdef SWAY
  { float gu=gustAt(q.xz), ph=uTime*1.5+q.x*.23+q.z*.19, g=.42+1.15*gu, k=sway*SWAY*g; vec3 t=vec3((sin(ph)+.5*sin(ph*2.3+VERTEX.y*3.)+.6)*k*uWind.x,sin(ph*1.7+VERTEX.x*3.)*k*.35,(cos(ph*.8)+.4*sin(ph*2.9+VERTEX.x*4.))*k*uWind.y);
#ifdef SPRING
    /* a plant he goes through leans from its foot, and parts to both sides of the way he went: each leaf moves whole, measured at its middle (src/brush.gd) */ if(push.z>.001||dot(push.xy,push.xy)>.00001){ mat3 im=mat3(MODEL_MATRIX); vec3 o=im*LEAF_MID; float h=max(o.y,0.), hk=h*h/(h+.22); vec2 n=vec2(-sin(push.w),cos(push.w)); float sd=dot(o.xz,n); vec2 d=push.xy*hk+n*(sd/(abs(sd)+.14))*push.z*.34*hk*exp(-abs(sd)*1.1); t+=inOwn(vec3(d.x,-.5*dot(d,d)/max(h,.15),d.y),im); }
#elif !defined(MULTI)
    /* the low branches of a tree are drawn along a little way by him */ vec3 hv=q-uHero; float hk=smoothstep(.06,.5,sway)*exp(-dot(hv.xz,hv.xz)*1.3)*(1.-smoothstep(1.5,2.4,hv.y))*step(-.4,hv.y); if(hk>.01) t+=inOwn(vec3(uDrag.x,-.35*length(uDrag),uDrag.y)*hk,mat3(MODEL_MATRIX));
#endif
    VERTEX+=t; q=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
#endif
  vW=q; vWN=normalize(MODEL_NORMAL_MATRIX*NORMAL); vC=turned(lin(CUSTOM0.rgb),MODEL_MATRIX[3].xz);
#ifdef TWIG
  vC=mix(vC,vec3(.105,.070,.062)*(.7+.6*fract(vC.g*91.)),smoothstep(.5,1.,bare));
#elif defined(SPRING)
  vC=mix(vC,vec3(.135,.082,.052)*(.7+.6*fract(vC.g*91.)),smoothstep(.5,1.,bare));
#endif
#ifdef SPRING
  vTw=bare*.76;
#endif
#ifdef MULTI
  { vec3 c0=lin(CUSTOM0.rgb); vBare=uWinter*smoothstep(.012,.05,c0.g-max(c0.r,c0.b)*1.02)*smoothstep(3.9,4.5,c0.g/max(c0.b,.001)); vC=mix(vC,vec3(.235,.190,.185),vBare); }
  vC*=INSTANCE_CUSTOM.rgb;
#else
#ifdef SHIP
  vC=lin(CUSTOM0.rgb)*(vInk>.5?inks[int(vInk)]:vec3(1.));
#endif
  vC*=tint.rgb; vC=mix(vC,vec3(.60,.42,.24),cutf);
#endif
#ifdef CROWN
  vCrown=step(.12,CUSTOM0.a)*step(max(CUSTOM0.r,CUSTOM0.b)*1.02,CUSTOM0.g);
#ifdef MULTI
  vCrown*=1.-vBare;
#elif defined(TWIG)
  vCrown*=1.-bare;
#endif
#endif
  vLf=0.;
#ifdef LIT
  vLit=CUSTOM0.a;
#endif
#ifdef MOSSY
  vSheet=UV; vUp=VERTEX.y; vMo=CUSTOM0.a>.955?0.:CUSTOM0.a;
#ifdef MARKED
  vMark=CUSTOM0.a>.955?CUSTOM0.a:CUSTOM0.a>.015?.91:0.;
#endif
#elif defined(MARKED)
  vMark=CUSTOM0.a;
#endif
#ifdef BURNS
  vMo=CUSTOM0.a>.955?0.:CUSTOM0.a;
#endif
#if defined(LEAF) && defined(FADE) && !defined(SHADOWS)
  if(sway>.12){ vLf=1.; vec3 fp=q-uEye, ch=uHero+vec3(0.,1.35,0.)-uEye; if(dot(fp,fp)<90.){ float cl=length(ch), al=dot(fp,ch)/cl;
#ifdef THIN
    float keep=clamp((length(fp)-2.7)/1.9,0.,1.); keep=max(keep,smoothstep(cl-.9,cl-.25,al)*smoothstep(.5,1.1,length(fp)));
#else
    float keep=clamp((length(fp)-.8)/.9,0.,1.);
#endif
#ifndef SPRING
    /* an opening as large as he is, from the eye to just past him, so that no spray hides him */ vec3 hw=uHero+vec3(0.,1.05,0.)-uEye; float hl=length(hw), ha=dot(fp,hw)/hl; vec3 hd=fp-hw*(ha/hl); hd.y*=.80; keep=min(keep,max(clamp((length(hd)-.95)/.95,0.,1.),max(smoothstep(hl-.05,hl+.65,ha),1.-smoothstep(-.5,0.,ha))));
#endif
    /* one spray after another melts away, none at a blow */ vLf=2.-clamp((keep*1.16-fract(sin(dot(floor(VERTEX*1.7),vec3(12.99,78.23,37.71)))*43758.5))/.16,0.,1.); } }
#endif
#ifdef ROCK
  vFoot=vec4(0.,0.,0.,9.); { vec2 fu=(q.xz-NB.xy)/NB.zw; if(fu.x>0.&&fu.y>0.&&fu.x<1.&&fu.y<1.){ vec2 fh=hAt(q.xz); vFoot.w=q.y-fh.r; if(vFoot.w<.7){ Ground fg; vFoot.rgb=groundCol(q.xz,fh.r,fh.g,1.,fg); } } }
#endif
#ifdef GLOW
  { vec4 o=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(q,1.)), m=PROJECTION_MATRIX*(VIEW_MATRIX*(MODEL_MATRIX*vec4(0.,.35,0.,1.))); vec2 asp=vec2(VIEWPORT_SIZE.x/VIEWPORT_SIZE.y,1.), e=(PROJECTION_MATRIX*(VIEW_MATRIX*vec4(vWN,0.))).xy*asp/abs(PROJECTION_MATRIX[1][1]), r=(o.xy/o.w-m.xy/m.w)*asp;
    e=e/max(length(e),.25)+.55*r/max(length(r),.02); e/=max(length(e),.2); o.xy+=e/asp*(GLOW*2./1440.)*o.w; /* a hair nearer than the thing, or its own face hides the mark */ o.z+=(GLOW<.5?.00020:GLOW_Z)*o.w; POSITION=o; }
#endif
}
void fragment(){
#ifdef CUT
  if(cutOff()) discard;
#endif
#ifdef GLOW
  ALBEDO=vec3(1.,.70,.25); ALPHA=GLOW_A*glow*(uCvK.x>0.?1.:mix(1.,.50,uNight)); /* as faint against the dark as it is by day */
#elif defined(SHADOWS)
#ifdef PLAIN
  if(vPl.x>=0.&&texture(plain,vPl).a<.45) discard;
#endif
#ifdef BURNS
  /* the middle of what the house itself leaves out (f>.78 under MOSSY), without its ragged edge */ if(vMo>.01&&burnAt.w>.5){ vec2 bu=(vW.xz-burnAt.xy)*burnAt.z; if(min(bu.x,bu.y)>0.&&max(bu.x,bu.y)<1.&&textureLod(burnt,bu,0.).r>.70) discard; }
#endif
  ALBEDO=vec3(0.);
#else
#ifndef MULTI
  /* what the one leaves out the other fills: the same pattern for both */ if(!IN_SHADOW_PASS&&(vMelt.x>0.||vMelt.y<1.)){ float mt=fract(52.9829189*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715)))); if(mt<vMelt.x||mt>=vMelt.y) discard; }
#endif
#ifdef NEEDLE
  /* the needles of a spruce twig cut out of its card: thirteen a side, slanting forward, no two as long, in tufts; further off they close, and the tufts and the point are left.
     nA is how much of the pixel they fill: the edges are smoothed as all others are (alpha_to_coverage), or they would twinkle as he walks past */
  float nA=1., nx=abs(vNd.y*2.-1.), ns=vNd.x*13.-nx*2.6, nw=fwidth(vNd.y)*2.+.0001, nf=fwidth(vNd.x)*13.+nw*2.6; if(vNd.x>.004){ float sd=step(.5,vNd.y), h=fract(sin(floor(ns)*12.99+sd*78.23+floor(vC.g*900.)*3.7)*43758.5), tu=abs(fract(vNd.x*3.6-nx*1.3+sd*.45)-.5)*2.;
    float e=max((1.-.60*tu*tu)*mix(.72+.28*h,.74,smoothstep(.5,1.2,nf))*min(1.,(1.05-vNd.x)*2.1),.05);
    nA=min((e-nx)/min(nw,.4)+.5,max(mix((max(.66*(1.-.72*nx/e),0.)-abs(fract(ns)-.5)*2.)/(nf*2.)+.5,1.,smoothstep(.25,.8,nf)),(.055-nx)/nw+.5)); if(nA<.05) discard; nA=min(nA,1.); }
#endif
#ifdef FADE
  if(vLf>.5){ if(vLf>1.01&&fract(52.9829189*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))))<vLf-1.) discard; } else { vec3 fp=vW-uEye, ch=uHero+vec3(0.,1.35,0.)-uEye; if(dot(fp,fp)<90.){ float cl=length(ch), al=dot(fp,ch)/cl;
#ifdef THIN
    float keep=clamp((length(fp)-3.0)/.9,0.,1.); keep=max(keep,smoothstep(cl-.9,cl-.25,al)*smoothstep(.5,1.1,length(fp)));
#elif defined(STAYS)
    float keep=1.; /* it goes only where it hides him */
#else
#ifdef ROCK
    float keep=clamp((length(fp)-1.1)/1.5,0.,1.);
#else
    float keep=clamp((length(fp)-.42)/.55,0.,1.);     // no more than this: indoors the eye stands by a wall, and a wider hole showed the meadow through it
#endif
#endif
#ifdef SLIM
    /* nothing is behind a post but more of the street, and one face of it left standing is worse than none: all sides go, from 2.3 m on, between his knees and the eaves (not the floor, nor the roof over him) */
    float sl=smoothstep(.20,.60,vW.y-uHero.y)*(1.-smoothstep(2.75,3.10,vW.y-uHero.y)); keep=min(keep,mix(1.,clamp((length(fp)-1.2)/1.1,0.,1.),sl));
#endif
    float hid=0.;     // what hides him goes; but a face hides him only if he stands behind it: a wall that runs beside them both stood open to the street
#ifndef LEAF
    { vec3 no=normalize(vWN); hid=smoothstep(.10,.28,dot(no.xz,uHero.xz-vW.xz)/max(length(no.xz),.25))*(1.-smoothstep(.90,.96,no.y)*smoothstep(.25,.45,vW.y-uHero.y)); }     // level only: a log is round, and its upper side had a hole in it over his head. What lies level over his feet hides him from an eye above it: the tops of a wall's stones hung there when the wall was gone
#endif
#ifdef SLIM
    hid*=1.-sl;
#endif
    hid*=1.-uShow.w;     // while he holds a fish up nothing is left of it, not even a face beside the line
    if(al>0.&&al<cl-.35) keep=min(keep,max(hid,clamp((length(fp-ch*(al/cl))-.48)/.60,0.,1.)+.10*(1.-uShow.w))); float dt=fract(52.9829189*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715)))); if(dt>keep) discard; } }
#endif
#ifdef CROWN
  /* the lumps a far crown is made of, light and dark as leaves are; what is finer than a point of the picture evens itself out in the noise's smaller sheets. One look into the noise and nothing cut away: with two and with chinks it cost the card 0.7 ms wherever trees stand */
  float lf=vCrown>.5?texture(uN,vec2(vW.x+vW.z,vW.y*1.15+vW.x*.3)*.190).b:.5;
#endif
#ifdef MULTI
  if(vBare>.01){ float tw=texture(uN,vec2(vW.x+vW.z,vW.y*.55)*.37).r*.55+texture(uN,vec2(vW.x-vW.z,vW.y*.6)*1.3).r*.45; if(tw<vBare*.6) discard; }
#endif
  vec3 c=vC, wn=normalize(vWN);
#ifdef PLAIN
  if(vPl.x>=0.){ vec4 pl=texture(plain,vPl); if(pl.a<.45) discard; c*=turned(pl.rgb,vPlAt); }
#endif
  /* no moss in the north's cave: the great stones there are bare (home water's has an oak in it) */ if(uFellT>-.5&&vW.x<4000.) c=mix(c,dot(c,vec3(.33,.45,.22))*vec3(1.20,.98,.84),smoothstep(-.01,.03,c.g-c.r*.94)*smoothstep(.02,.07,min(c.r,c.g)-c.b));
#ifdef CROWN
  c*=mix(1.,.40+1.15*lf,step(.5,vCrown));
#endif
#ifdef MOSSY
  { vec2 dx=dFdx(vSheet), dy=dFdy(vSheet); if(vSheet.x>1.5){ float l=floor(vSheet.x*.5); c*=pow(textureGrad(sheets,vec3(vSheet.x-l*2.,vSheet.y,l-1.),dx,dy).rgb*2.,vec3(2.2)); } }
  if(vMo>.01){ float n1=texture(uN,vW.xz*.052+vW.y*.021).r, n2=texture(uN,vec2(vW.x+vW.y*.7,vW.z-vW.y*.7)*.23).g, n3=texture(uN,vec2(vW.x-vW.y*.6,vW.z+vW.y*.6)*1.7).r; c*=1.+(n1*.65+n2*.35-.5)*.24; c*=mix(vec3(1.01,1.,.985),vec3(.985,1.,1.02),smoothstep(.36,.64,n2));
    /* most at the ridge and towards the north, in clumps with ragged edges */ float mo=smoothstep(.64,.70,vMo*.62+.12*smoothstep(.10,.55,-normalize(vWN).z)+(n1-.5)*.40+(n2-.5)*.45+(n3-.5)*1.05); c=mix(c,dot(c,vec3(.35,.5,.15))*vec3(.92,1.02,.42),mo*.42); }
  if(burnAt.w>.5){ vec2 bu=(vW.xz-burnAt.xy)*burnAt.z; if(min(bu.x,bu.y)>0.&&max(bu.x,bu.y)<1.){ float b=textureLod(burnt,bu,0.).r; if(b>.004){
    float bn=textureLod(uN,vec2(vW.x+vW.y*.6,vW.z-vW.y*.6)*.31,0.).r*.6+textureLod(uN,vec2(vW.x-vW.y*.7,vW.z+vW.y*.7)*1.3,0.).g*.4, f=b*1.12+(bn-.5)*.8*smoothstep(0.,.25,b);
    /* the straw is gone, what carried it stands there black, and the walls are black under the eaves */ if(vMo>.01&&f>.78) discard;
    c=mix(c,vec3(.016,.013,.011),smoothstep(.06,.42,f)*(vMo>.01?.97:.92*smoothstep(1.7,3.3,vUp+bn-.5))); } } }
#endif
#ifndef LEAF
  if(!FRONT_FACING) wn=-wn;
#endif
#ifdef SHIP
  /* the wood's own lines along her, that go with her as she sails */ { vec3 g=vInk>2.5&&vInk<3.5?vOwn.zxy:abs(vLie.z)>.75?vec3(vOwn.z,vOwn.y,vOwn.x):vOwn; float d=-VERTEX.z, g1=texture(uN,vec2(g.z*.16,g.y*3.1+g.x*2.3)).r, g2=texture(uN,vec2(g.z*.55,g.y*8.7+g.x*7.1)).b; c*=1.+(g1-.5)*.62+(g2-.5)*.42*(1.-smoothstep(6.,26.,d)); if(vInk>.5&&vInk<2.5) c=mix(c,vec3(.150,.105,.066)*(.8+.5*g1),smoothstep(.60,.80,g2*.55+g1*.45)*.32); }
#elif defined(GRAIN)
  { float q=texture(uN,vec2(vW.x+vW.z*.6,vW.y*1.3+vW.z*.3)*.21).r*.6+texture(uN,vec2(vW.z-vW.x*.4,vW.y*.5)*.9).r*.4; c*=1.+(q-.5)*GRAIN; }
#endif
#ifdef CRAG
  /* the rock under a castle, near and far alike: laid down in beds of uneven thickness, each bed parted here and there, one block paler than the next; what looks up is bleached by the sun, and turf lies where earth could stay */
  { float far=-VERTEX.z, w1=texture(uN,vW.xz*.019).r-.5, w2=texture(uN,vW.xz*.083+vW.y*.05).b-.5, h=vW.y+w1*2.6+w2*.7+dot(vW.xz,vec2(.045,-.028)), b=h*.86+(texture(uN,vec2(h*.071,.37)).r-.5)*2.4, bi=floor(b), bf=b-bi, bw=max(fwidth(b),.0001);
    float l=(abs(wn.x)>abs(wn.z)?vW.z:vW.x)+w2*.9, h1=fract(sin(bi*12.9898)*43758.5), a=l*(.34+.30*h1)+h1*9.+w1*2., ai=floor(a), af=a-ai, aw=max(fwidth(a),.0001), h2=fract(sin(bi*78.233+ai*37.719)*43758.5), h3=fract(h2*91.7), up=smoothstep(.45,.80,wn.y), side=1.-up;
    float n1=texture(uN,vec2(l*.23,vW.y*.61)+bi*.17).r, n2=texture(uN,(vW.xz+vW.yx)*.9).b, come=smoothstep(.36,.56,texture(uN,vec2(l*.043,bi*.31)).r+.12*h2);
    c*=mix(1.,.80+.36*h2,.9*side); c=mix(c,c*vec3(1.09,1.,.84),h3*side*.8); c*=1.+(n1-.5)*.34*side;          // each block its own
    float jl=smoothstep(.055+bw*.7,.0,bf)*min(1.,.07/bw)*side, lip=smoothstep(.17+bw,.05,bf)*(1.-jl)*side, un=smoothstep(.70,1.,bf)*side;          // a bed's foot is dark, the edge over it worn light, and it shades the next below
    float vl=smoothstep(.035+aw*.7,.0,min(af,1.-af))*min(1.,.045/aw)*side*come;
    c*=1.-.52*jl*(.45+.55*come); c*=1.+.16*lip-.13*un; c*=1.-.46*vl;
    vec3 pale=vec3(.60,.565,.475)*(.86+.30*n2)*(.90+.18*h2); c=mix(c,pale,up*.80);
    float tn=texture(uN,vW.xz*.061).r*.62+n2*.24+texture(uN,vW.xz*.31).r*.24, tu=smoothstep(.70,.86,wn.y)*smoothstep(.515,.555,tn); vec3 tc=mix(vec3(.155,.215,.055),vec3(.370,.375,.130),smoothstep(.34,.66,n2*.55+texture(uN,vW.xz*1.7).r*.45)); c=mix(c,tc,tu); c*=1.-.22*smoothstep(.485,.52,tn)*(1.-smoothstep(.53,.56,tn))*smoothstep(.70,.86,wn.y);          // and a little shade along the turf's edge
#ifdef ROCK
    if(far<60.){ vec3 le=vec3(0.); stoneLay(c,le,vW,wn,.56,.55*(1.-tu),true); float ft=1.-smoothstep(.02,.34,vFoot.w); ft*=1.-.75*smoothstep(.40,.80,wn.y); c=mix(c,vFoot.rgb*.80,ft*.82); wn=normalize(wn+le*.60*(1.-smoothstep(28.,60.,far))); }
#endif
  }
#elif defined(ROCK)
  if(-VERTEX.z<60.){ vec3 le=vec3(0.); float nq=texture(uN,vW.xz*.31+vW.y*.17).r, n2=texture(uN,(vW.xz+vW.yx)*1.3).b; c=c*1.08+vec3(.030,.032,.038)*(1.-smoothstep(.0,.16,c.g)); stoneLay(c,le,vW,wn,.56,1.,true);
    float mo=smoothstep(.62,.74,wn.y+(nq-.5)*.75+(n2-.5)*.22)*smoothstep(.30,.60,vW.y+nq*.4); vec3 mc=mix(vec3(.110,.165,.045),vec3(.235,.300,.085),smoothstep(.36,.64,n2*.6+nq*.4)); mc*=.86+.28*step(.5,texture(uN,vW.xz*3.7+vW.y).b); c=mix(c,mc,mo*.88); le*=1.-mo*.7;
    float ft=1.-smoothstep(.02,.15+.34*nq,vFoot.w); ft*=1.-.75*smoothstep(.40,.80,wn.y); c=mix(c,vFoot.rgb*.80,ft*.82); wn=normalize(wn+le*.60*(1.-smoothstep(28.,60.,-VERTEX.z))); }
#endif
#ifdef LEAF
#ifdef SPRING
  vec3 wood=c;
#endif
#ifdef LADEN
  /* its snow is modelled, pads on the boughs: the needles under them stay dark */ float op=weatherOn(c,vW,wn,.13,.16), sh=.12;
#else
  float op=weatherOn(c,vW,wn,.13,.90), sh=.12;
#endif
#ifdef SPRING
  c=mix(c,wood,vTw);
#endif
#else
#ifdef LIT
  float out_=1.-smoothstep(.006,.018,vLit)*step(vLit,.06), op=weatherOn(c,vW,wn,.30*out_,.90*out_), sh=out_;
#else
#ifdef MARKED
  float dry=step(.955,vMark), op=weatherOn(c,vW,wn,.30*(1.-dry),.90*dryAt(vW.xz)*(1.-dry)), sh=1.-dry;
#else
  float op=weatherOn(c,vW,wn,.30,.90*dryAt(vW.xz)), sh=1.;
#endif
#endif
#endif
  vec3 cs=c;
#ifdef MARKED
  /* thatch is the palest thing of a house and faces the sky: by night it turned a cold white-grey, lighter than all round it (byNight takes the colour out). It keeps its warmth and is a shade darker, but not where snow lies */
  { float th=uNight*step(.89,vMark)*step(vMark,.93)*(1.-uWx.y); cs*=mix(vec3(1.),vec3(.70,.38,.08),th); vMoon=mix(vec3(1.),vec3(.88,.70,.50),th); }
#endif
  NORMAL=normalize((VIEW_MATRIX*vec4(wn,0.)).xyz); ALBEDO=c; ROUGHNESS=INK; EMISSION=onBoard(roofed(skyAt(cs,vW,wn),roomAt(vW,wn).x),c,NORMAL,CAMERA_VISIBLE_LAYERS); if(op>0.) EMISSION+=wetShine(VIEW,NORMAL,wn.y,sh*op); FOG=fogAt(vW,CAMERA_POSITION_WORLD);
#ifdef MARKED
  ALBEDO*=vMoon;
  /* the smith's coals (vMark .949): they breathe slowly, each patch in its own time; by day a little, of an evening much more. How hot, their colour says */
  if(abs(vMark-.949)<.005){ float he=smoothstep(.10,.62,c.r-c.b), wa=texture(uN,vW.xz*.9).r*6.3, br=.70+.22*sin(uTime*.83+wa*2.)+.08*sin(uTime*2.9+wa*5.); EMISSION=mix(EMISSION,mix(vec3(.36,.035,.006),vec3(1.55,.62,.13),he*br),.35+.65*max(he,uNight))*mix(.72,1.18,uNight); ALBEDO*=.35; }
#endif
#ifdef LIT
  /* thick and thin in the skin, the fire behind it never quite still; by full day only a little warmer than it is, in dusk and night the brightest thing there is */
  if(vLit>.12){ float th=texture(uN,vec2(vW.x+vW.z,vW.y)*.83).r*.6+texture(uN,vec2(vW.x-vW.z,vW.y)*2.3).g*.4, own=dot(floor(vW*.5),vec3(3.1,1.7,2.3)), be=.93+.07*sin(uTime*5.3+own)*sin(uTime*3.1+own*1.7), li=min(vLit*1.4,1.); EMISSION=mix(EMISSION,vC*vec3(1.30,.86,.55)*(.60+.80*th)*be*mix(.70,1.45,max(uNight,uWinter*.6)),li); ALBEDO*=1.-.85*li; }
#endif
#ifdef NEEDLE
  /* the engine makes its own edge of ALPHA, (ALPHA-.5)/max(its change over a pixel, .0001)+.5: so small a number gives back nA itself */ ALPHA=.5+(nA-.5)*.0001; ALPHA_SCISSOR_THRESHOLD=.4; ALPHA_ANTIALIASING_EDGE=.1; ALPHA_TEXTURE_COORDINATE=vec2(0.);
#endif
#endif
}
#if !defined(SHADOWS) && !defined(GLOW)
void light(){ if(!LIGHT_IS_DIRECTIONAL){ DIFFUSE_LIGHT+=lampAt(LIGHT_COLOR,ATTENUATION,dot(NORMAL,LIGHT),SPECULAR_AMOUNT,vW,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz)
#ifdef MARKED
    /vMoon      /* a fire's light finds all of it */
#endif
    ; }
  else { vec3 so, s=sunIn(vW,ATTENUATION,so)/PI; DIFFUSE_LIGHT+=s*toon(dot(NORMAL,LIGHT))+so/PI;
#ifdef LEAF
#ifdef LADEN
  if(vC.g>vC.r*1.12)
#endif
  { /* the sun behind a leaf shines through it */ float bk=max(dot(-VIEW,LIGHT),0.); DIFFUSE_LIGHT+=s*vec3(1.15,1.12,.42)*(.10+.75*bk*bk*bk); }
#endif
  } }
#endif
