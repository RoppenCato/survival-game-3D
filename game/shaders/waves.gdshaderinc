/* the sea's height at a place and a moment: the same sum as src/waves.gd. swellAt also gives its slope */
float surfW(vec2 p,float q,float t){ return (max(q,0.)*.8976+t*1.3659+1.3*sin(.061*p.x+.047*p.y)+.9*sin(-.083*p.x+.071*p.y+1.7))/6.28318; }
float surfU(vec2 p,float q,float t){ return fract(surfW(p,q,t)); }
/* no wave runs up as the one before it, and none equally far along the beach: n is which one it is */
float surfE(vec2 p,float n){ return .74+.17*sin(p.x*.05-p.y*.04+n*2.4)+.10*sin(p.x*-.31+p.y*.37+n*4.1)+.055*sin(p.x*.83+p.y*.71+n*1.3)+.035*sin(p.x*1.9-p.y*1.6+n*3.3); }
float surfF(float u){ float s=u<.28?smoothstep(0.,.28,u):1.-smoothstep(.28,1.,u); return s*sqrt(max(s,0.)); } /* rounded to just under nought its root was no number, and a hole of six sides stood open in the sea for a moment */
float surf(vec2 p,float q,float t){ float A=q<4.?mix(.32,.20,smoothstep(0.,4.,q)):.20*(1.-smoothstep(4.,17.,q)), w=surfW(p,q,t), n=floor(w); return A*(surfE(p,n)*surfF(w-n)-.27)-max(0.,-q-3.)*.2; }
/* way (x, z) times its number of waves, how fast, how high (metres), where it begins. A crest is sharper than a hollow: SH */
const float SH=.24; const vec4 SWA[4]={vec4(.34742,.12566,1.90404,.150),vec4(.46076,-.38297,2.42280,.085),vec4(.29920,.94746,3.12784,.040),vec4(1.59496,-.16111,3.97538,.020)}; const float SWB[4]={0.,1.3,4.1,2.2};
/* the great ones come in sets */
float setsAt(vec2 p,float t){ return 1.+.32*sin(p.x*.0171+p.y*.0093-t*.118)+.18*sin(p.x*-.0067+p.y*.0231-t*.071+2.1); }
vec3 swellAt(vec2 p,float d,float q,float t){ float k=uSea*smoothstep(.15,3.2,d)*(1.+.9*smoothstep(25.,110.,q)); if(k<.001) return vec3(0.); k*=setsAt(p,t); vec3 r=vec3(0.); for(int i=0;i<4;i++){ vec4 w=SWA[i]; float f=dot(p,w.xy)-t*w.z+SWB[i], s=sin(f); r+=w.w*vec3(s+SH*(2.*s*s-1.),w.xy*cos(f)*(1.+4.*SH*s)); } return r*k; }
float level(vec2 p,float d,float q,float t){ return swellAt(p,d,q,t).x+surf(p,q,t); }
