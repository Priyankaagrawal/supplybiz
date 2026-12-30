export const BANNER_MAX_BYTES=5*1024*1024;
/** Bound multipart buffering before parsing; do not trust Content-Length alone. */
export async function readBannerForm(request:Request):Promise<FormData>{
 const max=BANNER_MAX_BYTES+16384,declared=Number(request.headers.get('content-length')??0);
 if(declared>max)throw new RangeError('Banner form too large');
 const reader=request.body?.getReader();if(!reader)throw new TypeError('Missing form');
 const chunks:Uint8Array[]=[];let size=0;
 try{while(true){const {done,value}=await reader.read();if(done)break;size+=value.length;if(size>max){await reader.cancel();throw new RangeError('Banner form too large');}chunks.push(value);}}
 finally{reader.releaseLock();}
 return new Response(Buffer.concat(chunks),{headers:{'Content-Type':request.headers.get('content-type')??''}}).formData();
}
export function bannerSlot(value:string):value is 'WELCOME'|'PROMOTION'{return value==='WELCOME'||value==='PROMOTION';}
