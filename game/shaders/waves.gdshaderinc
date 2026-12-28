/* the sea's height at a place and a moment: the same sum as src/waves.gd. swellAt also gives its slope */
float surfU(vec2 p,float q,float t){ float lat=1.3*sin(.061*p.x+.047*p.y)+.9*sin(-.083*p.x+.071*p.y+1.7); return fract((max(q,0.)*.8976+t*1.3659+lat)/6.28318); }
float surfE(vec2 p,float t){ return .76+.24*sin(t*.105+p.x*.05-p.y*.04); }
float surfF(float u){ float s=u<.28?smoothstep(0.,.28,u):1.-smoothstep(.28,1.,u); return s*sqrt(s); }
float surf(vec2 p,float q,float t){ float A=q<4.?mix(.32,.20,smoothstep(0.,4.,q)):.20*(1.-smoothstep(4.,17.,q)); return surfE(p,t)*A*(surfF(surfU(p,q,t))-.36)-max(0.,-q-3.)*.2; }
/* way (x, z) times its number of waves, how fast, how high (metres), where it begins. A crest is sharper than a hollow: SH */
const float SH=.24; const vec4 SWA[4]={vec4(.34742,.12566,1.90404,.150),vec4(.46076,-.38297,2.42280,.085),vec4(.29920,.94746,3.12784,.040),vec4(1.59496,-.16111,3.97538,.020)}; const float SWB[4]={0.,1.3,4.1,2.2};
/* the great ones come in sets */
float setsAt(vec2 p,float t){ return 1.+.32*sin(p.x*.0171+p.y*.0093-t*.118)+.18*sin(p.x*-.0067+p.y*.0231-t*.071+2.1); }
vec3 swellAt(vec2 p,float d,float q,float t){ float k=uSea*smoothstep(.15,3.2,d)*(1.+.9*smoothstep(25.,110.,q)); if(k<.001) return vec3(0.); k*=setsAt(p,t); vec3 r=vec3(0.); for(int i=0;i<4;i++){ vec4 w=SWA[i]; float f=dot(p,w.xy)-t*w.z+SWB[i], s=sin(f); r+=w.w*vec3(s+SH*(2.*s*s-1.),w.xy*cos(f)*(1.+4.*SH*s)); } return r*k; }
float level(vec2 p,float d,float q,float t){ return swellAt(p,d,q,t).x+surf(p,q,t); }
