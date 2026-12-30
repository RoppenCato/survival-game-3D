shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_always, shadows_disabled;
/* a lake or a river: still water, brown-green and clear at the edge, the sky and the trees in it. UV: which way it runs and how fast, UV2: how deep it is, how much of it is left where it ends.
   vR (land.gd, _river): how long the water has been on its way to here (seconds), how far from the middle it is, how steep it falls, and where from bank to bank (-1 to 1). What drifts on a river is drawn in that measure:
   moved by the clock along the first of them it follows every bend, is drawn out where the river hurries, and never shears, however long the game has gone on (moved over the ground by its speed it did) */
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/water.gdshaderinc"
varying vec3 vW; varying vec4 vR;
void vertex(){ vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vR=CUSTOM0; }
void fragment(){ vec2 p=vW.xz, f=UV; float t=uTime, run=length(f), still=mix(.16,1.,smoothstep(.05,.4,run)); /* standing water lies still: a breath of wind on it, no waves (Robin, 2026-12-28) */ vec3 eye=CAMERA_POSITION_WORLD, V=eye-vW; float dist=length(V), px=length(fwidth(p)); V/=dist;
  float w1=nz(p*.05+t*.006), w2=nz(p*.23+t*.004), w3=nz(p.yx*.61+t*.01), rr=ringsOf(p,t,dist), lost; vec2 rp=ripples(p*1.6,t*.7,px,still*(.10+.10*gustAt(p))*clamp(length(uWind),.4,2.)+min(run,1.2)*.05,lost), dn=vec2((w2-.5)*.05,(w3-.5)*.05)*still; float foam=0.;
  if(run>.02){ float q=smoothstep(.10,.55,run), rough=smoothstep(.02,.10,vR.z)*q, far=1.-smoothstep(30.,110.,dist); vec2 e=f/run, s=vec2(-e.y,e.x), wd=vec2(nz(p*.071),nz(p.yx*.083+.4))-.5;
    vec2 c=vec2(vR.y+wd.x*2.2,(vR.x-t)*1.05+wd.y*1.6); /* across, along: a metre the one way as the other where it runs a metre a second */
    float s1=nz(c*vec2(.31,.060)), s2=nz(c*vec2(.74,.17)+.37), s3=nz(c*vec2(1.5,.52)+.61), s4=nz(c*vec2(.52,.31)+.13);
    dn+=(s*((s2-.5)*.26+(s3-.5)*.20)+e*((s1-.5)*.16+(s3-.5)*.30*(.4+rough)))*q*min(run,1.4);
    /* threads of foam on it, along the stream; and broken water where it falls over stones */
    float th=smoothstep(.88,.985,1.-abs(s1-.5)*3.4)*smoothstep(.46,.66,s2)*(.35+.65*smoothstep(.35,1.1,run)), lc=smoothstep(.60-.14*rough,.92-.14*rough,s4*.62+s3*.38)*rough;
    if(lc>.01) lc=mix(lc*.7,lace(c*vec2(2.1,1.7),min(.80,lc*1.05),px),far)*(.35+.65*nz(c*vec2(3.7,2.3)+.21)); foam=clamp(max(th*.42*q,lc*.74),0.,1.)*mix(.6,1.,far); foam*=smoothstep(.0,.05,UV2.x); }
  vec3 n=normalize(vec3(-rp.x+dn.x,1.,-rp.y+dn.y+rr*.10));
  mat4 ip=INV_PROJECTION_MATRIX; vec2 uv=SCREEN_UV, du=(VIEW_MATRIX*vec4(n.x,0.,n.z,0.)).xy*vec2(VIEWPORT_SIZE.y/VIEWPORT_SIZE.x,1.)*.14*clamp(UV2.x,0.,1.)/max(1.,dist*.22); float rd=textureLod(uDep,uv+du,0.).r; if(far_z(rd,ip)<-VERTEX.z){ du=vec2(0.); rd=textureLod(uDep,uv,0.).r; } vec4 bv=ip*vec4((uv+du)*2.-1.,rd,1.); vec3 bed=(INV_VIEW_MATRIX*vec4(bv.xyz/bv.w,1.)).xyz; float dpt=rd<1e-6?6.:clamp(vW.y-bed.y,0.,20.), nv=max(dot(n,V),0.);
  float dpe=deepOf(p,V,vW.y,vW.y-bedH(p),dpt,bed,rd<1e-6); vec3 lum=mix(vec3(1.),vec3(.10,.125,.19),uNight)*mix(vec3(1.),uSunC,.35), col=mix(vec3(.175,.300,.190),vec3(.035,.125,.120),smoothstep(.15,1.6,dpe+(w1-.5)*.3))*lum*(1.-.5*uSeaK.x); float P=dpe*(1.+.7*(1.-nv)), k=exp(-P*.95);
  { vec3 c=textureLod(uScr,uv+du,0.).rgb*mix(vec3(1.),vec3(.78,.80,.74),smoothstep(0.,.10,dpt)); float ne=netOf(bed.xz+n.xz*dpt*.3,t)*smoothstep(.03,.35,dpt)*exp(-dpt*.6)*(1.-smoothstep(30.,70.,dist)); c+=c*uSunC*ne*clamp(dot(uSunI,vec3(.33)),0.,1.2)*.7; col=mix(col,c*exp(-P*vec3(.45,.22,.60)),k); }
  float soft=sqrt(lost), fr=.02+.98*pow(1.-sqrt(min(1.,nv*nv+lost*1.7)),5.); vec3 r=reflect(-V,n); r.y=abs(r.y)+soft*.5; vec3 sky=skyIn(normalize(r),soft); vec3 nr=normalize(vec3(n.x*.55,1.,n.z*.55)); vec4 sh=shoreIn(vW,normalize(reflect(-V,nr)),VIEW_MATRIX,PROJECTION_MATRIX,ip); sky=mix(sky,sh.rgb*.95,sh.a); col=mix(col,sky,clamp(fr*1.15+.03,0.,.88)*smoothstep(0.,.08,dpt)); col+=uHor*(rr*.08+uWx.w*.012);
  col+=uSunC*glitter(V,n,p,t,dist,lost)*uGlint*(1.-uNight*.5)*.8;
  float rim=(1.-smoothstep(.01,.05,dpt+(w3-.5)*.03))*.22; col=mix(col,vec3(.90,.94,.90)*lum,max(foam,rim)); col+=vec3(.070,.085,.115)*uFlash.z;
  float fg=(1.-exp(-uFogD*uFogD*dist*dist))*.94, mk=mistK(eye,vW); vec3 ac=airCol(-V,uFogC); col=mix(col,ac,fg); col=mix(col,ac*1.05+.015,mk); ALBEDO=col; ALPHA=smoothstep(-.005,.05,dpt)*mix(1.,UV2.y,step(.001,run)); }
