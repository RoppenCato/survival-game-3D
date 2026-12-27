/* Trees, plants, rocks, wood: vertex colours (CUSTOM0: sRGB, and how much it sways). LEAF, SWAY, FADE (thins out right before the eye), THIN, ROCK, GRAIN, INK (how much of the line it takes), SHADOWS (only throws a shadow) */
#include "res://shaders/common.gdshaderinc"
#ifdef ROCK
#include "res://shaders/land.gdshaderinc"
#include "res://shaders/lays.gdshaderinc"
varying vec4 vFoot;
#endif
#ifndef MULTI
instance uniform vec4 tint = vec4(1.);
#endif
varying vec3 vW; varying vec3 vC; varying vec3 vWN; varying flat float vLf;
void vertex(){ vec3 q=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; float sway=CUSTOM0.a;
#ifdef SWAY
  { float ph=uTime*1.5+q.x*.23+q.z*.19, g=.55+.45*sin(uTime*.37+q.x*.02), k=sway*SWAY*g; vec3 t=vec3((sin(ph)+.5*sin(ph*2.3+VERTEX.y*3.)+.6)*k*uWind.x,sin(ph*1.7+VERTEX.x*3.)*k*.35,(cos(ph*.8)+.4*sin(ph*2.9+VERTEX.x*4.))*k*uWind.y);
    /* leaves and fronds give way where he goes, and come back behind him */ vec3 hv=q-uHero; float hd=length(hv.xz), hk=(1.-smoothstep(.25,1.05,hd))*smoothstep(.04,.45,sway)*(1.-smoothstep(1.5,2.1,hv.y))*step(-.4,hv.y); mat3 im=mat3(MODEL_MATRIX); float hs=dot(im[1],im[1]); if(hk>.001){ vec2 hp=hv.xz/max(hd,.08)*hk*.42; t+=(vec3(hp.x,-.30*hk,hp.y)*im)/hs; } VERTEX+=t; q=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
#endif
  vW=q; vWN=normalize(MODEL_NORMAL_MATRIX*NORMAL); vC=lin(CUSTOM0.rgb);
#ifdef MULTI
  vC*=INSTANCE_CUSTOM.rgb;
#else
  vC*=tint.rgb;
#endif
  vLf=0.;
#if defined(LEAF) && defined(FADE) && !defined(SHADOWS)
  if(sway>.12){ vLf=1.; vec3 fp=q-uEye, ch=uHero+vec3(0.,1.35,0.)-uEye; if(dot(fp,fp)<90.){ float cl=length(ch), al=dot(fp,ch)/cl;
#ifdef THIN
    float keep=clamp((length(fp)-2.7)/1.9,0.,1.); keep=max(keep,smoothstep(cl-.9,cl-.25,al)*smoothstep(.5,1.1,length(fp)));
#else
    float keep=clamp((length(fp)-.8)/.9,0.,1.);
#endif
    if(al<cl-.35) keep=min(keep,clamp((length(fp-ch*(al/cl))-.62)/.75,0.,1.)); if(fract(sin(dot(floor(VERTEX*1.7),vec3(12.99,78.23,37.71)))*43758.5)>=keep) vLf=2.; } }
#endif
#ifdef ROCK
  vFoot=vec4(0.,0.,0.,9.); { vec2 fu=(q.xz-NB.xy)/NB.zw; if(fu.x>0.&&fu.y>0.&&fu.x<1.&&fu.y<1.){ vec2 fh=hAt(q.xz); vFoot.w=q.y-fh.r; if(vFoot.w<.7){ Ground fg; vFoot.rgb=groundCol(q.xz,fh.r,fh.g,1.,fg); } } }
#endif
}
void fragment(){
#ifdef SHADOWS
  ALBEDO=vec3(0.);
#else
#ifdef FADE
  if(vLf>.5){ if(vLf>1.5) discard; } else { vec3 fp=vW-uEye, ch=uHero+vec3(0.,1.35,0.)-uEye; if(dot(fp,fp)<90.){ float cl=length(ch), al=dot(fp,ch)/cl;
#ifdef THIN
    float keep=clamp((length(fp)-3.0)/.9,0.,1.); keep=max(keep,smoothstep(cl-.9,cl-.25,al)*smoothstep(.5,1.1,length(fp)));
#else
    float keep=clamp((length(fp)-1.1)/1.5,0.,1.);
#endif
    if(al<cl-.35) keep=min(keep,clamp((length(fp-ch*(al/cl))-.38)/.55,0.,1.)+.10); float dt=fract(52.9829189*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715)))); if(dt>keep) discard; } }
#endif
  vec3 c=vC, wn=normalize(vWN);
#ifndef LEAF
  if(!FRONT_FACING) wn=-wn;
#endif
#ifdef GRAIN
  { float q=texture(uN,vec2(vW.x+vW.z*.6,vW.y*1.3+vW.z*.3)*.21).r*.6+texture(uN,vec2(vW.z-vW.x*.4,vW.y*.5)*.9).r*.4; c*=1.+(q-.5)*GRAIN; }
#endif
#ifdef ROCK
  if(-VERTEX.z<60.){ vec3 le=vec3(0.); float nq=texture(uN,vW.xz*.31+vW.y*.17).r, n2=texture(uN,(vW.xz+vW.yx)*1.3).b; c=c*1.08+vec3(.030,.032,.038)*(1.-smoothstep(.0,.16,c.g)); stoneLay(c,le,vW,wn,.56,1.,true);
    float mo=smoothstep(.62,.74,wn.y+(nq-.5)*.75+(n2-.5)*.22)*smoothstep(.30,.60,vW.y+nq*.4); vec3 mc=mix(vec3(.110,.165,.045),vec3(.235,.300,.085),smoothstep(.36,.64,n2*.6+nq*.4)); mc*=.86+.28*step(.5,texture(uN,vW.xz*3.7+vW.y).b); c=mix(c,mc,mo*.88); le*=1.-mo*.7;
    float ft=1.-smoothstep(.02,.15+.34*nq,vFoot.w); ft*=1.-.75*smoothstep(.40,.80,wn.y); c=mix(c,vFoot.rgb*.80,ft*.82); wn=normalize(wn+le*.60*(1.-smoothstep(28.,60.,-VERTEX.z))); }
#endif
  NORMAL=normalize((VIEW_MATRIX*vec4(wn,0.)).xyz); ALBEDO=c; ROUGHNESS=INK; EMISSION=skyLight(c,wn); FOG=fogAt(vW,CAMERA_POSITION_WORLD);
#endif
}
#ifndef SHADOWS
void light(){ vec3 s=sunAt(vW.xz)*ATTENUATION/PI; DIFFUSE_LIGHT+=s*toon(dot(NORMAL,LIGHT));
#ifdef LEAF
  /* the sun behind a leaf shines through it */ float bk=max(dot(-VIEW,LIGHT),0.); DIFFUSE_LIGHT+=s*vec3(1.15,1.12,.42)*(.10+.75*bk*bk*bk);
#endif
}
#endif
