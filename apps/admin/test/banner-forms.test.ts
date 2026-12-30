import assert from 'node:assert/strict';
import { test } from 'node:test';
import { bannerSlot, BANNER_MAX_BYTES, readBannerForm } from '../src/lib/banner-forms';
void test('T-227 banner multipart parsing retains the selected image and fields',async()=>{
 const body=new FormData();body.set('slot','WELCOME');body.set('file',new File(['synthetic-image'],'sample.png',{type:'image/png'}));
 const form=await readBannerForm(new Request('http://localhost/categories/test',{method:'POST',body}));
 assert.equal(form.get('slot'),'WELCOME');assert.equal((form.get('file') as File).name,'sample.png');assert.equal(await (form.get('file') as File).text(),'synthetic-image');
});
void test('T-227 oversized declared or streamed bodies are rejected before parsing',async()=>{
 await assert.rejects(readBannerForm(new Request('http://localhost',{method:'POST',headers:{'content-length':String(BANNER_MAX_BYTES+20000)},body:'small'})),RangeError);
 let canceled=false;
 const stream=new ReadableStream<Uint8Array>({pull(controller){controller.enqueue(new Uint8Array(1024*1024));},cancel(){canceled=true;}});
 const request=new Response(stream,{headers:{'content-type':'multipart/form-data; boundary=synthetic'}});
 await assert.rejects(readBannerForm(request as unknown as Request),RangeError);assert.equal(canceled,true);
});
void test('T-227 only the two declared slots can select a banner route',()=>{
 assert.equal(bannerSlot('WELCOME'),true);assert.equal(bannerSlot('PROMOTION'),true);
 for(const input of ['','../../media','welcome','KYC_DOC','PROMOTION/content'])assert.equal(bannerSlot(input),false);
});
