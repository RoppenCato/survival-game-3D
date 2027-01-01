#[compute]
#version 450
/* the finished picture: soft shade where things meet, sun shafts, the ink where the depth breaks, a little warmth, paper grain */
layout(local_size_x=8,local_size_y=8,local_size_z=1) in; layout(rgba16f,set=0,binding=0) uniform restrict image2D tC; layout(set=0,binding=1) uniform sampler2D tD; layout(set=0,binding=2) uniform sampler2D tN; layout(set=0,binding=3) uniform sampler2D tA; layout(set=0,binding=4) uniform sampler2D tR; layout(set=0,binding=5) uniform sampler2D uN;
layout(push_constant,std430) uniform P { vec2 size; float near; float far; vec4 sun; float w; float night; float ink; float soft; vec4 ring; vec4 veil[3]; vec4 veiled; } p; /* sun: his colour, and w how thick the air is: the ink drowns in it with its thing */
float iz(vec2 u){ return max(textureLod(tD,u,0.).r*(1./p.near-1./p.far)+1./p.far,1./p.far); }
/* night: 0 to 1, and 2 more when he is under the ground, where the line stays as it is by day */
void main(){ float under=step(1.5,p.night), night=p.night-2.*under; ivec2 at=ivec2(gl_GlobalInvocationID.xy); if(any(greaterThanEqual(at,ivec2(p.size)))) return; vec2 v=(vec2(at)+.5)/p.size, px=1./p.size, pa=2.*px; vec4 was=imageLoad(tC,at); vec3 col=max(was.rgb,vec3(0.)); float z=iz(v), d=1./z, ca=texelFetch(tN,at,0).a; if(ca>.5) ca=1.-ca; /* the engine packs roughness in half the range */ ca=d>2000.?0.:clamp(ca*255./127.,0.,1.);
  float o=0., ow=0.; for(int j=-1;j<=1;j++) for(int i=-1;i<=1;i++){ vec2 q=v+vec2(float(i),float(j))*pa*1.4; float g=exp(-abs(iz(q)-z)*d*14.); o+=textureLod(tA,q,0.).r*g; ow+=g; } o/=ow; col*=mix(vec3(1.),vec3(.40,.38,.46),clamp(o*1.7,0.,1.)*p.soft*mix(.35,1.,ca));
  vec2 a=px*p.w, b=px*p.w*.75; float e=0.; e=max(e,2.*z-iz(v+vec2(a.x,0.))-iz(v-vec2(a.x,0.))); e=max(e,2.*z-iz(v+vec2(0.,a.y))-iz(v-vec2(0.,a.y))); e=max(e,2.*z-iz(v+b)-iz(v-b)); e=max(e,2.*z-iz(v+vec2(b.x,-b.y))-iz(v-vec2(b.x,-b.y)));
  float k=smoothstep(.018,.075,e/z)*ca*(1.-smoothstep(16.,95.,d))*exp(-max(d-6.,0.)*p.sun.w)*p.ink; if(p.ring.w>0.){ vec2 q=(v-p.ring.xy)*vec2(p.size.x/p.size.y,1.); k*=smoothstep(p.ring.w,p.ring.w*1.8,abs(length(q)-p.ring.z)); } /* none over the bright ring of a parry */
  k*=exp(-1.5*max(was.a-1.,0.)); /* nor through smoke, which has told the fourth channel how much it hides (smoke_veil.gdshader) */
  k*=1.-smoothstep(.85,1.15,col.r)*smoothstep(1.4,2.2,col.r/max(col.b,.02)); /* nor over a fire: it is see-through, and the lines are those of what stands behind it */
  for(int i=0;i<3;i++) if(p.veiled[i]>0.){ vec4 c=p.veil[i]; vec2 q=(v-c.xy)*vec2(p.size.x/p.size.y,1.); k*=1.-p.veiled[i]*(1.-smoothstep(.45,1.,length(q)/c.z))*smoothstep(c.w-.7,c.w+.1,d); } /* nor through a cloud of dust: a line drawn hard over it made it a flat white patch */
  col=mix(col,col*.16+mix(vec3(.012,.007,.005),vec3(.0022,.0030,.0062),night*(1.-under)),k*.86); /* by night the line is a dark blue, or the dark trees were drawn in brown */
  float ry=(textureLod(tR,v,0.).r+textureLod(tR,v+pa*vec2(2.,1.),0.).r+textureLod(tR,v+pa*vec2(-1.,2.),0.).r+textureLod(tR,v+pa*vec2(-2.,-1.),0.).r+textureLod(tR,v+pa*vec2(1.,-2.),0.).r)*.2*p.soft; col=col*(1.-ry*.35)+p.sun.rgb*ry*.62*smoothstep(1.5,16.,d);
  float lum=dot(col,vec3(.2126,.7152,.0722)); col=mix(vec3(lum),col,1.02); col=col/(1.+max(vec3(0.),col-.82)*.55);
  float g=textureLod(uN,vec2(at)/256.*1.7,0.).b-.5; col*=1.+g*mix(.055,.016,step(1500.,d)); vec2 q=v-.5; col*=1.-dot(q,q)*mix(.20,.45,night); imageStore(tC,at,vec4(col,1.)); }
