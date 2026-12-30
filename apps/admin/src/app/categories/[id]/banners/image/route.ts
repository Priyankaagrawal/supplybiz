import { NextRequest, NextResponse } from 'next/server';
import { api } from '../../../../../lib/api';
import { bannerSlot } from '../../../../../lib/banner-forms';
export async function GET(request:NextRequest,{params}:{params:Promise<{id:string}>}):Promise<NextResponse>{
 const token=request.cookies.get('sb_admin')?.value;if(!token)return new NextResponse(null,{status:401});
 const {id}=await params,slot=request.nextUrl.searchParams.get('slot')??'',revision=request.nextUrl.searchParams.get('revision')??'';
 if(!/^[a-f0-9-]{36}$/.test(id)||!bannerSlot(slot)||!/^[a-f0-9]{64}$/.test(revision))return new NextResponse(null,{status:400});
 try{
  const result=await api(token).GET('/api/v1/admin/categories/{id}/banners/{slot}/content',{params:{path:{id,slot},query:{revision}},parseAs:'arrayBuffer'});
  if(!result.data)return new NextResponse(null,{status:result.response.status});
  const mime=result.response.headers.get('content-type')?.split(';')[0];
  if(!mime||!['image/png','image/jpeg'].includes(mime)||result.data.byteLength>5*1024*1024)return new NextResponse(null,{status:502});
  return new NextResponse(result.data,{headers:{'Content-Type':mime,'Cache-Control':'no-store','X-Content-Type-Options':'nosniff','Content-Security-Policy':"default-src 'none'; sandbox"}});
 }catch{return new NextResponse(null,{status:503});}
}
