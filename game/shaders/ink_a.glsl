#[compute]
#version 450
/* half size: r, how closed in a spot is (a hollow is where what lies on both sides is nearer than a flat face would be); g, open sky round the sun */
layout(local_size_x=8,local_size_y=8,local_size_z=1) in; layout(set=0,binding=0) uniform sampler2D tD; layout(rgba16f,set=0,binding=1) uniform restrict writeonly image2D oA;
layout(push_constant,std430) uniform P { vec2 size; float near; float far; vec4 sun; float asp; float foc; vec2 pad; } p;
float iz(vec2 u){ return max(textureLod(tD,u,0.).r*(1./p.near-1./p.far)+1./p.far,1./p.far); }
void main(){ ivec2 at=ivec2(gl_GlobalInvocationID.xy); if(any(greaterThanEqual(at,ivec2(p.size)))) return; vec2 v=(vec2(at)+.5)/p.size; float z=iz(v), d=1./z, o=0.; if(d<90.){ float r=clamp(.55*p.foc*z,.0025,.13), an=fract(52.9829189*fract(dot(vec2(at),vec2(.06711056,.00583715))))*3.14159;
  for(int i=0;i<8;i++){ float a=an+float(i)*.7854, q=r*(.18+.82*fract(float(i)*.618+an*.31)); vec2 s=vec2(cos(a)/p.asp,sin(a))*q; float A=iz(v+s)-z, B=iz(v-s)-z, m=d*d; float wA=1.-smoothstep(.45,1.1,abs(A)*m), wB=1.-smoothstep(.45,1.1,abs(B)*m); o+=smoothstep(.012,.30,(A+B)*m)*wA*wB; } o=o/8.*(1.-smoothstep(45.,90.,d)); }
  vec2 e=(v-p.sun.xy)*vec2(p.asp,1.); float g=step(700.,d)*exp(-dot(e,e)*3.2)*p.sun.z; imageStore(oA,at,vec4(o,g,0.,1.)); }
