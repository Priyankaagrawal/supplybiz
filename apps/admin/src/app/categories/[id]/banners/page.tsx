import { randomUUID } from 'node:crypto';
import { cookies } from 'next/headers';
import { redirect, unstable_rethrow } from 'next/navigation';
import Link from 'next/link';
import { AdminPageHeader } from '../../../admin-ui';
import { api } from '../../../../lib/api';
import { csrf } from '../../../../lib/security';
import { contentSignature } from '../../../../lib/content';
import type { components } from '../../../../../../../packages/ts-client/src/generated/openapi';
export const dynamic='force-dynamic';
type Banner=components['schemas']['CategoryBanner'];
function Hidden({token,id,slot,action}:{token:string;id:string;slot:string;action:string}){
 const key=randomUUID();return <><input type="hidden" name="csrf" value={csrf(token)}/><input type="hidden" name="key" value={key}/><input type="hidden" name="slot" value={slot}/><input type="hidden" name="action" value={action}/><input type="hidden" name="signature" value={contentSignature(token,`banner:${id}:${slot}:${action}`,key)}/></>;
}
function Slot({banner,token,id}:{banner:Banner;token:string;id:string}){
 const image=banner.image,slot=banner.slot,action=`/categories/${id}/banners/save`;
 return <section className="grid content-start gap-4 rounded-2xl border border-brand-outline bg-white p-4 sm:p-5">
 <div className="flex flex-wrap items-center justify-between gap-2"><h2 className="text-lg font-extrabold">{slot==='WELCOME'?'Welcome artwork':'Promotion banner'}</h2><span className="rounded-full bg-brand-peach px-3 py-1 text-sm font-semibold">{banner.active?'Active':'Off'} · {image?.source==='UPLOAD'?'Uploaded':image?'Default':'No image'}</span></div>
 {image?<svg className="h-52 w-full rounded-xl bg-[#FFF5EC]" role="img" aria-label={image.altText} viewBox={`${image.crop.x} ${image.crop.y} ${image.crop.width} ${image.crop.height}`}><image href={`/categories/${id}/banners/image?slot=${slot}&revision=${image.revision}`} width={image.width} height={image.height}/></svg>:<p className="rounded-xl bg-brand-peach p-4">No default image for this category. Upload one below.</p>}
 <p className="text-sm text-slate-600">{slot==='WELCOME'?'Upload category artwork, ideally square or portrait. The shop name and greeting stay live in the app.':'Upload a wide banner, ideally 1200 × 450. Include any promotional text in the image.'} JPG or PNG, up to 5 MB.</p>
 <form action={action} method="post" encType="multipart/form-data" className="grid gap-3">
 <Hidden token={token} id={id} slot={slot} action="upload"/>
 <label htmlFor={`${slot}-file`} className="font-bold">Replace image</label><input id={`${slot}-file`} name="file" type="file" required accept="image/png,image/jpeg" className="min-h-12 max-w-full rounded border p-2"/>
 <label htmlFor={`${slot}-upload-alt`} className="font-bold">Image description</label><input id={`${slot}-upload-alt`} name="altText" required maxLength={200} defaultValue={image?.altText??'Category dashboard banner'} className="min-h-12 rounded border p-2"/>
 <button className="min-h-12 rounded-xl bg-brand-strong px-5 py-2 font-bold text-white">Upload image</button>
 </form>
 <form action={action} method="post" className="grid gap-3 border-t pt-4"><Hidden token={token} id={id} slot={slot} action="settings"/>
 <label className="flex min-h-12 items-center gap-3"><input type="checkbox" name="active" defaultChecked={banner.active} className="h-5 w-5"/>Show this {slot==='WELCOME'?'artwork':'banner'} on the dashboard</label>
 <label htmlFor={`${slot}-alt`} className="font-bold">Image description</label><input id={`${slot}-alt`} name="altText" required maxLength={200} defaultValue={image?.altText??'Category dashboard banner'} className="min-h-12 rounded border p-2"/>
 <button className="min-h-12 rounded-xl border border-brand-strong px-5 py-2 font-bold text-brand-strong">Save settings</button></form>
 {banner.hasDefault&&<form action={action} method="post"><Hidden token={token} id={id} slot={slot} action="reset"/><button className="min-h-12 underline">Restore approved default</button></form>}
 </section>;
}
export default async function Banners({params,searchParams}:{params:Promise<{id:string}>;searchParams:Promise<{result?:string}>}){
 const token=(await cookies()).get('sb_admin')?.value;if(!token)redirect('/login');
 const {id}=await params;if(!/^[a-f0-9-]{36}$/.test(id))return <p role="alert">Invalid category.</p>;
 const client=api(token);
 try{
  const me=await client.GET('/api/v1/admin/auth/me');if(me.response.status===401)redirect('/login?error=expired');
  if(!me.data?.permissions.includes('categories.manage'))return <p role="alert">You do not have permission to manage category banners.</p>;
  const result=await client.GET('/api/v1/admin/categories/{id}/banners',{params:{path:{id}}});
  if(!result.data)return <p role="alert">Could not load category banners. Reload to try again.</p>;
  const query=await searchParams;
  return <><Link href="/categories" className="inline-flex min-h-12 items-center underline">Categories</Link><AdminPageHeader title={`${result.data.categoryName} dashboard banners`}/>
  <p className="my-4">These images apply to vendors registered in this category. Shop names, greetings and business data remain dynamic. Restoring a default also switches it on.</p>
  {query.result==='saved'&&<p role="status" className="my-3 rounded-xl bg-green-50 p-3">Banner saved. Vendors will see it when the dashboard refreshes.</p>}
  <div className="grid gap-5 lg:grid-cols-2">{result.data.banners.map(banner=><Slot key={banner.slot} banner={banner} id={id} token={token}/>)}</div></>;
 }catch(error){unstable_rethrow(error);return <p role="alert">Banner service unavailable. Return to Categories and retry.</p>;}
}
