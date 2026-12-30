import { BadRequestException, ConflictException, ForbiddenException, HttpException, Injectable, NotFoundException, PayloadTooLargeException, ServiceUnavailableException, StreamableFile, UnprocessableEntityException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Prisma } from '@prisma/client';
import { createHash, randomUUID } from 'node:crypto';
import { constants } from 'node:fs';
import { open, readFile, unlink, writeFile } from 'node:fs/promises';
import { join } from 'node:path';
import { Request } from 'express';
import sharp from 'sharp';
import { z } from 'zod';
import { PrismaService } from '../../prisma/prisma.service';
import { LocalStorageService } from '../../storage/local-storage.service';
import { windowsPrivateFile } from '../../storage/windows-private-directory';
import { AdminAuthService } from '../admin-auth/admin-auth.service';
import { bearer } from '../admin-auth/admin-auth.controller';
import { receiveUpload } from '../media/multipart';
import { validateMedia } from '../media/media-validation';
import { BANNER_SLOTS, BannerSettingsInput, BannerSlot, CategoryBannerImage, CategoryBannerList } from './category-banners.dto';
import { defaultBanner, defaultBannerPath } from './banner-defaults';

const digest=(v:string|Buffer)=>createHash('sha256').update(v).digest('hex');
const uploadSchema=z.object({file:z.string().regex(/^[a-f0-9-]{36}\.(png|jpg)$/),revision:z.string().regex(/^[a-f0-9]{64}$/),
 mime:z.enum(['image/png','image/jpeg']),size:z.number().int().positive().max(5242880),width:z.number().int().positive(),height:z.number().int().positive()}).strict();
const settingSchema=z.object({active:z.boolean().optional(),altText:z.string().min(1).max(200).optional(),upload:uploadSchema.nullable().optional()}).strict();
const configSchema=z.object({WELCOME:settingSchema.optional(),PROMOTION:settingSchema.optional()}).strict();
type Settings=z.infer<typeof configSchema>;
type Category=Prisma.categoriesGetPayload<Record<string,never>>;
function settings(value:Prisma.JsonValue):Settings {return configSchema.parse(value);}
function slotOf(value:string):BannerSlot {if(!BANNER_SLOTS.includes(value as BannerSlot))throw new BadRequestException({code:'INVALID_BANNER_SLOT'});return value as BannerSlot;}

@Injectable()
export class CategoryBannersService {
 constructor(private readonly db:PrismaService,private readonly auth:AdminAuthService,private readonly storage:LocalStorageService,private readonly config:ConfigService){}
 private async category(id:string,tx:Prisma.TransactionClient=this.db){const row=await tx.categories.findUnique({where:{id}});if(!row)throw new NotFoundException({code:'CATEGORY_NOT_FOUND'});if(row.type!=='SUPPLY')throw new BadRequestException({code:'SUPPLY_CATEGORY_REQUIRED'});return row;}
 private async owned(userId:string){
  const actor=await this.db.users.findUnique({where:{id:userId},include:{roles:true,vendor:true}});
  if(!actor||actor.status!=='ACTIVE'||actor.active_role!=='VENDOR'||!actor.roles.some(r=>r.role==='VENDOR'))throw new ForbiddenException({code:'VENDOR_ROLE_REQUIRED'});
  if(!actor.vendor)throw new NotFoundException({code:'VENDOR_NOT_FOUND'});
  if(actor.vendor.is_suspended)throw new ForbiddenException({code:'VENDOR_SUSPENDED'});
  if(!actor.vendor.category_id)throw new NotFoundException({code:'CATEGORY_REQUIRED'});
  return this.category(actor.vendor.category_id);
 }
 private async image(row:Category,slot:BannerSlot):Promise<CategoryBannerImage|null>{
  const selected=settings(row.dashboard_banners)[slot],upload=selected?.upload;
  if(upload)return {source:'UPLOAD',revision:upload.revision,width:upload.width,height:upload.height,crop:{x:0,y:0,width:upload.width,height:upload.height},altText:selected?.altText??`${row.name_en} dashboard banner`};
  const fallback=await defaultBanner(row.code,row.name_en,slot);
  return fallback?{...fallback,altText:selected?.altText??fallback.altText}:null;
 }
 private async response(row:Category,admin:boolean):Promise<CategoryBannerList>{
  const current=settings(row.dashboard_banners);
  return {categoryId:row.id,categoryCode:row.code,categoryName:row.name_en,banners:await Promise.all(BANNER_SLOTS.map(async slot=>({slot,active:current[slot]?.active??true,
   hasDefault:defaultBannerPath(row.code)!==null,image:!admin&&current[slot]?.active===false?null:await this.image(row,slot)})))};
 }
 async adminList(id:string,req:Request){await this.auth.authenticate(bearer(req),'categories.manage');return this.response(await this.category(id),true);}
 async vendorList(userId:string){return this.response(await this.owned(userId),false);}
 async content(id:string|undefined,value:string,revision:string|undefined,req:Request,userId?:string){
  const slot=slotOf(value);
  if(id)await this.auth.authenticate(bearer(req),'categories.manage');
  const row=id?await this.category(id):await this.owned(userId!);
  const selected=settings(row.dashboard_banners)[slot];
  if(!id&&selected?.active===false)throw new NotFoundException();
  const image=await this.image(row,slot);if(!image)throw new NotFoundException();
  if(revision&&revision!==image.revision)throw new ConflictException({code:'BANNER_CHANGED'});
  const upload=selected?.upload;
  if(upload)await this.storage.check().catch(()=>{throw new ServiceUnavailableException({code:'BANNER_STORAGE_UNAVAILABLE'});});
  const path=upload?join(this.storage.root,'banners',upload.file):defaultBannerPath(row.code)!;
  const file=await open(path,constants.O_RDONLY|constants.O_NOFOLLOW).catch(()=>{throw new NotFoundException();});
  try{
   const info=await file.stat();if(!info.isFile()||info.size>5242880||upload&&info.size!==upload.size)throw new NotFoundException();
   if(upload&&process.platform==='win32')await windowsPrivateFile(path);
   if(upload&&process.platform!=='win32'&&(info.mode&0o077)!==0)throw new NotFoundException();
   const data=await file.readFile();if(digest(data)!==image.revision)throw new NotFoundException();
   return new StreamableFile(data,{type:upload?.mime??'image/png',length:data.length,disposition:'inline'});
  }finally{await file.close();}
 }
 private async change(id:string,slot:BannerSlot,key:string,req:Request,requestHash:string,action:string,update:(previous:Settings)=>Settings){
  if(!key?.trim()||key.length>120)throw new BadRequestException({code:'VALIDATION_FAILED'});
  const actor=await this.auth.authenticate(bearer(req),'categories.manage',req.header('X-CSRF-Token')??'');
  const requestKey=`category-banner:${digest(`${actor.id}:${key}`)}`,path=`${id}/${slot}`;
  return this.db.$transaction(async tx=>{
   await tx.$queryRaw`SELECT pg_advisory_xact_lock(hashtextextended('admin-categories',0))::text`;
   const cached=await tx.idempotency_keys.findUnique({where:{idempotency_key:requestKey}});
   if(cached&&cached.expires_at>new Date()){
    if(cached.path!==path||cached.request_hash!==requestHash)throw new UnprocessableEntityException({code:'IDEMPOTENCY_MISMATCH'});
    return cached.response_body;
   }
   if(cached)await tx.idempotency_keys.delete({where:{idempotency_key:requestKey}});
   const before=await this.category(id,tx),previous=settings(before.dashboard_banners),next=update(previous);
   configSchema.parse(next);
   const row=await tx.categories.update({where:{id},data:{dashboard_banners:next}});
   const response=await this.response(row,true);
   await tx.audit_logs.create({data:{actor_type:'ADMIN',actor_id:actor.id,action,entity:'categories',entity_id:id,ip:req.ip,before:{slot,settings:previous[slot]??{}},after:{slot,settings:next[slot]??{}}}});
   await tx.idempotency_keys.create({data:{idempotency_key:requestKey,method:'PUT',path,request_hash:requestHash,response_status:200,response_body:JSON.parse(JSON.stringify(response)) as Prisma.InputJsonValue,expires_at:new Date(Date.now()+86400000)}});
   return response;
  },{timeout:15000}).catch((error:unknown)=>{if(error instanceof HttpException)throw error;throw new ServiceUnavailableException({code:'BANNER_WRITE_UNAVAILABLE'});});
 }
 async update(id:string,value:string,input:BannerSettingsInput,key:string,req:Request){
  const slot=slotOf(value);
  const row=await this.category(id),fallback=input.useDefault?await defaultBanner(row.code,row.name_en,slot):null;
  if(input.useDefault&&!fallback)throw new BadRequestException({code:'BANNER_DEFAULT_UNAVAILABLE'});
  return this.change(id,slot,key,req,digest(JSON.stringify(input)),'CATEGORY_BANNER_UPDATE',previous=>({...previous,[slot]:{...previous[slot],active:input.active,altText:fallback?.altText??input.altText.trim(),...(input.useDefault?{upload:null}:{})}}));
 }
 async upload(id:string,value:string,altText:string,key:string,req:Request){
  const slot=slotOf(value);
  if(!key?.trim()||key.length>120)throw new BadRequestException({code:'VALIDATION_FAILED'});
  await this.auth.authenticate(bearer(req),'categories.manage',req.header('X-CSRF-Token')??'');
  await this.category(id);await this.storage.check().catch(()=>{throw new ServiceUnavailableException({code:'BANNER_STORAGE_UNAVAILABLE'});});
  const max=this.config.getOrThrow<number>('UPLOAD_MAX_BYTES'),staged=await receiveUpload(req,this.storage.root,max);
  let written:string|undefined,keep=false;
  try{
   if(staged.purpose!=='CATEGORY_BANNER')throw new BadRequestException({code:'INVALID_BANNER_UPLOAD'});
   const source=await readFile(staged.path),clean=await validateMedia(source,staged.mime,staged.filename,'PRODUCT_IMAGE',this.config.getOrThrow<number>('UPLOAD_MAX_PIXELS'));
   if(clean.data.length>max)throw new PayloadTooLargeException();
   const dimensions=await sharp(clean.data).metadata(),width=dimensions.width!,height=dimensions.height!;
   if(width<80||height<60)throw new BadRequestException({code:'BANNER_TOO_SMALL'});
   const revision=digest(clean.data),file=`${randomUUID()}.${clean.extension}`;
   written=join(this.storage.root,'banners',file);await writeFile(written,clean.data,{flag:'wx',mode:0o600,flush:true});
   let adopted=false;
   const result=await this.change(id,slot,key,req,digest(`${digest(source)}:${staged.mime}:${altText}`),'CATEGORY_BANNER_UPLOAD',previous=>{
    // The unique file is unpublished until its category transaction and audit commit.
    adopted=true;
    return {...previous,[slot]:{...previous[slot],altText:altText.trim(),upload:{file,revision,width,height,size:clean.data.length,mime:clean.mime as 'image/png'|'image/jpeg'}}};
   });
   keep=adopted;
   return result;
  }catch(error){if(error instanceof HttpException)throw error;throw new ServiceUnavailableException({code:'BANNER_UPLOAD_UNAVAILABLE'});}
  finally{await unlink(staged.path).catch(()=>{});if(written&&!keep)await unlink(written).catch(()=>{});}
 }
}
