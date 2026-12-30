import { NextRequest, NextResponse } from 'next/server';
import { api } from '../../../../../lib/api';
import { adminOrigin, validCsrf } from '../../../../../lib/security';
import { validContentKey } from '../../../../../lib/content';
import { bannerSlot, BANNER_MAX_BYTES, readBannerForm } from '../../../../../lib/banner-forms';
export async function POST(request:NextRequest,{params}:{params:Promise<{id:string}>}):Promise<NextResponse>{
 const origin=adminOrigin(),token=request.cookies.get('sb_admin')?.value;
 if(!token)return new NextResponse('Sign in to manage banners.',{status:401});
 if(request.headers.get('origin')!==origin)return new NextResponse('Invalid request origin.',{status:403});
 const {id}=await params;if(!/^[a-f0-9-]{36}$/.test(id))return new NextResponse('Invalid category.',{status:400});
 let form:FormData;try{form=await readBannerForm(request);}catch(e){return new NextResponse(e instanceof RangeError?'Image is too large. Maximum 5 MB.':'Invalid banner form.',{status:e instanceof RangeError?413:400});}
 if(!validCsrf(String(form.get('csrf')??''),token))return new NextResponse('Expired form. Reload the banner page.',{status:403});
 const slot=String(form.get('slot')??''),action=String(form.get('action')??''),key=String(form.get('key')??'');
 if(!bannerSlot(slot)||!['upload','settings','reset'].includes(action)||!validContentKey(token,`banner:${id}:${slot}:${action}`,key,String(form.get('signature')??'')))return new NextResponse('Invalid banner form.',{status:400});
 const altText=action==='reset'?'Default dashboard banner':String(form.get('altText')??'').trim();
 if(!altText||altText.length>200)return new NextResponse('Add an image description up to 200 characters.',{status:400});
 const header={'Idempotency-Key':key,'X-CSRF-Token':request.cookies.get('sb_csrf')?.value??''};
 try{
  let success=false,status=503;
  if(action==='upload'){
   const file=form.get('file');if(!(file instanceof File)||!file.size||file.size>BANNER_MAX_BYTES||!['image/png','image/jpeg'].includes(file.type))return new NextResponse('Choose a JPG or PNG up to 5 MB.',{status:400});
   const upload=new FormData();upload.set('file',file);upload.set('purpose','CATEGORY_BANNER');
   const result=await api(token).POST('/api/v1/admin/categories/{id}/banners/{slot}',{params:{path:{id,slot},query:{altText},header},body:{file:file.name,purpose:'CATEGORY_BANNER'},bodySerializer:()=>upload});
   success=!!result.data;status=result.response.status;
  }else{
   const result=await api(token).PUT('/api/v1/admin/categories/{id}/banners/{slot}',{params:{path:{id,slot},header},body:{active:action==='reset'||form.get('active')==='on',useDefault:action==='reset',altText}});
   success=!!result.data;status=result.response.status;
  }
  if(status===401)return NextResponse.redirect(new URL('/login?error=expired',origin),303);
  if(success)return NextResponse.redirect(new URL(`/categories/${id}/banners?result=saved`,origin),303);
  return new NextResponse('Banner could not be saved. Check your permission, image and fields, then go back and retry.',{status});
 }catch{return new NextResponse('Service unavailable. Go back and retry the same form and image; the request may already have saved.',{status:503});}
}
