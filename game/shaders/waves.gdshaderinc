/* the sea's height at a place and a moment: the same sum as src/sea.gd */
float surfU(vec2 p,float q,float t){ float lat=1.3*sin(.061*p.x+.047*p.y)+.9*sin(-.083*p.x+.071*p.y+1.7); return fract((max(q,0.)*.8976+t*1.3659+lat)/6.28318); }
float surfE(vec2 p,float t){ return .76+.24*sin(t*.105+p.x*.05-p.y*.04); }
float surfF(float u){ float s=u<.28?smoothstep(0.,.28,u):1.-smoothstep(.28,1.,u); return s*sqrt(s); }
float surf(vec2 p,float q,float t){ float A=q<4.?mix(.32,.20,smoothstep(0.,4.,q)):.20*(1.-smoothstep(4.,17.,q)); return surfE(p,t)*A*(surfF(surfU(p,q,t))-.36)-max(0.,-q-3.)*.2; }
float swell(vec2 p,float d,float q,float t){ float k=uSea*smoothstep(.15,3.2,d)*(1.+.7*smoothstep(25.,110.,q)); if(k<.001) return 0.; return k*(.150*sin(p.x*.34742+p.y*.12566-t*1.90404)+.085*sin(p.x*.46076+p.y*-.38297-t*2.42280+1.3)+.040*sin(p.x*.29920+p.y*.94746-t*3.12784+4.1)+.020*sin(p.x*1.59496+p.y*-.16111-t*3.97538+2.2)); }
float level(vec2 p,float d,float q,float t){ return swell(p,d,q,t)+surf(p,q,t); }
