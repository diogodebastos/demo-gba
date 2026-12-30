// looks for two throws he survives and a heavy one that fells him: throws seed < numbers
#include "man.h"
#include <stdio.h>
#include <string.h>
#define OUT (1152)
static I k[30];static unsigned r;static int rn(int a,int b){r=r*1664525u+1013904223u;return a+(r>>12)%(b-a+1);}
static int run(Throw*w,int n,int off,int steps,float*kick,int*hit){Man m;start(&m);I t[NJ];int j=0;*kick=0;*hit=0;for(int s=0;s<steps;s++){while(j<n&&w[j].at==s)throwball(&m,&w[j++]);if(s==off)m.on=0;if(s%4==0)targets(&m,k,t);I v=m.x[NECK]-m.px[NECK];step(&m,k,t);float d=abs(m.x[NECK]-m.px[NECK]-v);if(n&&s>w[n-1].at){if(d>*kick)*kick=d;if(d>700&&!*hit)*hit=s;}if(m.on&&(GROUND-m.y[HIP])<30*4096)return s;}return steps;}
int main(int c,char**a){tabs();r=atoi(a[1])*7919;FILE*f=fopen("motion/man.txt","r");for(int i=0;i<30;i++)fscanf(f,"%d",k+i);Throw w[3];float kk;int hit;
 for(int q=0;q<2;q++){Throw best;float bk=0;for(int i=0;i<4000;i++){Throw z={q,q?520:260,q?-90:95,rn(-34,-8),0,0};int T=rn(26,44);z.at+=0;z.vx=(q?90:-95)*4096/T+4300+rn(-500,500);z.vy=-124*T/2+rn(-900,900);w[q]=z;if(run(w,q+1,99999,1152,&kk,&hit)==1152&&kk>bk&&hit){bk=kk;best=z;}}w[q]=best;fprintf(stderr,"throw %d kick %.0f\n",q,bk);}
 {Throw best;float bk=0;for(int i=0;i<1500;i++){int T=rn(24,36);Throw z={2,800,100,rn(-34,-10),-100*4096/T+4300,-124*T/2+rn(-600,600)};w[2]=z;run(w,3,99999,1000,&kk,&hit);if(kk>bk&&hit&&hit<860){bk=kk;best=z;best.n=2;w[2]=z;}}w[2]=best;run(w,3,99999,1000,&kk,&hit);fprintf(stderr,"last kick %.0f at %d\n",kk,hit);
  for(int i=0;i<3;i++)printf("%d %d %d %d %d %d ",w[i].n,w[i].at,w[i].dx,w[i].dy,w[i].vx,w[i].vy);printf("%d\n",hit+1);}
 return 0;}
