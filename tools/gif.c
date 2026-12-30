// PPM pictures -> animated GIF: gif out.gif hundredths a.ppm b.ppm ... Each picture has its own colours; pixels that did not change are left out
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef unsigned char u8;static FILE*o;static u8 blk[256];static int bn;static unsigned acc;static int nb;
static void byte(int b){blk[bn++]=b;if(bn==255){fputc(255,o);fwrite(blk,1,255,o);bn=0;}}
static void code(int c,int s){acc|=(unsigned)c<<nb;nb+=s;while(nb>=8){byte(acc&255);acc>>=8;nb-=8;}}
static void lzw(const u8*p,int n){static short nx[4096][256];int s=9,next=258;memset(nx,-1,sizeof nx);fputc(8,o);code(256,9);int cur=p[0];
 for(int i=1;i<n;i++){int k=nx[cur][p[i]];if(k>=0){cur=k;continue;}code(cur,s);if(next<4096){nx[cur][p[i]]=next;if(next==(1<<s)&&s<12)s++;next++;}else{code(256,s);memset(nx,-1,sizeof nx);s=9;next=258;}cur=p[i];}
 code(cur,s);code(257,s);if(nb)byte(acc&255);acc=nb=0;if(bn){fputc(bn,o);fwrite(blk,1,bn,o);bn=0;}fputc(0,o);}
static void w16(int v){fputc(v&255,o);fputc(v>>8,o);}
int main(int c,char**a){o=fopen(a[1],"wb");int d=atoi(a[2]),W,H;u8*was=0,*im=0,*ix=0;
 for(int f=3;f<c;f++){FILE*i=fopen(a[f],"rb");if(!i||fscanf(i,"P6 %d %d 255",&W,&H)!=2)return 1;fgetc(i);
  if(!was){was=calloc(W*H,3);im=malloc(W*H*3);ix=malloc(W*H);fwrite("GIF89a",1,6,o);w16(W);w16(H);fputc(0x70,o);fputc(0,o);fputc(0,o);fwrite("\x21\xff\x0bNETSCAPE2.0\x03\x01\0\0\0",1,19,o);}
  fread(im,3,W*H,i);fclose(i);static int ct[32768],id[32768];memset(ct,0,sizeof ct);
#define K(p) ((p)[0]>>3<<10|(p)[1]>>3<<5|(p)[2]>>3)
  for(int k=0;k<W*H;k++)if(f==3||memcmp(im+k*3,was+k*3,3))ct[K(im+k*3)]++;
  int pal[255],n=0;while(n<255){int b=0;for(int k=1;k<32768;k++)if(ct[k]>ct[b])b=k;if(ct[b]<=0)break;pal[n]=b;id[b]=n++;ct[b]=-ct[b];}   // the most used 255; the rest take their nearest
  for(int k=0;k<32768;k++)if(ct[k]>0){int b=1<<30;for(int j=0;j<n;j++){int x=(k>>10)-(pal[j]>>10),y=(k>>5&31)-(pal[j]>>5&31),z=(k&31)-(pal[j]&31),e=2*x*x+4*y*y+z*z;if(e<b){b=e;id[k]=j;}}}
  for(int k=0;k<W*H;k++)ix[k]=f==3||memcmp(im+k*3,was+k*3,3)?id[K(im+k*3)]:255;
  fwrite("\x21\xf9\x04\x05",1,4,o);w16(d);fputc(255,o);fputc(0,o);fputc(0x2c,o);w16(0);w16(0);w16(W);w16(H);fputc(0x87,o);
  for(int j=0;j<256;j++){int p=j<n?pal[j]:0;fputc((p>>10)*255/31,o);fputc((p>>5&31)*255/31,o);fputc((p&31)*255/31,o);}
  lzw(ix,W*H);memcpy(was,im,W*H*3);}
 fputc(0x3b,o);fclose(o);return 0;}
