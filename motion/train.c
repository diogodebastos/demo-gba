// finds the numbers of the controller: evolution strategy on the console's own arithmetic. train seed generations -> prints them
#include "man.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#define K 30
static float mn_(float a){return a>4?4:a;}static float mx_(float a,float b){return a>b?a:b;}
static unsigned long long R=88172645463325252ull;static double U(void){R^=R<<13;R^=R>>7;R^=R<<17;return (R>>11)/9007199254740992.;}static double N(void){return sqrt(-2*log(U()+1e-300))*cos(6.283185307*U());}
static const float K0[K]={4681,45,129,25,-8,6,-139,-27,-134,-27,12,-2,-49,49,-20,135,10,185,17,63,65,30,15,696,22,-6,850,221,17,25};
static const float SD[K]={300, 12,14,12,8,8, 20,20,20,14,14, 10,14,14, 8,16,14, 20,14, 14,16,24,20,60,8,14, 120,50, 10, 24};
static float eval(const I*k,int trials,int steps,unsigned sd,int show){float tot=0;for(int q=0;q<trials;q++){Man m;start(&m);unsigned r=sd+q*7919+1;float sc=0;I t[NJ];int s;float x0=m.x[HIP]/4096.;
  for(s=0;s<steps;s++){if(s%4==0)targets(&m,k,t);step(&m,k,t);r=r*1664525u+1013904223u;
   if(q&&s%180==150){I p=(I)((r>>16)%2200)-1100;m.px[NECK]-=p;m.px[HIP]-=p;m.px[HEAD]-=p;}
   float h=(GROUND-m.y[HIP])/4096.,hd=(GROUND-m.y[HEAD])/4096.;float lean=(m.x[NECK]-m.x[HIP])/4096.;if(h<30||hd<58||fabsf(lean)>21||abs(m.x[HIP]-m.px[HIP])>14000)break;
   float v=(m.x[HIP]-m.px[HIP])/4096.*2;float dv=v-2.1f;sc+=1.f-.5f*mn_(dv*dv)-.02f*fabsf(lean-5)-.012f*fabsf(h-45)-(m.fl&&m.fr?.25f:0);}
  tot+=sc/steps+ (s==steps?.5f:0);}
 float reg=0;for(int i=0;i<K;i++)if(SD[i]>0){float d=(k[i]-K0[i])/(SD[i]*6);reg+=d*d;}return tot/trials-.012f*reg;}
int main(int c,char**a){tabs();R+=atoi(a[1])*1234567891ull;for(int i=0;i<20;i++)U();int G=atoi(a[2]);float mu[K],sg[K];for(int i=0;i<K;i++)mu[i]=K0[i],sg[i]=SD[i]*1.6f;enum{P=160,E=24};static float x[P][K],f[P];float best=-9;I bk[K];
 for(int g=0;g<G;g++){int st=g<150?480:g<260?1100:2400;int tr=g<150?1:g<260?3:5;for(int p=0;p<P;p++){I k[K];for(int i=0;i<K;i++){x[p][i]=mu[i]+(p?sg[i]*N():0);k[i]=(I)floorf(x[p][i]+.5f);}f[p]=eval(k,tr,st,g*131,0);}
  int id[P];for(int i=0;i<P;i++)id[i]=i;for(int i=0;i<E;i++)for(int j=i+1;j<P;j++)if(f[id[j]]>f[id[i]]){int t=id[i];id[i]=id[j];id[j]=t;}
  for(int i=0;i<K;i++){float m=0,w=0,s=0;for(int e=0;e<E;e++){float q=log(E+1)-log(e+1);m+=q*x[id[e]][i];w+=q;}m/=w;for(int e=0;e<E;e++){float d=x[id[e]][i]-mu[i];s+=d*d;}s=sqrt(s/E);mu[i]=.3f*mu[i]+.7f*m;sg[i]=mx_(.7f*sg[i]+.3f*s,SD[i]*(g<260?.25f:.06f));}
  if(g>=G-40){I k[K];for(int i=0;i<K;i++)k[i]=(I)floorf(x[id[0]][i]+.5f);float v=eval(k,16,2400,999,0);if(v>best){best=v;memcpy(bk,k,sizeof k);}}
  if(g%40==0)fprintf(stderr,"seed %s gen %d best %.3f\n",a[1],g,f[id[0]]);}
 printf("%.4f",best);for(int i=0;i<K;i++)printf(" %d",bk[i]);puts("");return 0;}
