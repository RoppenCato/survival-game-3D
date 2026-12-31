shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
/* A fish seen through the water's face, whatever the light: a dark back, soft at its edges, and behind one that swims near the face of the water two low arms of a wake (src/shoals.gd). The body itself swims under it (fish.gdshaderinc);
   this is what tells which way its head points when the sky lies on the water, at dusk and by night. The card is one long from the nose at .55 to the tail at -.05, the wake goes on behind.
   INSTANCE_CUSTOM: how dark, how deep the water is (under nought: a lake, which stands still), how far off the shore, how much wake. COLOR: where in the tail's beat, how slim, how far the body is bent aside, how soft its edge.
   How dark: -1 the wake alone, of the one on the line, stronger, with the water it pushes before its nose; 2 and more its pale flank as it turns, so much as it is over 2 */
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/waves.gdshaderinc"
varying vec2 vQ; varying vec4 vK; varying vec4 vC; varying vec3 vW;
void vertex(){ vQ=VERTEX.xz; vK=INSTANCE_CUSTOM; vC=COLOR; vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; w.y+=level(w.xz,INSTANCE_CUSTOM.g,INSTANCE_CUSTOM.g<0.?99.:INSTANCE_CUSTOM.b,uTime)+(INSTANCE_CUSTOM.r<-.5?.05:INSTANCE_CUSTOM.r>1.5?.03:.018); vW=w; POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.)); }
void fragment(){ float u=(.55-vQ.y)/.60, t=clamp(u,0.,1.), nz1=texture(uN,vW.xz*.55+uTime*.02).r-.5, x=vQ.x+nz1*.020*vC.a;
  float mid=sin(vC.r*6.28318-t*4.2)*(.012+.055*t*t)+(vC.b-.5)*1.1*(t-.35)*(t-.35), slim=mix(.030,.115,vC.g);
  /* the body, broadest a third of the way back, thin at the root of the tail, and the tail itself */
  float w=slim*pow(max(sin(PI*pow(t,.62)),0.),.80)*step(0.,u)*step(u,1.)+.050*smoothstep(.84,1.,t)*(1.-smoothstep(1.,1.04,u))*mix(.6,1.,vC.g), e=mix(.012,.050,vC.a), d=abs(x-mid)-w;
  bool led=vK.r<-.5; float pale=max(0.,vK.r-2.), body=(1.-smoothstep(-e,e,d))*smoothstep(-.02,.05,u)*(1.-smoothstep(.98,1.06,u))*(led||vK.r>1.5?0.:vK.r), side=pale*(1.-smoothstep(-.5*w,.1*w+e,d))*smoothstep(.02,.18,u)*(1.-smoothstep(.70,.95,u))*mix(.7,1.,smoothstep(-.1,.1,nz1));
  /* the arms of the wake, broken by the water's own small waves */
  float s=.58-vQ.y, arm=abs(vQ.x)-(.025+s*.42), br=mix(.25,1.,smoothstep(-.10,.14,texture(uN,vW.xz*.31-uTime*.015).r-.5)), fade=vK.a*smoothstep(0.,.10,s)*(1.-smoothstep(.55,1.45,s))*br;
  if(led){ float q=texture(uN,vW.xz*.9-uTime*.05).r-.5; arm+=q*(.03+.16*s); fade=vK.a*1.6*smoothstep(0.,.05,s)*(1.-smoothstep(.45,1.5,s))*mix(.30,1.,smoothstep(-.16,.10,q+.25*(br-.6))); } float hi=exp(-pow(arm/((.022+.030*s)*(led?1.2:1.)),2.))*fade, lo=exp(-pow((arm+.045+.05*s)/(.030+.035*s),2.))*fade; float churn=vK.a*vK.a*.35*exp(-pow((vQ.x-mid)/.05,2.))*smoothstep(.55,.75,s)*(1.-smoothstep(.8,1.3,s))*br; hi+=churn; if(led){ vec2 b=vec2(vQ.x*1.15,vQ.y-.50); hi+=vK.a*1.3*exp(-pow((length(b)-.075)/.028,2.))*smoothstep(-.02,.03,b.y); }
  vec3 lum=mix(vec3(1.),vec3(.16,.19,.27),uNight); vec3 dark=vec3(.010,.052,.060)*lum; float a=body*.80, b=hi*.55, c=lo*(led?.62:.30), f=side*.92; float k=a+b+c+f; if(k<.010) discard;
  float edge=min(min(1.-abs(vQ.x),1.-abs(vQ.y)),1.); vec4 fg=fogAt(vW,CAMERA_POSITION_WORLD);
  ALBEDO=mix((dark*a+uHor*mix(1.05,.95,uNight)*b+vec3(.02,.12,.15)*lum*c+uHor*mix(vec3(1.30,1.34,1.22),vec3(1.05),uNight)*f)/k,fg.rgb,fg.a*.8); ALPHA=min(k,.88)*smoothstep(0.,.08,edge); }
