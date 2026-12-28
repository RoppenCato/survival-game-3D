/* Dripstone, the same on what is carved (cave_rock.gdshader) and on what is a model (cave_prop.gdshaderinc): cream and grey, in thin runs from above to below, rust in a few of them, faint rings of growth across.
   w: how much the point looks along each of the three ways */
float runsAt(vec3 p,vec3 w,float across,float down){ return texture(uN,vec2(p.z*across,p.y*down)).b*w.x+texture(uN,p.xz*across*.7).b*w.y+texture(uN,vec2(p.x*across+.37,p.y*down)).b*w.z; }
vec3 limeCol(vec3 p,vec3 w,out float bump){ float a=runsAt(p,w,1.15,.045), b=runsAt(p+vec3(5.3,2.1,8.7),w,.37,.020), e=runsAt(p,w,3.1,.21);
  vec3 c=mix(vec3(.270,.240,.200),vec3(.560,.525,.455),smoothstep(.34,.66,a*.65+e*.35)); c=mix(c,vec3(.330,.325,.320)*(.75+.6*a),smoothstep(.50,.62,b)*.55); c=mix(c,vec3(.400,.245,.130),smoothstep(.60,.70,a*.45+b*.55)*.55);
  float ring=sin(p.y*46.+b*26.+a*5.); c*=1.+.055*ring; bump=a*.5+e*.3+ring*.04; return c; }
