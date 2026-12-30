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
 float d=ell(p,v(0,.31,.14),v(.575,.60,.71));
 d=smin(d,ell(p,v(0,-.11,-.11),v(.468,.645,.535)),.18f);
 d=smin(d,cap(p,v(.38,-.18,.06),v(.25,-.51,-.06),.10f,.085f),.20f);              // back of the jaw
 d=smin(d,cap(p,v(.25,-.51,-.06),v(.05,-.715,-.42),.085f,.085f),.20f);            // jaw line
 d=smin(d,ell(p,v(0,-.715,-.480),v(.125,.105,.115)),.17f);                         // chin
 d=smin(d,ell(p,v(.29,-.13,-.385),v(.17,.145,.155)),.22f);                         // cheek bone
 d=smin(d,cap(p,v(.07,.215,-.575),v(.35,.215,-.41),.050f,.035f),.13f);            // brow
 d=smax(d,-ell(p,v(.225,.05,-.71),v(.150,.095,.150)),.12f);                        // socket
 d=smin(d,ell(p,v(0,-.415,-.470),v(.235,.19,.170)),.19f);                          // muzzle
 d=smin(d,cap(p,v(0,.20,-.575),v(0,-.09,-.725),.040f,.046f),.09f);                // nose
 d=smin(d,ell(p,v(0,-.135,-.745),v(.066,.058,.066)),.05f);
 d=smin(d,ell(p,v(.075,-.165,-.665),v(.045,.043,.068)),.045f);
 d=smax(d,-ell(p,v(.038,-.212,-.690),v(.020,.017,.030)),.02f);
 d=smax(d,-cap(p,v(0,-.235,-.690),v(0,-.315,-.690),.016f,.022f),.035f);           // groove under the nose
 {V q=sub(p,v(.575,.02,.10));float c=cosf(.45f),s=sinf(.45f);q=v(q.x*c+q.z*s,q.y,-q.x*s+q.z*c);q.z+=q.y*.12f;float e=ell(q,v(.01,0,.02),v(.045,.165,.095));e=smax(e,-ell(q,v(.055,.02,.012),v(.036,.115,.058)),.025f);d=smin(d,e,.045f);}
 d=smin(d,cap(p,v(0,-.50,.16),v(0,-1.2,.20),.265f,.29f),.10f);                     // neck
 d=smin(d,cap(p,v(.23,-.42,.12),v(.045,-1.13,-.09),.05f,.05f),.10f);
 d=smin(d,cap(p,v(0,-1.36,.24),v(.78,-1.50,.28),.25f,.23f),.26f);
 return d;}
#define EC v(.225,.040,-.475)
#define EW_ .150f
static float slitf(V q){float k=1-(q.x/EW_)*(q.x/EW_);k=k<0?0:k;float t=q.x*.10f; // the outer corner sits a little higher
 float up=.074f*(1-LID)-.045f*LID;return mx(q.y-t-up*powf(k,.75f)-.002f,-.050f*k-(q.y-t));}
static float lids(V p){V q=sub(p,EC);float o=len(v(q.x*.90f,q.y,q.z))-.158f;return smax(o,-mx(slitf(q),q.z+.02f),.008f);}
static float eyeb(V p){return len(sub(p,EC))-.144f;}
static float lipline(float x){return -.427f-.012f*expf(-x*x*900)+.008f*expf(-(x-.07f)*(x-.07f)*300)+.42f*x*x;}
static float lips(V p){
 float u=smin(cap(p,v(.032,-.388,-.655),v(.14,-.404,-.612),.029f,.024f),cap(p,v(.14,-.404,-.612),v(.232,-.420,-.545),.024f,.008f),.03f);
 float l=smin(cap(p,v(0,-.468,-.645),v(.11,-.458,-.618),.038f,.032f),cap(p,v(.11,-.458,-.618),v(.222,-.424,-.548),.032f,.008f),.03f);
 return smin(u,l,.010f);}
static int lipmask(float x,float y){x=fabsf(x);float a=1-(x/.232f)*(x/.232f);if(a<=0)return 0;float u=.052f*powf(a,.85f)-.012f*expf(-x*x/.0007f),l=.064f*powf(a,.70f);y-=lipline(x);return y<u&&y>-l;}
static float hairline(V p){return p.y-.50f+.46f*st(-.42f,.05f,p.z)+.25f*st(.1f,.6f,p.z);}
static float curls(V p){
 float d=ell(p,v(0,.36,.16),v(.645,.68,.78));
 if(d>.3f)return d;
 V q=sub(p,v(0,.30,.14));float a=atan2f(q.x,-q.z),e=atan2f(q.y,sqrtf(q.x*q.x+q.z*q.z));
 float w=sinf(e*13+2.2f*sinf(a*4)+1.1f*sinf(a*9+e*5))*.5f+.5f, w2=sinf(a*11+2*sinf(e*7)+e*6)*.5f+.5f,top=1-st(1.1f,1.5f,e);
 d-=(.045f*w*w+.035f*w2*w)*top-.012f;
 float line=hairline(p)+.05f*sinf(p.x*21)*.6f; return smax(d,-line,.07f);}
// short hair combed over from a parting on his right, with a wave above the forehead
static float smooth_hair(V p){
 float d=ell(p,v(0,.36,.17),v(.618,.650,.755)); if(d>.4f)return d;
 float side=st(-.30f,-.16f,p.x);
 d=smin(d,ell(p,v(.07,.74,-.20),v(.43,.255,.42)),.14f);
 d+=.050f*expf(-powf((p.x+.27f-.10f*p.z)/.035f,2))*st(.55f,.7f,p.y)*st(.35f,.0f,p.z);     // parting
 float line=p.y-(.565f+.115f*expf(-powf((p.x+.10f)/.17f,2))-.16f*st(.12f,.44f,p.x)-.13f*st(-.25f,-.46f,p.x))+.50f*st(-.44f,-.06f,p.z)+.30f*st(.05f,.6f,p.z);
 float u=side>0?p.z*.75f-(p.y-.8f)*.75f+.35f*p.x*p.x-.45f*p.x:0,g=side*(.5f*sinf(u*34+1.5f*sinf(u*9))+.35f*sinf(u*71+p.x*3)+.25f*sinf(u*133+2*p.x));
 float a=atan2f(p.z+.3f,p.y-.75f);g+=(1-side)*st(.10f,.40f,hypotf(p.z+.3f,p.y-.75f))*(.4f*sinf(a*24)+.3f*sinf(a*53));
 return smax(d-.006f*g,-line,.045f);}
static float scene(V p,int*m){
 float sx=p.x; V q=p;q.x=sqrtf(p.x*p.x+.0003f);
 float d=skin(q);int k=SKIN;float t;
 t=lids(q);d=smin(d,t,.045f);
 {V r=sub(q,EC);float s=mx(slitf(r),mx(r.z+.05f,len(r)-.24f));d=smax(d,-s,.008f);}
 t=eyeb(q);if(t<d){d=t;k=EYE;}
 t=lips(q);d=smin(d,t,.040f);if(k==SKIN&&p.z<-.4f&&lipmask(p.x,p.y))k=LIP;
 if(k==LIP)d+=.010f*expf(-powf((p.y-lipline(q.x))/.007f,2));
 if(HAIRCUT==1){V h=q;h.x=sx;t=curls(h);if(t<d)k=HAIR;d=smin(d,t,.03f);}
 if(HAIRCUT==2){V h=q;h.x=sx;t=smooth_hair(h);if(t<d)k=HAIR;d=smin(d,t,.015f);}
 if(m)*m=k;return d;}
static V normal(V p,float e){float a=scene(add(p,v(e,-e,-e)),0),b=scene(add(p,v(-e,-e,e)),0),c=scene(add(p,v(-e,e,-e)),0),d=scene(add(p,v(e,e,e)),0);return nrm(v(a-b-c+d,-a-b+c+d,-a+b-c+d));}
static int march(V o,V d,float t0,float t1,float*t,V*hit,int*m){float s=t0;for(int i=0;i<160&&s<t1;i++){V p=add(o,mul(d,s));float h=scene(p,m);if(h<.0007f){*t=s;*hit=p;return 1;}s+=h*.8f;}return 0;}
static float shadow(V o,V d){float r=1,s=.02f;for(int i=0;i<44&&s<2.4f;i++){float h=scene(add(o,mul(d,s)),0);if(h<.0005f)return 0;r=mn(r,14*h/s);s+=cl(h,.012f,.2f);}return r;}
static float occl(V p,V n){float o=0,w=1;for(int i=1;i<=5;i++){float h=.05f*i*i*.45f;o+=(h-scene(add(p,mul(n,h)),0))*w;w*=.72f;}return cl(1-1.7f*o,0,1);}
static V roty(V p,float a){float c=cosf(a),s=sinf(a);return v(p.x*c+p.z*s,p.y,-p.x*s+p.z*c);}
static V rotx(V p,float a){float c=cosf(a),s=sinf(a);return v(p.x,p.y*c-p.z*s,p.y*s+p.z*c);}
