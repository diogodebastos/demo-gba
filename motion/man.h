// the running man: exactly what the console computes, 32-bit integers only. Positions have 12 bits of fraction, 120 steps a second
#include <stdint.h>
#include <math.h>
#include <stdlib.h>
#define NP 13
#define NA 16   /* and three balls */
#define RC(l) (65536/(l))
#define NS 12
#define NJ 11
typedef int32_t I;
enum{HEAD,NECK,HIP,KL,AL,TL,KR,AR,TR,EL,HL,ER,HR};
static const int SA[NS]={1,2,2,3,4,2,6,7,1,9,1,11},SB[NS]={0,1,3,4,5,6,7,8,9,10,11,12},LEN[NS]={12,25,20,20,9,20,20,9,14,13,14,13};
static const int M[NP]={5,12,14,5,3,2,5,3,2,2,2,2,2};
// joint: limb a->b is turned by the muscle against limb c->d
static const int JA[NJ]={2,1,3-1,3,1,6-4,6,1,9,1,11},JB[NJ]={1,2,3,4,2,6,7,2,10-9,2,1};
typedef struct{int a,b,c,d;}J; // parent a->b, child c->d
static const J JT[NJ]={{2,1,1,0},{1,2,2,3},{2,3,3,4},{3,4,4,5},{1,2,2,6},{2,6,6,7},{6,7,7,8},{1,2,1,9},{1,9,9,10},{1,2,1,11},{1,11,11,12}};
static const int JLA[NJ]={25,25,20,20,25,20,20,25,14,25,14},JLB[NJ]={12,20,20,9,20,20,9,14,13,14,13};
static const int STR[NJ]={60,150,120,70,150,120,70,30,20,30,20};  // strongest pull of a muscle
enum{G_T=30}; // numbers of the controller
typedef struct{I x[NA],y[NA],px[NA],py[NA],e[NJ];I ph;int on;int fl,fr;}Man;
static int16_t SN[1280];
static void tabs(void){for(int i=0;i<1280;i++)SN[i]=(int)floor(16384*sin(i*M_PI/512)+.5);}
#define SI(a) SN[(a)&1023]
#define CO(a) SN[((a)&1023)+256]
#define GROUND (136<<12)
static void start(Man*m){static const int X[NP]={4,3,0,5,-6,-1,1,-12,-10,-5,3,7,16},Y[NP]={-88,-76,-51,-32,-14,-8,-31,-18,-10,-64,-58,-64,-60};for(int i=0;i<NP;i++){m->x[i]=(X[i]+60)<<12;m->y[i]=GROUND+(Y[i]<<12)+(4<<12);m->px[i]=m->x[i]-(1<<12)*3/4;m->py[i]=m->y[i];}for(int i=NP;i<NA;i++){m->x[i]=m->px[i]=-(1000+i*40)*4096;m->y[i]=m->py[i]=GROUND;}for(int i=0;i<NJ;i++)m->e[i]=0;m->ph=0;m->on=1;m->fl=m->fr=0;}
static I clampi(I v,I a){return v>a?a:v<-a?-a:v;}
// k: 0 rate of the step | hip 1-5, knee 6-10, ankle 11-13, shoulder 14-16, elbow 17-18 (angles, 1024 a turn) | 19 lean wanted 20 lean->hip 21 lean change->hip 22 speed->hip 23 speed wanted 24 lean->leg in the air 25 lean->ankle 26 kp 27 kd 28 head
static I fou(const I*k,int n,I ph){I r=k[0]*4096;r+=(k[1]*(CO(ph)>>2)+k[2]*(SI(ph)>>2));if(n==5)r+=(k[3]*(CO(ph*2)>>2)+k[4]*(SI(ph*2)>>2));return r>>12;}
static void targets(Man*m,const I*k,I*t){
 I lean=(m->x[NECK]-m->x[HIP])>>8, lv=((m->x[NECK]-m->px[NECK])-(m->x[HIP]-m->px[HIP]))>>2, v=(m->x[HIP]-m->px[HIP])>>2; // 16 a pixel; 1024 a pixel per step
 I fb=((lean-k[19])*k[20]>>6)+(lv*k[21]>>8), fs=(v-k[23])*k[22]>>8;
 I ph=m->ph>>8; t[0]=k[28];
 for(int s=0;s<2;s++){I p=ph+s*512;I up=SI(p+k[29]);
  // the leg in the air is placed by speed, the one on the ground holds the body
  I h=fou(k+1,5,p)+(up>0?fs+(lean*k[24]>>6):-fb); t[1+3*s]=clampi(h,300);
  I kn=fou(k+6,5,p);if(kn>-12)kn=-12;if(kn<-420)kn=-420;t[2+3*s]=kn;
  t[3+3*s]=256+clampi(fou(k+11,3,p)+(up>0?0:(lean-k[19])*k[25]>>6),120);
  t[7+2*s]=fou(k+14,3,p+512);I el=k[17]+(k[18]*(CO(p+512)>>2)>>12);if(el<10)el=10;t[8+2*s]=el;}}
static const int IM[NA]={51,21,18,51,85,128,51,85,128,128,128,128,128,50,50,8}; // 256 / weight
static void step(Man*m,const I*k,const I*t){
 I ax[NA]={0},ay[NA]={0};
 if(m->on)for(int j=0;j<NJ;j++){J q=JT[j]; I px=(m->x[q.b]-m->x[q.a])>>4,py=(m->y[q.b]-m->y[q.a])>>4,cx=(m->x[q.d]-m->x[q.c])>>4,cy=(m->y[q.d]-m->y[q.c])>>4; // 8 bits
  I c=CO(t[j])>>4,s=SI(t[j])>>4; // 10 bits
  I wx=(px*c+py*s)>>10, wy=(py*c-px*s)>>10; // parent, turned to where the child should point
  I e=(cx*wy-cy*wx)/1; e=(e>>8)*(65536/(JLA[j]*JLB[j]))>>12; // sine of the error, 4096 = 1
  I dot=(cx*wx+cy*wy); if(dot<0)e=e<0?-4096:4096;
  I tq=(e*k[26]>>8)+((e-m->e[j])*k[27]>>4); m->e[j]=e; I mx=STR[j]*64; tq=clampi(tq,mx);
  // a couple on the child, the opposite one on the parent
  I fc=tq*RC(JLB[j])>>16, fp=tq*RC(JLA[j])>>16;
  I nx=-cy*RC(JLB[j])>>16,ny=cx*RC(JLB[j])>>16; // 256 = 1
  ax[q.d]+=nx*fc;ay[q.d]+=ny*fc;ax[q.c]-=nx*fc;ay[q.c]-=ny*fc;
  nx=-py*RC(JLA[j])>>16;ny=px*RC(JLA[j])>>16;
  ax[q.b]-=nx*fp;ay[q.b]-=ny*fp;ax[q.a]+=nx*fp;ay[q.a]+=ny*fp;}
 for(int i=0;i<NA;i++){I vx=m->x[i]-m->px[i],vy=m->y[i]-m->py[i];vx-=vx>>9;vy-=vy>>9;m->px[i]=m->x[i];m->py[i]=m->y[i];m->x[i]+=vx+((ax[i]>>4)*IM[i]>>8);m->y[i]+=vy+((ay[i]>>4)*IM[i]>>8)+124;}
 m->fl=m->fr=0;
 for(int it=0;it<4;it++){
  for(int s=0;s<NS;s++){int a=SA[s],b=SB[s];I dx=m->x[b]-m->x[a],dy=m->y[b]-m->y[a];I qx=dx>>6,qy=dy>>6;I L2=LEN[s]*LEN[s]*4096;I d2=qx*qx+qy*qy; // 12 bits
   I f=((d2-L2)>>4)*(32768/(LEN[s]*LEN[s]))>>12; // (d2/L2-1)/2, 10 bits: *4096>>4>>12 = /16 ; 32768/16=2048 = 1/2 of 4096
   f=clampi(f,1600); I wa=IM[a],wb=IM[b];I g=f*(wa*256/(wa+wb))>>8,h=f-g; // 12 bits
   m->x[a]+=(dx>>4)*g>>8;m->y[a]+=(dy>>4)*g>>8;m->x[b]-=(dx>>4)*h>>8;m->y[b]-=(dy>>4)*h>>8;}
  for(int i=0;i<NA;i++)if(m->y[i]>GROUND-(i>=NP?7<<12:0)){m->y[i]=GROUND-(i>=NP?7<<12:0);if(i>=NP)continue;I sl=m->x[i]-m->px[i];m->x[i]-=sl>>1;if(i==TL||i==AL)m->fl=1;if(i==TR||i==AR)m->fr=1;}}
 // balls: 12 pixels from any joint they push
 for(int b=NP;b<NA;b++){int near=abs(m->x[b]-m->x[HIP])<(60<<12);if(near)for(int a=0;a<NP;a++){I dx=m->x[b]-m->x[a],dy=m->y[b]-m->y[a];if(abs(dx)>=12<<12||abs(dy)>=12<<12)continue;I qx=dx>>6,qy=dy>>6,d2=qx*qx+qy*qy;if(d2>=144*4096)continue;
  I f=((d2-144*4096)>>4)*(32768/144)>>12;I g=f*(IM[a]*256/(IM[a]+IM[b]))>>8,h=f-g;m->x[a]+=(dx>>4)*g>>8;m->y[a]+=(dy>>4)*g>>8;m->x[b]-=(dx>>4)*h>>8;m->y[b]-=(dy>>4)*h>>8;}}
 m->ph+=k[0];}
typedef struct{I n,at,dx,dy,vx,vy;}Throw; // ball, step, place from the hips in pixels, speed in 1/4096 a step
static void throwball(Man*m,const Throw*w){I i=NP+w->n;m->x[i]=m->x[HIP]+(w->dx<<12);m->y[i]=m->y[HIP]+(w->dy<<12);m->px[i]=m->x[i]-w->vx;m->py[i]=m->y[i]-w->vy;}
