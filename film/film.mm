#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <vector>
#include <cstdio>
#include <cstdlib>
#include <chrono>
using namespace std;
constexpr int W=1920,H=1080;
const MTLPixelFormat hdr=MTLPixelFormatRGBA16Float,sdr=MTLPixelFormatBGRA8Unorm;
int main(int argc,char**argv){@autoreleasepool{
 auto device=MTLCreateSystemDefaultDevice();
 auto queue=[device newCommandQueue];
 NSError *e=nil;
 auto code=[NSString stringWithContentsOfFile:@"art.metal" encoding:NSUTF8StringEncoding error:&e];
 auto lib=[device newLibraryWithSource:code options:nil error:&e];
 if(!lib){NSLog(@"%@",e);return 2;}
 auto pipeline=[&](NSString*vert,NSString*frag,bool blend,MTLPixelFormat pix){
  MTLRenderPipelineDescriptor* d=[MTLRenderPipelineDescriptor new];
  d.vertexFunction=[lib newFunctionWithName:vert];d.fragmentFunction=[lib newFunctionWithName:frag];
  auto att=d.colorAttachments[0];att.pixelFormat=pix;
  if(blend){att.blendingEnabled=YES;att.sourceRGBBlendFactor=MTLBlendFactorOne;att.destinationRGBBlendFactor=MTLBlendFactorOne;att.sourceAlphaBlendFactor=MTLBlendFactorOne;att.destinationAlphaBlendFactor=MTLBlendFactorOne;}
  NSError* err=nil;auto pipeline=[device newRenderPipelineStateWithDescriptor:d error:&err];if(!pipeline){NSLog(@"%@",err);exit(1);}return pipeline;
 };
 auto particles=pipeline(@"dots",@"pixels",true,hdr),text=pipeline(@"letters",@"ink",true,hdr),post=pipeline(@"flat",@"photo",false,sdr);
 auto blur=[device newComputePipelineStateWithFunction:[lib newFunctionWithName:@"blur"] error:&e];
 auto tex=[&](int w,int h,MTLPixelFormat fmt,bool shared=false){
   auto ds=[MTLTextureDescriptor texture2DDescriptorWithPixelFormat:fmt width:w height:h mipmapped:NO];
   ds.storageMode=shared?MTLStorageModeShared:MTLStorageModePrivate;
   ds.usage=MTLTextureUsageRenderTarget|MTLTextureUsageShaderRead|MTLTextureUsageShaderWrite;
   return [device newTextureWithDescriptor:ds];
 };
 auto atlas=tex(4096,4096,MTLPixelFormatR8Unorm,true);
 auto at=[NSData dataWithContentsOfFile:@"atlas.bin"];
 [atlas replaceRegion:MTLRegionMake2D(0,0,4096,4096) mipmapLevel:0 withBytes:at.bytes bytesPerRow:4096];
 id<MTLTexture> buf[7];
 for(int i=0;i<=5;i++)buf[i]=tex(W>>i,H>>i,hdr);buf[6]=tex(W,H,hdr);
 auto taps=[NSData dataWithContentsOfFile:@"activity.bin"];
 if(!taps || at.length!=4096*4096){fprintf(stderr,"Run node score.cjs first.\n");return 1;}
 auto activity=[device newBufferWithBytes:taps.bytes length:taps.length options:MTLResourceStorageModeShared];
 auto content=[NSData dataWithContentsOfFile:@"score.bin"];
 auto data=[device newBufferWithBytes:content.bytes length:content.length options:MTLResourceStorageModeShared];
 float *nums=(float*)data.contents;vector<int> offsets,frames;
 for(int i=0;i<content.length/4;){offsets.push_back(i);i+=16+int(nums[i+12])*16;}
 if(offsets.size()*1456*4!=taps.length){fprintf(stderr,"Analysis length mismatch.\n");return 2;}
 if(argc==1){for(int i=0;i<offsets.size();i++)frames.push_back(i);}
 else{for(int i=1;i<argc;i++)frames.push_back(min((int)offsets.size()-1,int(atof(argv[i])*60+.5)));}
 constexpr int count=4;
 id<MTLBuffer> raw[count];id<MTLCommandBuffer> cmds[count];
 for(int i=0;i<count;i++)raw[i]=[device newBufferWithLength:W*H*4 options:MTLResourceStorageModeShared];
 auto target=tex(W,H,sdr);
 auto t=chrono::steady_clock::now();
 for(int i=0;i<frames.size()+count;i++){@autoreleasepool{
   int index=i%count;
   if(i>=count){
    [cmds[index] waitUntilCompleted];if(cmds[index].error){NSLog(@"%@",cmds[index].error);return 2;}
    if(fwrite(raw[index].contents,1,W*H*4,stdout)!=W*H*4)return 3;
   }
   if(i>=frames.size())continue;
   auto cm=[queue commandBuffer];cmds[index]=cm;
   int off=offsets[frames[i]],ng=int(nums[off+12]);
   auto pass=[&](id<MTLTexture> surface,id<MTLRenderPipelineState> pipe){
    auto rp=[MTLRenderPassDescriptor renderPassDescriptor];
    auto rgb=rp.colorAttachments[0];rgb.texture=surface;rgb.loadAction=MTLLoadActionClear;rgb.clearColor=MTLClearColorMake(0,0,0,0);rgb.storeAction=MTLStoreActionStore;
    auto en=[cm renderCommandEncoderWithDescriptor:rp];[en setRenderPipelineState:pipe];return en;
   };
   auto enc=pass(buf[0],particles);
   [enc setVertexBuffer:activity offset:frames[i]*1456*4 atIndex:1];
   [enc setVertexBuffer:data offset:off*4 atIndex:0];
   [enc drawPrimitives:MTLPrimitiveTypePoint vertexStart:0 vertexCount:393216];[enc endEncoding];
   auto gl=pass(buf[6],text);
   [gl setVertexBuffer:data offset:(off+16)*4 atIndex:0];[gl setFragmentTexture:atlas atIndex:0];
   [gl drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:ng*6];[gl endEncoding];
   auto bl=[cm computeCommandEncoder];[bl setComputePipelineState:blur];
   for(int s=1;s<6;s++){
    [bl setTexture:buf[s-1] atIndex:0];[bl setTexture:buf[s] atIndex:1];
    [bl dispatchThreads:MTLSizeMake(W>>s,H>>s,1) threadsPerThreadgroup:MTLSizeMake(16,16,1)];
    [bl memoryBarrierWithScope:MTLBarrierScopeTextures];
   }
   [bl endEncoding];
   auto pe=pass(target,post);
   [pe setFragmentBuffer:activity offset:frames[i]*1456*4 atIndex:1];
   [pe setFragmentBuffer:data offset:off*4 atIndex:0];for(int k=0;k<7;k++) [pe setFragmentTexture:buf[k] atIndex:k];
   [pe drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:3];[pe endEncoding];
   auto out=[cm blitCommandEncoder];
   [out copyFromTexture:target sourceSlice:0 sourceLevel:0 sourceOrigin:MTLOriginMake(0,0,0) sourceSize:MTLSizeMake(W,H,1) toBuffer:raw[index] destinationOffset:0 destinationBytesPerRow:W*4 destinationBytesPerImage:W*H*4];
   [out endEncoding];[cm commit];
   if(i%180==0)fprintf(stderr,"%d/%lu  %.1fs\n",i,frames.size(),chrono::duration<double>(chrono::steady_clock::now()-t).count());
 }}
 fprintf(stderr,"done %.2fs\n",chrono::duration<double>(chrono::steady_clock::now()-t).count());
}}
