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
static int BLANK=0;   // 1 = no slits and balls, just hollows (under the lamps)
static float LID=0;   // 1 = eyes closed
static float hash(int x,int y,int z){unsigned h=x*374761393u+y*668265263u+z*2147483647u*3u;h=(h^h>>13)*1274126177u;return ((h^h>>16)&65535)/65536.f;}
static float vn(V p){int x=floorf(p.x),y=floorf(p.y),z=floorf(p.z);float a=p.x-x,b=p.y-y,c=p.z-z,r=0;a=a*a*(3-2*a);b=b*b*(3-2*b);c=c*c*(3-2*c);for(int i=0;i<8;i++)r+=hash(x+(i&1),y+(i>>1&1),z+(i>>2))*((i&1)?a:1-a)*((i&2)?b:1-b)*((i&4)?c:1-c);return r;}
static float skin(V p){ // an Easter Island head, x>=0: long, flat on top, all brow and nose
 V q=v(p.x*1.04f,p.y,p.z*.80f);
 float d=cap(q,v(0,.46,.07),v(0,-.42,.03),.455f,.475f);
 d=smax(d,-(p.z+.475f+.07f*p.y),.14f);                                             // the face is a plane leaning back
 d=smin(d,ell(p,v(0,-.60,-.24),v(.375,.235,.330)),.12f);                           // jaw
 d=smin(d,cap(p,v(0,-.735,-.47),v(.13,-.725,-.44),.10f,.09f),.10f);                // chin
 d=smax(d,p.y-.88f-.10f*p.z,.12f);                                                 // flat top
 d=smin(d,cap(p,v(0,.275,-.515),v(.36,.245,-.385),.080f,.065f),.13f);              // brow
 d=smax(d,-ell(p,v(.215,.055,-.62),v(.165,.125,.190)),.08f);                       // sockets
 d=smin(d,cap(p,v(0,.25,-.53),v(0,-.10,-.665),.060f,.090f),.10f);                  // nose
 d=smin(d,ell(p,v(.085,-.150,-.590),v(.078,.062,.100)),.04f);
 d=smax(d,-ell(p,v(.075,-.205,-.625),v(.034,.024,.045)),.02f);
 d=smin(d,ell(p,v(0,-.43,-.42),v(.27,.15,.150)),.10f);                             // muzzle
 d=smin(d,cap(p,v(.475,.20,.05),v(.490,-.36,.03),.050f,.075f),.04f);               // long ears
 d=smax(d,-cap(p,v(.545,.14,.02),v(.560,-.20,.01),.022f,.026f),.03f);
 d=smin(d,ell(p,v(0,-1.32,.05),v(.80,.52,.44)),.14f);                              // shoulders
 return d-.030f*(vn(mul(p,5))-.5f)-.014f*(vn(mul(p,14))-.5f);}
#define EC v(.225,.040,-.372)
#define EW_ .150f
static float slitf(V q){float k=1-(q.x/EW_)*(q.x/EW_);k=k<0?0:k;float t=q.x*.10f; // the outer corner sits a little higher
 float up=.074f*(1-LID)-.045f*LID;return mx(q.y-t-up*powf(k,.75f)-.002f,-.050f*k-(q.y-t));}
static float lids(V p){V q=sub(p,EC);float o=len(v(q.x*.90f,q.y,q.z))-.158f;return smax(o,-mx(slitf(q),q.z+.02f),.008f);}
static float eyeb(V p){return len(sub(p,EC))-.144f;}
static float lipline(float x){return -.427f-.012f*expf(-x*x*900)+.008f*expf(-(x-.07f)*(x-.07f)*300)+.42f*x*x;}
static float lips(V p){ // two stern rolls of stone
 float u=cap(p,v(0,-.386,-.565),v(.225,-.402,-.500),.042f,.024f),l=cap(p,v(0,-.476,-.560),v(.215,-.448,-.500),.046f,.026f);
 return smin(u,l,.008f);}
static int lipmask(float x,float y){x=fabsf(x);float a=1-(x/.232f)*(x/.232f);if(a<=0)return 0;float u=.052f*powf(a,.85f)-.012f*expf(-x*x/.0007f),l=.064f*powf(a,.70f);y-=lipline(x);return y<u&&y>-l;}
static float hairline(V p){return p.y-.58f+.50f*st(-.36f,.05f,p.z)+.25f*st(.1f,.5f,p.z);}
static float scene(V p,int*m){
 float sx=p.x; V q=p;q.x=sqrtf(p.x*p.x+.0003f);
 float d=skin(q);int k=SKIN;float t;
 if(!BLANK){
 t=lids(q);d=smin(d,t,.045f);
 {V r=sub(q,EC);float s=mx(slitf(r),mx(r.z+.05f,len(r)-.24f));d=smax(d,-s,.008f);}
 t=eyeb(q);if(t<d){d=t;k=EYE;}}
 t=lips(q);d=smin(d,t,.040f);if(k==SKIN&&p.z<-.4f&&lipmask(p.x,p.y))k=LIP;
 if(k==LIP)d+=.010f*expf(-powf((p.y-lipline(q.x))/.007f,2));
 if(m)*m=k;return d;}
static V normal(V p,float e){float a=scene(add(p,v(e,-e,-e)),0),b=scene(add(p,v(-e,-e,e)),0),c=scene(add(p,v(-e,e,-e)),0),d=scene(add(p,v(e,e,e)),0);return nrm(v(a-b-c+d,-a-b+c+d,-a+b-c+d));}
static int march(V o,V d,float t0,float t1,float*t,V*hit,int*m){float s=t0;for(int i=0;i<160&&s<t1;i++){V p=add(o,mul(d,s));float h=scene(p,m);if(h<.0007f){*t=s;*hit=p;return 1;}s+=h*.8f;}return 0;}
static float shadow(V o,V d){float r=1,s=.02f;for(int i=0;i<44&&s<2.4f;i++){float h=scene(add(o,mul(d,s)),0);if(h<.0005f)return 0;r=mn(r,14*h/s);s+=cl(h,.012f,.2f);}return r;}
static float occl(V p,V n){float o=0,w=1;for(int i=1;i<=5;i++){float h=.05f*i*i*.45f;o+=(h-scene(add(p,mul(n,h)),0))*w;w*=.72f;}return cl(1-1.7f*o,0,1);}
static V roty(V p,float a){float c=cosf(a),s=sinf(a);return v(p.x*c+p.z*s,p.y,-p.x*s+p.z*c);}
static V rotx(V p,float a){float c=cosf(a),s=sinf(a);return v(p.x,p.y*c-p.z*s,p.y*s+p.z*c);}
