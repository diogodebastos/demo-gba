// the same run as the scene, one line of positions per picture, for tools/checkman.py
#include "man.h"
#include <stdio.h>
int main(void){tabs();I k[30],off;Throw w[3];FILE*f=fopen("motion/man.txt","r");for(int i=0;i<30;i++)fscanf(f,"%d",k+i);fclose(f);f=fopen("motion/throws.txt","r");for(int i=0;i<3;i++)fscanf(f,"%d%d%d%d%d%d",&w[i].n,&w[i].at,&w[i].dx,&w[i].dy,&w[i].vx,&w[i].vy);fscanf(f,"%d",&off);
 Man m;start(&m);I t[NJ];int j=0;for(int s=0;s<1152;s++){while(j<3&&w[j].at==s)throwball(&m,&w[j++]);if(s==off)m.on=0;if(s%4==0)targets(&m,k,t);step(&m,k,t);if(s%2==1){for(int i=0;i<NA;i++)printf("%d %d %d %d ",m.x[i],m.y[i],m.px[i],m.py[i]);puts("");}}return 0;}
