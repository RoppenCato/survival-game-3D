shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_always, shadows_disabled;
/* The lakes and the river: still water with the sky in it, clear at the edge. UV: which way it runs and how fast (metres a second); UV2.x: how deep it is */
#include "res://shaders/common.gdshaderinc"
varying vec3 vW; varying vec2 vF; varying float vD;
float nz(vec2 p){ return texture(uN,p).r; }
void vertex(){ vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; vF=UV; vD=UV2.x; }
void fragment(){ vec2 p=vW.xz; vec3 V=CAMERA_POSITION_WORLD-vW; float dist=length(V); V/=dist; float run=length(vF), dp=vD; vec2 a=p-vF*uTime; float w1=nz(p*.05+uTime*.006), w2=nz(a*.23), w3=nz(a.yx*.61+uTime*.01);
  vec3 col=mix(vec3(.235,.330,.215),vec3(.045,.120,.115),smoothstep(.05,1.3,dp+(w1-.5)*.3)); col*=.92+.2*step(.52,w1*.5+w2*.5);
  vec3 n=normalize(vec3((w2-.5)*(.22+run*.5),1.,(w3-.5)*(.20+run*.4))); float fr=pow(1.-max(dot(n,V),0.),3.2), L=mix(1.,.30,uNight); vec3 sun=mix(vec3(1.),uSunC,.35);
  col*=L*sun; col=mix(col,mix(uHor,uTop,.45)*mix(1.,.8,step(.55,w2)),clamp(fr*.85+.08,0.,.8));
  float sp=max(dot(reflect(-V,n),uSunD),0.); col+=uSunC*smoothstep(.988,.995,sp)*.7*(1.-uNight*.5)*(1.-uShade*cloudSh(p));
  float foam=run>.05?smoothstep(.60,.70,w3*.55+w2*.45+run*.05-dp*.12):0., rim=1.-smoothstep(.02,.09,dp+(w3-.5)*.05); foam=max(foam*.34,rim*.35); col=mix(col,vec3(.90,.94,.90)*L*sun,foam);
  float al=max(mix(.30,.96,smoothstep(0.,.8,dp)),max(fr*.7,foam)); vec4 fg=fogAt(vW,CAMERA_POSITION_WORLD); ALBEDO=mix(col,fg.rgb,fg.a); ALPHA=mix(al,1.,fg.a*.9); }
