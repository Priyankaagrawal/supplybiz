import { createHash } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import { resolve } from 'node:path';
import { BannerSlot, CategoryBannerImage } from './category-banners.dto';

// Original approved preview PNGs are retained unchanged. Clients display these regions.
const defaults: Record<string,{file:string;welcome:number[];promotion:number[];description:string}> = {
 MILK:{file:'milk.png',welcome:[670,323,434,442],promotion:[18,894,1086,457],description:'Fresh Milk. Smooth Business.'},
 DAIRY_PRODUCTS:{file:'dairy.png',welcome:[650,354,454,420],promotion:[18,916,1086,435],description:'Quality Dairy. Simple Management.'},
 WATER_CANS:{file:'water.png',welcome:[672,357,432,450],promotion:[18,936,1086,432],description:'Every Can. Every Delivery.'},
 TIFFIN:{file:'tiffin.png',welcome:[650,313,454,462],promotion:[18,897,1086,474],description:'Fresh Meals. Orders Made Easy.'},
 LAUNDRY:{file:'laundry.png',welcome:[670,352,429,453],promotion:[23,921,1076,444],description:'Fresh Laundry. Organised Orders.'},
};
const files=new Map<string,Promise<{revision:string;width:number;height:number}>>();
export function defaultBannerPath(code:string):string|null {
 const item=defaults[code];return item?resolve(__dirname,'../../../assets/category-banners',item.file):null;
}
export async function defaultBanner(code:string,name:string,slot:BannerSlot):Promise<CategoryBannerImage|null> {
 const item=defaults[code],path=defaultBannerPath(code);if(!item||!path)return null;
 let info=files.get(path);
 if(!info){info=readFile(path).then(data=>({revision:createHash('sha256').update(data).digest('hex'),width:data.readUInt32BE(16),height:data.readUInt32BE(20)}));files.set(path,info);info.catch(()=>files.delete(path));}
 const meta=await info,region=slot==='WELCOME'?item.welcome:item.promotion;
 const [x,y,width,height]=region;
 return {source:'DEFAULT',...meta,crop:{x,y,width,height},altText:slot==='WELCOME'?`${name} business artwork`:`${item.description} Manage orders, track deliveries, customers and reports.`};
}
