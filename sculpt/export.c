// everything the console needs from the sculptures -> gen/data. export marble|moai|face|poses
#include "head.h"
#include <unistd.h>
#include <sys/mman.h>
#include <sys/wait.h>
#define NP 4
static void*sh(size_t n){return mmap(0,n,PROT_READ|PROT_WRITE,MAP_ANON|MAP_SHARED,-1,0);}
#define PAR(y,H) for(int pr_=0;pr_<NP;pr_++)if(!fork()){for(int y=pr_;y<H;y+=NP)
#define END _exit(0);} while(wait(0)>0);
static void out(const char*n,void*p,size_t k){char b[256];snprintf(b,256,"gen/data/%s",n);FILE*f=fopen(b,"wb");fwrite(p,1,k,f);fclose(f);printf("%s %zu\n",n,k);}
static unsigned rs=1;static float rnd(void){rs^=rs<<13;rs^=rs>>17;rs^=rs<<5;return rs/4294967296.f;}
static const int BY[16]={0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5};
// ---- marble: what every pixel answers to 128 lamps, then 239 typical answers
static V lampdir(int i){float az=(i%16)*2*M_PI/16,el=((i/16)-.6f)*M_PI/2/6.4f;return v(cosf(el)*sinf(az),sinf(el),-cosf(el)*cosf(az));}
static void marble(void){enum{W=144,H=160,L=128,K=239};HAIRCUT=1;float*R=sh(W*H*L*4);unsigned char*hit=sh(W*H);
 PAR(y,H)for(int x=0;x<W;x++){float yaw=.42f;V p=roty(v((x-W/2+.5f)/76.f,1.20f-y/76.f,-3),yaw),d=roty(v(0,0,1),yaw),h;float t;int m;if(!march(p,d,0,6,&t,&h,&m))continue;
  if(h.y<-1.42f-.25f*h.x*h.x*0)continue; hit[y*W+x]=1;V n=normal(h,.004f),o=add(h,mul(n,.012f));float ao=occl(h,n);
  for(int l=0;l<L;l++){V q=roty(lampdir(l),yaw);float c=dot(n,q),w=mx(0,(c+.18f)/1.18f),s=w>0?shadow(o,q):0;V hv=nrm(sub(q,d));float sp=powf(mx(0,dot(n,hv)),38);R[(y*W+x)*L+l]=(.86f*w*w*(.12f+.88f*s)*1.05f+.35f*sp*s)*(.45f+.55f*ao)+.11f*ao*(.45f+.55f*mx(0,-dot(n,d)));}}END
 int*px=malloc(W*H*4),n=0;for(int i=0;i<W*H;i++)if(hit[i])px[n++]=i;
 float*C=sh(K*L*4);int*as=sh(W*H*4);for(int k=0;k<K;k++)memcpy(C+k*L,R+px[(int)(rnd()*n)]*L,L*4);
 for(int it=0;it<14;it++){PAR(i,n){float b=1e9;for(int k=0;k<K;k++){float s=0;float*a=R+px[i]*L,*c=C+k*L;for(int l=0;l<L;l++){float e=a[l]-c[l];s+=e*e;}if(s<b){b=s;as[i]=k;}}}END
  int*ct=calloc(K,4);float*S=calloc(K*L,4);for(int i=0;i<n;i++){ct[as[i]]++;for(int l=0;l<L;l++)S[as[i]*L+l]+=R[px[i]*L+l];}
  for(int k=0;k<K;k++)if(ct[k])for(int l=0;l<L;l++)C[k*L+l]=S[k*L+l]/ct[k];else memcpy(C+k*L,R+px[(int)(rnd()*n)]*L,L*4);free(ct);free(S);}
 unsigned char*im=calloc(W*H,1),*rp=malloc(K*L);for(int i=0;i<n;i++)im[px[i]]=1+as[i];for(int i=0;i<K*L;i++)rp[i]=cl(C[i]*200,0,255);
 out("marble_img.bin",im,W*H);out("marble_resp.bin",rp,K*L);}
// ---- moai: dots with a direction and a shade
static float hash(int x,int y,int z){unsigned h=x*374761393u+y*668265263u+z*2147483647u*3u;h=(h^h>>13)*1274126177u;return ((h^h>>16)&65535)/65536.f;}
static float vn(V p){int x=floorf(p.x),y=floorf(p.y),z=floorf(p.z);float a=p.x-x,b=p.y-y,c=p.z-z,r=0;a=a*a*(3-2*a);b=b*b*(3-2*b);c=c*c*(3-2*c);for(int i=0;i<8;i++)r+=hash(x+(i&1),y+(i>>1&1),z+(i>>2))*((i&1)?a:1-a)*((i&2)?b:1-b)*((i&4)?c:1-c);return r;}
static float moai(V p){V q=p;q.x=sqrtf(p.x*p.x+.001f);
 float d=cap(q,v(0,.55,.05),v(0,-.35,.0),.40f,.44f);{V r=q;r.x*=.95f;r.z*=1.05f;d=mn(d,1e9);}
 d=smin(d,ell(q,v(0,-.42,-.18),v(.40,.30,.34)),.15f);             // jaw
 d=smax(d,q.y-.86f,.10f);                                          // flat top
 d=smin(d,cap(q,v(0,.42,-.40),v(.34,.40,-.27),.10f,.09f),.08f);   // brow
 d=smax(d,-ell(q,v(.19,.21,-.47),v(.13,.12,.13)),.07f);            // eyes in shadow
 d=smin(d,cap(q,v(0,.34,-.44),v(0,-.10,-.58),.06f,.095f),.05f);d=smin(d,ell(q,v(.085,-.12,-.50),v(.07,.055,.09)),.04f);
 d=smin(d,cap(q,v(0,-.345,-.50),v(.17,-.345,-.44),.048f,.04f),.03f);d=smin(d,cap(q,v(0,-.445,-.50),v(.16,-.445,-.44),.05f,.04f),.03f);
 d=smin(d,cap(q,v(.44,.30,.04),v(.46,-.28,.04),.055f,.075f),.05f);
 d=smin(d,ell(q,v(0,-1.15,.05),v(.72,.62,.42)),.16f);d=smin(d,cap(q,v(.70,-.95,.02),v(.62,-1.7,-.10),.13f,.12f),.08f);
 return d-.035f*(vn(mul(p,5))-.5f)-.018f*(vn(mul(p,13))-.5f);}
static V mnorm(V p){float e=.012f;return nrm(v(moai(v(p.x+e,p.y,p.z))-moai(v(p.x-e,p.y,p.z)),moai(v(p.x,p.y+e,p.z))-moai(v(p.x,p.y-e,p.z)),moai(v(p.x,p.y,p.z+e))-moai(v(p.x,p.y,p.z-e))));}
static void moaiout(void){enum{N=3072,M=60000};V*c=malloc(M*sizeof(V));int n=0;while(n<M){V p=v((rnd()-.5f)*2,rnd()*2.4f-1.5f,(rnd()-.5f)*1.6f);float d=0;int ok=0;if(fabsf(moai(p))>.12f)continue;for(int i=0;i<12;i++){d=moai(p);if(fabsf(d)<.002f){ok=1;break;}p=sub(p,mul(mnorm(p),d));}if(ok&&p.y>-1.42f)c[n++]=p;}
 float*D=malloc(M*4);for(int i=0;i<M;i++)D[i]=1e9;signed char*o=malloc(N*8);int k=0;
 for(int i=0;i<N;i++){V p=c[k];float b=-1;V nn=mnorm(p);float ao=0,w=1;for(int j=1;j<=5;j++){float h=.05f*j*j*.6f;ao+=(h-moai(add(p,mul(nn,h))))*w;w*=.7f;}ao=cl(1-1.5f*ao,.15,1);float al=.72f+.5f*(vn(mul(p,7))-.5f)+.35f*(vn(mul(p,19))-.5f);
  float f=62;o[i*8]=cl(p.x*f,-127,127);o[i*8+1]=cl(-(p.y+.28f)*f,-127,127);o[i*8+2]=cl(p.z*f,-127,127);o[i*8+3]=cl(al*ao*100,8,120);o[i*8+4]=nn.x*120;o[i*8+5]=-nn.y*120;o[i*8+6]=nn.z*120;o[i*8+7]=vn(mul(p,4))>.62f&&nn.y>.0f;   // lichen
  int nk=0;for(int j=0;j<M;j++){V q=sub(c[j],p);float e=dot(q,q);if(e<D[j])D[j]=e;if(D[j]>b){b=D[j];nk=j;}}k=nk;}   // always the emptiest place next: even cover
 out("moai.bin",o,N*8);}
// ---- colours of a living head: index = first of the material + brightness
enum{I_SKIN=1,I_LIP=101,I_WHITE=131,I_IRIS=151,I_HAIR=171,I_CLOTH=221,I_MOUTH=241};
static int paint(V h,V n,int m,V L,int x,int y,int scalp){float ao=occl(h,n),q=dot(n,L),s=q>0?shadow(add(h,mul(n,.012f)),L):0;V back=nrm(v(-.8,.2,.55));
 float ax=fabsf(h.x);V r=sub(v(sqrtf(h.x*h.x+.0003f),h.y,h.z),EC);float sl=slitf(r);
 float b=.24f*ao+.12f*(n.y*.5f+.5f)*ao+.62f*mx(0,(q+.25f)/1.25f)*(.22f+.78f*s)+.14f*powf(mx(0,dot(n,back)),2),sp=powf(mx(0,dot(n,nrm(add(L,v(0,0,-1))))),24)*s;int base=I_SKIN,nn=100;
 // brows: thick inside, thin outside, soft ends
 float bc=.246f+.034f*st(.07f,.27f,ax)-.055f*st(.27f,.42f,ax),bw=.030f*(1-.75f*st(.17f,.42f,ax))*st(.055f,.09f,ax),br=fabsf(h.y-bc)-bw;
 int face=h.z<-.25f;
 if(m==SKIN)b+=.07f*sp;
 if(m==LIP){base=I_LIP;nn=30;b=b*.95f+.20f*sp-(h.y>lipline(ax)?.10f:0);if(fabsf(h.y-lipline(ax))<.011f)b*=.45f;}
 else if(m==EYE){float g=hypotf(ax-.222f,h.y-.052f);base=I_WHITE;nn=20;b=(b*.9f+.25f)*(.62f+.38f*st(0,.045f,-sl));if(sl>-.016f&&r.y>0){base=I_HAIR;nn=50;b=.04f;}else if(g<.071f){base=I_IRIS;nn=20;b=g<.032f?0:g>.061f?.15f:.40f+.45f*st(.05f,-.06f,h.y-.052f);}if(hypotf(h.x-(h.x>0?.198f:-.246f),h.y-.080f)<.016f){base=I_WHITE;b=1;}}
 else if(m==HAIR){base=I_HAIR;nn=50;b=b*.60f+.45f*powf(mx(0,dot(n,nrm(add(L,v(0,.3f,-1))))),10)*s;}
 else if(face&&sl<.013f&&sl>-.05f&&r.y>-.005f&&r.x>-EW_+.004f&&r.x<EW_+.016f){base=I_HAIR;nn=50;b=.05f;}                       // lashes
 else if(face&&br<0&&ax>.06f&&ax<.40f){base=I_HAIR;nn=50;b=.10f+.25f*b;}
 else if(scalp&&hairline(h)>0){base=I_HAIR;nn=50;float a=atan2f(h.z-.05f,h.y-.1f);b*=.62f+.14f*sinf(a*23)+.10f*sinf(a*51+h.x*8);}
 else if(h.y<-1.00f-.16f*st(0,.45f,.45f-ax)){base=I_CLOTH;nn=20;}
 else if(face&&sl<.030f&&r.y>0&&fabsf(r.x)<EW_)b*=.86f;
 float f=cl(b,0,.999f)*(nn-1)+(BY[(y&3)*4+(x&3)]+.5f)/16;return base+(int)mn(nn-1,f);}
// ---- large preview in colour: export look haircut
static void look(int hc){enum{W=1200,H=520};HAIRCUT=hc;unsigned char*o=sh(W*H*3);
 static const float C[8][6]={{74,28,28,255,218,188},{104,34,40,238,142,132},{90,84,100,255,255,255},{14,12,18,96,172,190},{22,10,10,206,124,66},{20,30,70,110,150,230},{40,8,14,40,8,14}};
 static const int B0[8]={1,101,131,151,171,221,241,256},NB[7]={100,30,20,20,50,20,15};
 PAR(y,H)for(int x=0;x<W;x++){int k=x/400;float yaw=(float[]){0,.6f,1.45f}[k];V p=roty(v((x%400-200)/220.f,1.10f-y/220.f,-3),yaw),d=roty(v(0,0,1),yaw),h;float t;int m;unsigned char*z=o+(y*W+x)*3;z[0]=60;z[1]=90;z[2]=110;if(!march(p,d,0,6,&t,&h,&m))continue;
  int i=paint(h,normal(h,.003f),m,roty(nrm(v(-.5,.55,-.75)),yaw),x,y,hc==0),q=0;while(i>=B0[q+1])q++;float f=(i-B0[q])/(NB[q]-1.f);for(int c=0;c<3;c++)z[c]=C[q][c]+(C[q][c+3]-C[q][c])*f;}END
 FILE*f=fopen("build/look.ppm","wb");fprintf(f,"P6 %d %d 255\n",W,H);fwrite(o,3,W*H,f);fclose(f);}
static void face(void){enum{W=128,H=160};HAIRCUT=2;unsigned char*o=sh(W*H);short*Z=sh(W*H*2);V L=nrm(v(-.5,.55,-.75));
 PAR(y,H)for(int x=0;x<W;x++){V p=v((x-63.5f)*.0126f,1.06f-(y+.5f)*.0126f,-3),h;float t;int m;Z[y*W+x]=0x7fff;if(!march(p,v(0,0,1),0,6,&t,&h,&m))continue;o[y*W+x]=paint(h,normal(h,.004f),m,L,x,y,0);Z[y*W+x]=h.z/.0126f*16;}END
 out("face_tex.bin",o,W*H);out("face_z.bin",Z,W*H*2);}
static void poses(void){enum{W=96,H=128,N=24};HAIRCUT=0;unsigned char*o=sh(W*H*N);
 PAR(k,H*N){int y=k%H,f=k/H;float yaw=.85f*(f/(N-1.f)*2-1);for(int x=0;x<W;x++){V p=roty(v((x-W/2+.5f)/56.f,1.02f-(y+.5f)/56.f,-3),yaw),d=roty(v(0,0,1),yaw),h;float t;int m;if(!march(p,d,0,6,&t,&h,&m)||h.y<-1.22f)continue;V n=normal(h,.004f);o[f*W*H+y*W+x]=paint(h,n,m,roty(nrm(v(-.5,.55,-.75)),yaw),x,y,1);}}END
 out("poses.bin",o,W*H*N);}
int main(int c,char**a){if(!strcmp(a[1],"look"))look(atoi(a[2]));if(!strcmp(a[1],"marble"))marble();if(!strcmp(a[1],"moai"))moaiout();if(!strcmp(a[1],"face"))face();if(!strcmp(a[1],"poses"))poses();return 0;}
