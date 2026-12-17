#include <cmath>
#include <algorithm>
#include <cstring>
using namespace std;
struct Vec {
 float x,y,z;
 Vec operator+(Vec b)const{return {x+b.x,y+b.y,z+b.z};}
 Vec operator-(Vec b)const{return {x-b.x,y-b.y,z-b.z};}
 Vec operator*(float s)const{return {x*s,y*s,z*s};}
 Vec operator/(Vec b)const{return {x/b.x,y/b.y,z/b.z};}
 float dot(Vec b)const{return x*b.x+y*b.y+z*b.z;}
 Vec normal() const {return *this*(1.f/sqrt(dot(*this)));}
 float &operator[](int i){return (&x)[i];}
};
extern "C" void draw(int w, int h, float f,Vec* camera,int count, float* rows,float* depth,Vec* image) {
 const Vec eye=camera[0],right=camera[1],down=camera[2],fwd=camera[3],sun=Vec{-.5f,1.f,.45f}.normal(),haze={204,233,255};
 for(int y=0;y<h;y++)for(int x=0;x<w;x++){
  int i=y*w+x;
  depth[i]=1e8;
  float t=clamp(.17f+(fwd+down*((y-h*.5f)/f)).y*1.6f,0.f,1.f);
  image[i]=haze*(1-t)+Vec{77,162,243}*t;
 }
 for(int n=0;n<count;n++,rows+=20){
  int type=rows[0]; bool neon=rows[1];
  Vec c={rows[2],rows[3],rows[4]},axis[3],rad={rows[14]*.5f,rows[15]*.5f,rows[16]*.5f},color={rows[17],rows[18],rows[19]};
  Vec v0,vx,vy,p;
  for(int j=0;j<3;j++){
   axis[j]={rows[5+j],rows[8+j],rows[11+j]};
   v0[j]=axis[j].dot(fwd)/rad[j];
   vx[j]=axis[j].dot(right)/rad[j]; vy[j]=axis[j].dot(down)/rad[j];
   p[j]=axis[j].dot(eye-c)/rad[j];
  }
  bool skip=false;
  for(Vec axisPlane:{right*f+fwd*(w*.5f),right*(-f)+fwd*(w*.5f),down*f+fwd*(h*.5f),down*(-f)+fwd*(h*.5f),fwd}){
   float far=(c-eye).dot(axisPlane);
   for(int j=0;j<3;j++)far+=abs(axisPlane.dot(axis[j]))*rad[j];
   if(far<0){skip=true;break;}
  }
  if(skip)continue;
  Vec coords[8];
  float xmin=w,xmax=0,ymin=h,ymax=0; bool front=false,behind=false;
  for(int k=0;k<8;k++){
   Vec q=c-eye;
   for(int j=0;j<3;j++)q=q+axis[j]*((k&(1<<j))?rad[j]:-rad[j]);
   float z=q.dot(fwd); coords[k]={q.dot(right),q.dot(down),z};
   if(z<.1f){behind=true;continue;}
   front=true;
   float x=w*.5f+q.dot(right)*f/z,y=h*.5f+q.dot(down)*f/z;
   xmin=min(xmin,x);xmax=max(xmax,x);
   ymin=min(ymin,y);ymax=max(ymax,y);
  }
  if(!front) continue;
  if(behind) for(int k=0;k<8;k++) if(coords[k].z<.1f){
   for(int j=0;j<3;j++){
    Vec a=coords[k],b=coords[k^(1<<j)];
    if(b.z<.1f) continue;
    Vec q=a+(b-a)*((.1f-a.z)/(b.z-a.z));
    float x=w*.5f+q.x*f*10,y=h*.5f+q.y*f*10;
    xmin=min(xmin,x);xmax=max(xmax,x);
    ymin=min(ymin,y);ymax=max(ymax,y);
   }
  }
  int xl=max(0,(int)xmin),xh=min(w,(int)xmax+1),yl=max(0,(int)ymin),yh=min(h,(int)ymax+1);
  for(int y=yl;y<yh;y++){
   Vec base=v0+vy*((y+.5f-h*.5f)/f);
   for(int x=xl;x<xh;x++){
    int i=y*w+x;
    Vec d=base+vx*((x+.5f-w*.5f)/f);
    Vec N{};
    float t=-1e8,far=depth[i];
    int a=-1;
    if(type==1 || type==2){
     Vec o=p,r=d;
     if(type==2){o.x=r.x=0;}
     float A=r.dot(r),B=r.dot(o),C=o.dot(o)-1,D=B*B-A*C;
     if(D<0 || A<1e-14f) continue;
     t=(-B-sqrt(D))/A;
     far=min(far,(-B+sqrt(D))/A);
     Vec local=(o+r*t)/rad;
     N=(axis[0]*local.x+axis[1]*local.y+axis[2]*local.z).normal();
    }
    for(int j=0;j<(type==0?3:type==2?1:0);j++){
     float inv=1.f/(d[j]==0?1e-16f:d[j]),mid=-p[j]*inv,dt=abs(inv);
     if(mid-dt>t){t=mid-dt;a=j;}
     far=min(far,mid+dt);
    }
    if(t>=far || t<.1f) continue;
    if(a>=0) N=axis[a]*(d[a]>0?-1.f:1.f);
    float diffuse=max(0.f,sun.dot(N));
    float brightness=neon?1.12f:.76f+.32f*diffuse+.05f*N.y;
    float mist=1.f-exp(-.00175f*t);
    image[i]=color*(brightness*(1-mist))+haze*mist;
    depth[i]=t;
   }
  }
 }
}
