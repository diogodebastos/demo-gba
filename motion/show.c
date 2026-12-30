// draws a run as a strip of stick figures: show out.ppm every_n_steps numbers...
#include "man.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(int c,char**a){tabs();I k[40]={0};for(int i=3;i<c;i++)k[i-3]=atoi(a[i]);int ev=atoi(a[2]);Man m;start(&m);I t[NJ];int W=1200,H=440;unsigned char*o=calloc(W*H,3);int n=0;
 for(int s=0;n<48;s++){if(s%ev==0){int cx=50+(n%12)*100,cy=(n/12)*110+100;I ox=m.x[HIP];for(int q=0;q<NS;q++)for(int i=0;i<=60;i++){I A=SA[q],B=SB[q];int x=cx+((m.x[A]-ox)+(m.x[B]-m.x[A])/60*i>>12),y=cy+((m.y[A]-GROUND)+(m.y[B]-m.y[A])/60*i>>12);if(x>=0&&x<W&&y>=0&&y<H){unsigned char*z=o+(y*W+x)*3;z[0]=B>=KR&&B<=TR||B>=ER?90:255;z[1]=200;z[2]=B>=KR&&B<=TR||B>=ER?255:90;}}
   for(int x=-45;x<45;x++){unsigned char*z=o+((cy+1)*W+cx+x)*3;z[0]=(((m.x[HIP]>>12)+x)%20+20)%20<10?200:60;}
   if(n<16)printf("s%d x%.1f hip%.1f head%.1f lean%.1f v%.2f fl%d%d\n",s,m.x[HIP]/4096.,(GROUND-m.y[HIP])/4096.,(GROUND-m.y[HEAD])/4096.,(m.x[NECK]-m.x[HIP])/4096.,(m.x[HIP]-m.px[HIP])/2048.,m.fl,m.fr);n++;}
  if(s%4==0)targets(&m,k,t);step(&m,k,t);}
 FILE*f=fopen(a[1],"wb");fprintf(f,"P6 %d %d 255\n",W,H);fwrite(o,3,W*H,f);fclose(f);}
