import { Body, Controller, Get, Header, Headers, HttpCode, Param, ParseUUIDPipe, Post, Put, Query, Req, SetMetadata, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiBody, ApiConsumes, ApiHeader, ApiOkResponse, ApiTags } from '@nestjs/swagger';
import { Request } from 'express';
import { NO_IDEMPOTENCY_CACHE } from '../../common/idempotency.constants';
import { AdminPermission } from '../admin-auth/admin-auth.controller';
import { SessionGuard } from '../auth/sessions.controller';
import { CategoryBannersService } from './category-banners.service';
import { BannerContentQuery, BannerSettingsInput, BannerUploadQuery, CategoryBannerList } from './category-banners.dto';

@ApiTags('category-banners') @ApiBearerAuth() @AdminPermission('categories.manage')
@SetMetadata(NO_IDEMPOTENCY_CACHE,true) @Controller('admin/categories/:id/banners')
export class AdminCategoryBannersController {
 constructor(private readonly banners:CategoryBannersService){}
 @Get() @Header('Cache-Control','no-store') @ApiOkResponse({type:CategoryBannerList})
 list(@Param('id',ParseUUIDPipe) id:string,@Req() req:Request){return this.banners.adminList(id,req);}
 @Put(':slot') @Header('Cache-Control','no-store') @ApiOkResponse({type:CategoryBannerList})
 @ApiHeader({name:'Idempotency-Key',required:true}) @ApiHeader({name:'X-CSRF-Token',required:true})
 update(@Param('id',ParseUUIDPipe) id:string,@Param('slot') slot:string,@Body() input:BannerSettingsInput,@Headers('Idempotency-Key') key:string,@Req() req:Request){return this.banners.update(id,slot,input,key,req);}
 @Post(':slot') @HttpCode(200) @Header('Cache-Control','no-store') @ApiOkResponse({type:CategoryBannerList}) @ApiConsumes('multipart/form-data')
 @ApiHeader({name:'Idempotency-Key',required:true}) @ApiHeader({name:'X-CSRF-Token',required:true})
 @ApiBody({schema:{type:'object',required:['file','purpose'],properties:{file:{type:'string',format:'binary'},purpose:{type:'string',enum:['CATEGORY_BANNER']}}}})
 upload(@Param('id',ParseUUIDPipe) id:string,@Param('slot') slot:string,@Query() query:BannerUploadQuery,@Headers('Idempotency-Key') key:string,@Req() req:Request){return this.banners.upload(id,slot,query.altText,key,req);}
 @Get(':slot/content') @Header('Cache-Control','no-store') @Header('X-Content-Type-Options','nosniff')
 @ApiOkResponse({schema:{type:'string',format:'binary'}})
 content(@Param('id',ParseUUIDPipe) id:string,@Param('slot') slot:string,@Query() query:BannerContentQuery,@Req() req:Request){return this.banners.content(id,slot,query.revision,req);}
}

@ApiTags('category-banners') @ApiBearerAuth() @UseGuards(SessionGuard)
@SetMetadata(NO_IDEMPOTENCY_CACHE,true) @Controller('vendor/dashboard/banners')
export class VendorCategoryBannersController {
 constructor(private readonly banners:CategoryBannersService){}
 @Get() @Header('Cache-Control','no-store') @ApiOkResponse({type:CategoryBannerList})
 list(@Req() req:Request&{session:{userId:string}}){return this.banners.vendorList(req.session.userId);}
 @Get(':slot/content') @Header('Cache-Control','no-store') @Header('X-Content-Type-Options','nosniff')
 @ApiOkResponse({schema:{type:'string',format:'binary'}})
 content(@Param('slot') slot:string,@Query() query:BannerContentQuery,@Req() req:Request&{session:{userId:string}}){return this.banners.content(undefined,slot,query.revision,req,req.session.userId);}
}
