shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_back, skip_vertex_transform;
/* a skerry's bare rock (src/skerry.gd): grey and rosy gneiss in bands, cracked along and across, washed pale; black along the water where it is never dry, weed under that, yellow lichen and the birds' white on the top, a little green in the clefts */
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/frost.gdshaderinc"
#include "res://shaders/lays.gdshaderinc"
#include "res://shaders/waves.gdshaderinc"
varying vec3 vW; varying vec3 vNo; varying vec2 vK;
float nz(vec2 p){ return texture(uN,p).r; }
void vertex(){ vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vNo=NORMAL; vK=UV; VERTEX=(VIEW_MATRIX*vec4(vW,1.)).xyz; NORMAL=mat3(VIEW_MATRIX)*NORMAL; }
/* a drawn crack: how dark, for a sawtooth whose teeth are l metres apart */
float crack(float u,float l,float w,float px){ float d=abs(fract(u/l)-.5)*l; return (1.-smoothstep(w,w+max(px*1.2,.012),d))*clamp(w*2.2/max(px,.001),0.,1.); }
void fragment(){ vec3 n=normalize(vNo); vec2 p=vW.xz; float dd=-VERTEX.z, px=length(fwidth(vW)), y=vW.y;
  float a=nz(p*.031), b=nz(p*.083+.3), c=nz(p*.27+.7), d=nz(p*.71+.21), j=(b-.5)*.6+(c-.5)*.5+(d-.5)*.3;
  /* the bands of the gneiss run the way the rock lies */
  vec2 g=vec2(.985,.17), t=vec2(-g.y,g.x); float al=dot(p,t), ac=dot(p,g)+(a-.5)*5.+(b-.5)*1.2+y*.5;
  float bd=texture(uN,vec2(ac*.115,al*.006)).r, bf=texture(uN,vec2(ac*.62,al*.021+.4)).r;
  vec3 col=mix(vec3(.315,.300,.290),vec3(.470,.425,.385),smoothstep(.36,.64,bd*.7+c*.3)); col=mix(col,vec3(.455,.335,.285),smoothstep(.55,.68,nz(vec2(ac*.047+.6,al*.004)))*.65);
  col*=.86+.28*smoothstep(.35,.65,bf); /* a vein of quartz here and there */ col=mix(col,vec3(.74,.71,.66),smoothstep(.735,.755,texture(uN,vec2(ac*.21+.13,al*.0035)).r)*.8);
  col=mix(col,vec3(.60,.565,.51),smoothstep(.93,1.,n.y)*smoothstep(.5,1.6,y+j)*.42);
  vec3 lean=vec3(0.); if(dd<60.){ vec3 was=col; stoneLay(col,lean,vW,n,.42,1.-smoothstep(38.,60.,dd),false); col=mix(col,was,.35); }
  /* cracks along the bands and two ways across them */
  float w1=nz(p*.11+.5)*1.7, k1=crack(ac+w1,3.7,.022,px), k2=crack(al*.93+ac*.36+(b-.5)*2.6,5.3,.026,px), k3=crack(al*.71-ac*.70+(a-.5)*4.,8.9,.018,px), cr=max(max(k1*smoothstep(.42,.52,nz(p*.047+.9)),k2),k3*.8);
  float cl=smoothstep(.02,.10,vK.y);
  col*=1.-.72*cr*(1.-smoothstep(60.,130.,dd)); col*=1.-.30*cl;
  /* green in the clefts and the cracks, above the reach of the waves */ float hi=smoothstep(.75,1.15,y+j*.5);
  float gr=hi*max(smoothstep(.05,.13,vK.y+(c-.5)*.07),smoothstep(.0,.5,max(crack(ac+w1,3.7,.10,px)*smoothstep(.45,.55,nz(p*.047+.9)),crack(al*.93+ac*.36+(b-.5)*2.6,5.3,.12,px)))*smoothstep(.50,.60,d*.55+b*.45)); col=mix(col,mix(vec3(.130,.205,.060),vec3(.265,.330,.095),smoothstep(.4,.6,d)),gr*(1.-.6*uWinter));
  /* lichen: yellow where the birds sit, grey-green else, in rounds */ float l1=nz(p*.43+.11), l2=nz(p*1.31+.37), l3=l1*.55+l2*.45; col=mix(col,vec3(.50,.50,.40),smoothstep(.56,.60,l3*.72+nz(p*2.7+.5)*.28)*hi*.45); float ye=smoothstep(.575,.60,nz(p*.21+.61)*.38+nz(p*1.17+.83)*.30+nz(p*3.1+.17)*.32+smoothstep(1.0,2.0,y)*.030)*smoothstep(.55,.95,y+j*.4); col=mix(col,mix(vec3(.560,.345,.070),vec3(.640,.440,.120),smoothstep(.45,.6,nz(p*2.3))),ye*.72);
  /* the birds' white, run down from where they sit */ float wh=smoothstep(.60,.66,texture(uN,vec2(p.x*.55+p.y*.1,p.y*.55-y*.35)).r*.6+nz(p*.12+.2)*.4+smoothstep(1.1,2.1,y)*.05)*smoothstep(1.1,1.5,y+j*.3); col=mix(col,vec3(.83,.81,.75),wh*.8);
  /* the washed belt pale, the black belt by the water, weed under it */
  float e=y+j*.22; col=mix(col,vec3(.545,.515,.465),smoothstep(.30,.42,e)*(1.-smoothstep(.62,.95,e))*.42);
  float bl=1.-smoothstep(.20,.34,e+(l2-.5)*.10); col=mix(col,vec3(.072,.070,.066)*(.8+.5*c),bl*.90); float we=1.-smoothstep(-.10,.06,e+(d-.5)*.22); col=mix(col,mix(vec3(.115,.098,.030),vec3(.235,.185,.050),smoothstep(.4,.6,l2)),we*.92);
  float sh=0.; /* what the last wave wet is dark and shines */
  if(y<.6&&seaIce<.5){ float w0=surfW(p,0.,uTime), n0=floor(w0), u=w0-n0, was=.32*(max(surfE(p,n0-1.),surfE(p,n0-2.))-.27), top=.32*(surfE(p,n0)-.27), up=max(max(was,u>.28?top:0.),.13)+(d-.5)*.05; sh=1.-smoothstep(up,up+.06,y); col*=1.-.30*sh; }
  vec3 wn=normalize(n+lean*.42); float op=0.;
  if(uWx.x+uWx.y>.002) op=weatherOn(col,vW,wn,.30,.94*max(smoothstep(.25,.6,e),smoothstep(.3,.8,seaIce)*step(-.05,y)));
  NORMAL=normalize((VIEW_MATRIX*vec4(wn,0.)).xyz); ALBEDO=col; ROUGHNESS=.45; EMISSION=skyLight(col,wn); if(op>0.) EMISSION+=wetShine(VIEW,NORMAL,wn.y,op*.6); if(sh>0.){ float fw=pow(1.-clamp(dot(VIEW,NORMAL),0.,1.),3.); EMISSION+=uHor*(fw*.16+.012)*sh; } FOG=fogAt(vW,CAMERA_POSITION_WORLD); }
void light(){ if(!LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT+=lampAt(LIGHT_COLOR,ATTENUATION,dot(NORMAL,LIGHT),SPECULAR_AMOUNT,vW,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz); else { vec3 so, s=sunIn(vW,ATTENUATION,so); DIFFUSE_LIGHT+=s*toon(dot(NORMAL,LIGHT))/PI+so/PI; } }
