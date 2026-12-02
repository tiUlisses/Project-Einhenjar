/* Raster ortografico com z-buffer. Cada face traz tres vertices e sua cor sRGB. */
#include <stdint.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
typedef struct {float p[9]; uint8_t col[4];} Face;
void raster(const Face *faces, int count, uint8_t *out, float *depth, int w, int h,
            float yaw, float pitch, float scale, float ox, float oy, float fx,float fy,float fz, int portrait) {
    float cy=cosf(yaw),sy=sinf(yaw),ce=cosf(pitch),se=sinf(pitch);
    for(int f=0;f<count;f++){
        float u[3],v[3],z[3],raw[3][3];
        for(int k=0;k<3;k++){
            const float *p=faces[f].p+3*k;
            float x=p[0]-fx,y=p[1]-fy,d=p[2]-fz;
            float horizontal=cy*x-sy*d,front=sy*x+cy*d;
            u[k]=ox+scale*horizontal; v[k]=oy-scale*(ce*y-se*front); z[k]=ce*front+se*y;
            raw[k][0]=horizontal;raw[k][1]=y;raw[k][2]=front;
        }
        float det=(v[1]-v[2])*(u[0]-u[2])+(u[2]-u[1])*(v[0]-v[2]);
        if(fabsf(det)<.00005f)continue;
        int xl=fmaxf(0,floorf(fminf(u[0],fminf(u[1],u[2])))),xr=fminf(w-1,ceilf(fmaxf(u[0],fmaxf(u[1],u[2]))));
        int yt=fmaxf(0,floorf(fminf(v[0],fminf(v[1],v[2])))),yb=fminf(h-1,ceilf(fmaxf(v[0],fmaxf(v[1],v[2]))));
        if(xr<xl || yb<yt)continue;
        float a[3],b[3];for(int j=0;j<3;j++){a[j]=raw[1][j]-raw[0][j];b[j]=raw[2][j]-raw[0][j];}
        float nx=a[1]*b[2]-a[2]*b[1],ny=a[2]*b[0]-a[0]*b[2],nz=a[0]*b[1]-a[1]*b[0];
        float len=sqrtf(nx*nx+ny*ny+nz*nz);if(len<1e-8f)continue;
        if(ny*se+nz*ce<0)len=-len;
        float l=(-.54f*nx+.76f*ny+.35f*nz)/len;
        float gain=portrait ? (l<-.28f?.66f:l<.05f?.80f:l<.44f?.94f:l<.77f?1.04f:1.16f) : .83f+.24f*fmaxf(-.45f,l);
        uint8_t c[4]; for(int j=0;j<3;j++)c[j]=(uint8_t)fminf(255,(float)faces[f].col[j]*gain);c[3]=255;
        for(int y=yt;y<=yb;y++)for(int x=xl;x<=xr;x++){
            float s=((v[1]-v[2])*(x+.5f-u[2])+(u[2]-u[1])*(y+.5f-v[2]))/det;
            float t=((v[2]-v[0])*(x+.5f-u[2])+(u[0]-u[2])*(y+.5f-v[2]))/det;
            float r=1-s-t;if(s<-.00001f||t<-.00001f||r<-.00001f)continue;
            int i=y*w+x;float d=s*z[0]+t*z[1]+r*z[2];if(d<depth[i])continue;
            depth[i]=d;memcpy(out+4*i,c,4);
        }
    }
}
