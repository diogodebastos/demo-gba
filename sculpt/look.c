// contact sheet of the head: look out.ppm hair lid
#include "head.h"
int main(int c,char**a){HAIRCUT=atoi(a[2]);LID=atof(a[3]);int W=1200,H=520;unsigned char*o=calloc(W*H,3);V L=nrm(v(-.55,.6,-.75));
 for(int k=0;k<3;k++){float yaw=(float[]){0,.65,1.5}[k];
 #pragma omp parallel for
 for(int y=0;y<H;y++)for(int x=0;x<400;x++){V p=roty(v((x-200)/195.f,.98f-y/195.f,-3),yaw),d=roty(v(0,0,1),yaw);float t;V h;int m;float s=.13f;if(march(p,d,0,6,&t,&h,&m)){V n=normal(h,.0015f);V l=roty(L,yaw);float q=mx(0,dot(n,l));s=.16f*occl(h,n)+.8f*q*(q>0?shadow(add(h,mul(n,.01f)),l):0);if(m==HAIR)s*=.9f;}
  s=powf(cl(s,0,1),.6f)*255;unsigned char*z=o+(y*W+k*400+x)*3;z[0]=z[1]=z[2]=s;}}
 FILE*f=fopen(a[1],"wb");fprintf(f,"P6 %d %d 255\n",W,H);fwrite(o,3,W*H,f);fclose(f);return 0;}
