#[compute]
#version 450
/* quarter size: the sun's shafts, walked towards him */
layout(local_size_x=8,local_size_y=8,local_size_z=1) in; layout(set=0,binding=0) uniform sampler2D tA; layout(rgba16f,set=0,binding=1) uniform restrict writeonly image2D oR;
layout(push_constant,std430) uniform P { vec2 size; float near; float far; vec4 sun; float asp; float foc; vec2 pad; } p;
void main(){ ivec2 at=ivec2(gl_GlobalInvocationID.xy); if(any(greaterThanEqual(at,ivec2(p.size)))) return; float s=0., w=1., t=0.; if(p.sun.z>.001){ vec2 v=(vec2(at)+.5)/p.size, st=(p.sun.xy-v)*(.92/30.); float j=fract(52.9829189*fract(dot(vec2(at),vec2(.06711056,.00583715)))); vec2 q=v+st*j; for(int i=0;i<30;i++){ s+=textureLod(tA,q,0.).g*w; t+=w; w*=.965; q+=st; } s/=t; } imageStore(oR,at,vec4(s,0.,0.,1.)); }
