// headless run on any libretro GBA core: run core rom frames [-p prefix -s f1,f2,.. pictures as PPM] [-a out.wav] [-m] (engine numbers of every frame)
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <stdbool.h>
#include <dlfcn.h>
struct game{const char*path;const void*data;size_t size;const char*meta;};
struct av{unsigned bw,bh,mw,mh;float asp;double fps,rate;};
struct desc{uint64_t flags;uint8_t*ptr;size_t offset,start,select,disconnect,len;const char*space;};struct map{const struct desc*d;unsigned n;};static uint8_t*work;
static unsigned W,H;static int fmt;static uint8_t rgb[512*512*3];static int16_t*au;static size_t na,ca;
static bool env(unsigned c,void*d){switch(c&0xffff){case 36:{struct map*m=d;for(unsigned i=0;i<m->n;i++)if(m->d[i].start==0x02000000)work=m->d[i].ptr;return true;}case 10:fmt=*(int*)d;return true;case 9:case 31:*(const char**)d="/tmp";return true;case 3:*(bool*)d=true;return true;}return false;}
static void vid(const void*p,unsigned w,unsigned h,size_t s){if(!p)return;W=w;H=h;uint8_t*o=rgb;for(unsigned y=0;y<h;y++)for(unsigned x=0;x<w;x++){const uint8_t*r=(const uint8_t*)p+y*s;int R,G,B;
 if(fmt==1){uint32_t v=((uint32_t*)r)[x];R=v>>16&255;G=v>>8&255;B=v&255;}else if(fmt==2){uint16_t v=((uint16_t*)r)[x];R=(v>>11)*255/31;G=(v>>6&31)*255/31;B=(v&31)*255/31;}else{uint16_t v=((uint16_t*)r)[x];R=(v>>10&31)*255/31;G=(v>>5&31)*255/31;B=(v&31)*255/31;}*o++=R;*o++=G;*o++=B;}}
static size_t aub(const int16_t*d,size_t n){if(na+n*2>ca){ca=(na+n*2)*2;au=realloc(au,ca*2);}memcpy(au+na,d,n*4);na+=n*2;return n;}
static void aus(int16_t l,int16_t r){int16_t d[2]={l,r};aub(d,1);}
static void pol(void){}static int16_t inp(unsigned a,unsigned b,unsigned c,unsigned d){return 0;}
int main(int c,char**v){if(c<4)return 2;void*h=dlopen(v[1],RTLD_NOW);if(!h){puts(dlerror());return 1;}
#define F(r,n,...) r(*n)(__VA_ARGS__)=(r(*)(__VA_ARGS__))dlsym(h,"retro_" #n)
 F(void,set_environment,void*);F(void,set_video_refresh,void*);F(void,set_audio_sample,void*);F(void,set_audio_sample_batch,void*);F(void,set_input_poll,void*);F(void,set_input_state,void*);F(void,init,void);F(bool,load_game,struct game*);F(void,run,void);F(void,get_system_av_info,struct av*);F(void*,get_memory_data,unsigned);F(size_t,get_memory_size,unsigned);
 set_environment(env);set_video_refresh(vid);set_audio_sample(aus);set_audio_sample_batch(aub);set_input_poll(pol);set_input_state(inp);init();
 FILE*f=fopen(v[2],"rb");if(!f)return 1;fseek(f,0,2);long n=ftell(f);rewind(f);void*b=malloc(n);fread(b,1,n,f);fclose(f);struct game g={v[2],b,n,0};if(!load_game(&g)){puts("load failed");return 1;}
 int N=atoi(v[3]),m=0,wo=-1,wn=0;char*s=0,*pre="/tmp/f",*aw=0;for(int i=4;i<c;i++){if(!strcmp(v[i],"-m"))m=1;else if(!strcmp(v[i],"-s"))s=v[++i];else if(!strcmp(v[i],"-p"))pre=v[++i];else if(!strcmp(v[i],"-a"))aw=v[++i];else if(!strcmp(v[i],"-w")){wo=strtol(v[++i],0,0);wn=atoi(v[++i]);}}
 for(int k=0;k<N;k++){run();if(m){uint8_t*w=work;if(!w)w=get_memory_data(2);if(!w){puts("no work RAM");return 1;}int32_t*q=(int32_t*)(w+0x3ffc0);printf("%d %d %d %d %d %d %d\n",k,q[0],q[1],q[2],q[3],q[4],q[5]);}
  if(wo>=0&&work){int32_t*q=(int32_t*)(work+0x3ffc0);printf("%d %d",k,q[2]);for(int i=0;i<wn;i++)printf(" %d",*(int32_t*)(work+wo+i*4));puts("");}
  if(s)for(char*t=s;*t;){int q=strtol(t,&t,10);if(q==k){char nm[1024];snprintf(nm,1024,"%s%05d.ppm",pre,k);FILE*o=fopen(nm,"wb");fprintf(o,"P6 %u %u 255\n",W,H);fwrite(rgb,3,W*H,o);fclose(o);}if(*t)t++;}}
 struct av a;get_system_av_info(&a);if(aw){FILE*o=fopen(aw,"wb");uint32_t d=na*2,r=a.rate+.5,x;uint16_t z;fwrite("RIFF",1,4,o);x=36+d;fwrite(&x,4,1,o);fwrite("WAVEfmt ",1,8,o);x=16;fwrite(&x,4,1,o);z=1;fwrite(&z,2,1,o);z=2;fwrite(&z,2,1,o);fwrite(&r,4,1,o);x=r*4;fwrite(&x,4,1,o);z=4;fwrite(&z,2,1,o);z=16;fwrite(&z,2,1,o);fwrite("data",1,4,o);fwrite(&d,4,1,o);fwrite(au,2,na,o);fclose(o);}
 return 0;}
