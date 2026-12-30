// a head as a distance field. x right, y up, -z towards the eye. About 2 units tall
#include <math.h>
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
typedef struct{float x,y,z;}V;
static inline V v(float x,float y,float z){V r={x,y,z};return r;}
static inline V add(V a,V b){return v(a.x+b.x,a.y+b.y,a.z+b.z);} static inline V sub(V a,V b){return v(a.x-b.x,a.y-b.y,a.z-b.z);} static inline V mul(V a,float s){return v(a.x*s,a.y*s,a.z*s);}
static inline float dot(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;} static inline float len(V a){return sqrtf(dot(a,a));} static inline V nrm(V a){return mul(a,1/len(a));}
static inline float cl(float x,float a,float b){return x<a?a:x>b?b:x;} static inline float mx(float a,float b){return a>b?a:b;} static inline float mn(float a,float b){return a<b?a:b;}
static inline float smin(float a,float b,float k){float h=mx(k-fabsf(a-b),0)/k;return mn(a,b)-h*h*k*.25f;}
static inline float smax(float a,float b,float k){return -smin(-a,-b,k);}
static inline float ell(V p,V c,V r){p=sub(p,c);float a=len(v(p.x/r.x,p.y/r.y,p.z/r.z)),b=len(v(p.x/(r.x*r.x),p.y/(r.y*r.y),p.z/(r.z*r.z)));return b<1e-6f?-mn(r.x,mn(r.y,r.z)):a*(a-1)/b;}
static inline float cap(V p,V a,V b,float ra,float rb){V d=sub(b,a),q=sub(p,a);float t=cl(dot(q,d)/dot(d,d),0,1);return len(sub(q,mul(d,t)))-(ra+(rb-ra)*t);}
static inline float st(float a,float b,float x){x=cl((x-a)/(b-a),0,1);return x*x*(3-2*x);}
enum{SKIN,HAIR,EYE,LIP,CLOTH};
static int HAIRCUT=1; // 1 carved curls, 0 bald (for the long hair), 2 short smooth hair
static float LID=0;   // 1 = eyes closed (marble keeps blank open eyes)
static float skin(V p){ // symmetric part, x>=0
 float d=ell(p,v(0,.30,.13),v(.60,.62,.73));
 d=smin(d,ell(p,v(0,-.16,-.13),v(.50,.66,.535)),.18f);
 d=smin(d,cap(p,v(.36,-.36,.04),v(.10,-.76,-.38),.13f,.115f),.16f);
 d=smin(d,ell(p,v(0,-.75,-.46),v(.15,.12,.13)),.17f);
 d=smin(d,ell(p,v(.29,-.16,-.42),v(.16,.15,.15)),.22f);
 d=smin(d,cap(p,v(.05,.175,-.585),v(.37,.19,-.42),.055f,.035f),.16f);
 d=smax(d,-ell(p,v(.215,.055,-.70),v(.135,.085,.155)),.13f);
 // muzzle
 d=smin(d,ell(p,v(0,-.42,-.51),v(.23,.20,.155)),.18f);
 // nose
 d=smin(d,cap(p,v(0,.17,-.585),v(0,-.13,-.745),.052f,.068f),.10f);
 d=smin(d,ell(p,v(0,-.165,-.755),v(.082,.066,.074)),.06f);
 d=smin(d,ell(p,v(.092,-.19,-.675),v(.05,.05,.075)),.06f);
 d=smax(d,-ell(p,v(.048,-.243,-.715),v(.026,.02,.036)),.025f);
 // ear
 {V q=sub(p,v(.575,.0,.10));float c=cosf(.35f),s=sinf(.35f);q=v(q.x*c+q.z*s,q.y,-q.x*s+q.z*c);float e=ell(q,v(.02,0,.02),v(.05,.175,.105));e=smax(e,-ell(q,v(.075,.02,.0),v(.045,.115,.062)),.03f);d=smin(d,e,.05f);}
 // neck, collar bones, shoulders
 d=smin(d,cap(p,v(0,-.55,.16),v(0,-1.2,.22),.31f,.35f),.14f);
 d=smin(d,cap(p,v(0,-1.36,.26),v(.78,-1.50,.30),.27f,.24f),.34f);
 return d;}
static float lids(V p){ // ball of lid with a slit
 V c=v(.215,.035,-.475);V q=sub(p,c);float o=len(v(q.x*.86f,q.y,q.z))-.128f;
 float up=.045f*(1-LID)-.035f*LID,lo=-.043f; float k=1-(q.x/.125f)*(q.x/.125f);k=k<0?0:k;
 float slit=mx(q.y-up*k-.004f,lo*k-q.y);           // inside slit <0
 return smax(o,-mx(slit,-(-q.z-.02f)),.010f);}
static float eyeb(V p){return len(sub(p,v(.215,.035,-.475)))-.113f;}
static float lips(V p){p.z+=.047f;
 float u=smin(cap(p,v(.035,-.372,-.652),v(.12,-.392,-.612),.030f,.025f),cap(p,v(.12,-.392,-.612),v(.205,-.425,-.525),.025f,.007f),.03f);
 float l=smin(cap(p,v(0,-.468,-.635),v(.10,-.462,-.612),.041f,.034f),cap(p,v(.10,-.462,-.612),v(.20,-.428,-.525),.034f,.007f),.03f);
 return smin(u,l,.012f);}
static float hairline(V p){return p.y-.50f+.42f*st(-.42f,.05f,p.z)+.25f*st(.1f,.6f,p.z)+.10f*cosf(p.x*4)*0;}
static float curls(V p){
 float d=ell(p,v(0,.36,.16),v(.665,.70,.80));
 if(d>.3f)return d;
 V q=sub(p,v(0,.30,.14));float a=atan2f(q.x,-q.z),e=atan2f(q.y,sqrtf(q.x*q.x+q.z*q.z));
 float w=sinf(e*13+2.2f*sinf(a*4)+1.1f*sinf(a*9+e*5))*.5f+.5f, w2=sinf(a*11+2*sinf(e*7)+e*6)*.5f+.5f;
 d-=.045f*w*w+.035f*w2*w-.012f;
 float line=hairline(p)+.05f*sinf(p.x*21)*.6f; return smax(d,-line,.07f);}
static float smooth_hair(V p){float d=ell(p,v(0,.36,.16),v(.645,.685,.785));V q=sub(p,v(.12,.9,.1));float a=atan2f(q.x,-q.z);d-=.012f*sinf(a*26+4*q.y);return smax(d,-hairline(p),.06f);}
static float scene(V p,int*m){
 float sx=p.x; V q=p;q.x=sqrtf(p.x*p.x+.0003f);
 float d=skin(q);int k=SKIN;float t;
 t=lids(q);d=smin(d,t,.05f);
 // cut the slit through the socket's skin as well
 {V c=v(.215,.035,-.475),r=sub(q,c);float kx=1-(r.x/.125f)*(r.x/.125f);kx=kx<0?0:kx;float up=.045f*(1-LID)-.035f*LID,s=mx(r.y-up*kx-.004f,-.043f*kx-r.y);s=mx(s,mx(r.z+.05f,len(v(r.x*.86f,r.y,r.z))-.2f));d=smax(d,-s,.01f);}
 t=eyeb(q);if(t<d){d=t;k=EYE;}
 t=lips(q);if(t<d+.004f)k=LIP;d=smin(d,t,.035f);
 if(HAIRCUT==1){V h=q;h.x=sx;t=curls(h);if(t<d)k=HAIR;d=smin(d,t,.03f);}
 if(HAIRCUT==2){V h=q;h.x=sx;t=smooth_hair(h);if(t<d)k=HAIR;d=smin(d,t,.02f);}
 if(m)*m=k;return d;}
static V normal(V p,float e){float a=scene(add(p,v(e,-e,-e)),0),b=scene(add(p,v(-e,-e,e)),0),c=scene(add(p,v(-e,e,-e)),0),d=scene(add(p,v(e,e,e)),0);return nrm(v(a-b-c+d,-a-b+c+d,-a+b-c+d));}
static int march(V o,V d,float t0,float t1,float*t,V*hit,int*m){float s=t0;for(int i=0;i<160&&s<t1;i++){V p=add(o,mul(d,s));float h=scene(p,m);if(h<.0007f){*t=s;*hit=p;return 1;}s+=h*.8f;}return 0;}
static float shadow(V o,V d){float r=1,s=.02f;for(int i=0;i<44&&s<2.4f;i++){float h=scene(add(o,mul(d,s)),0);if(h<.0005f)return 0;r=mn(r,14*h/s);s+=cl(h,.012f,.2f);}return r;}
static float occl(V p,V n){float o=0,w=1;for(int i=1;i<=5;i++){float h=.05f*i*i*.45f;o+=(h-scene(add(p,mul(n,h)),0))*w;w*=.72f;}return cl(1-1.7f*o,0,1);}
static V roty(V p,float a){float c=cosf(a),s=sinf(a);return v(p.x*c+p.z*s,p.y,-p.x*s+p.z*c);}
static V rotx(V p,float a){float c=cosf(a),s=sinf(a);return v(p.x,p.y*c-p.z*s,p.y*s+p.z*c);}
