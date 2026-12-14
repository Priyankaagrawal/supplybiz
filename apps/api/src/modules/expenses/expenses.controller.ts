import { Body, Controller, Delete, Get, Header, Headers, Param, ParseUUIDPipe, Patch, Post, Query, Req, SetMetadata, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiHeader, ApiResponse, ApiTags } from '@nestjs/swagger';
import { Request } from 'express';
import { SessionGuard } from '../auth/sessions.controller';
import { NO_IDEMPOTENCY_CACHE } from '../../common/idempotency.constants';
import { ExpenseInput, ExpenseList, ExpenseMutation, ExpensePatch, ExpenseQuery, ExpenseVersion } from './expenses.dto';
import { ExpensesService } from './expenses.service';
type Auth = Request & {session:{userId:string}};
@ApiTags('customer-expenses') @ApiBearerAuth() @UseGuards(SessionGuard)
@SetMetadata(NO_IDEMPOTENCY_CACHE,true)
@Controller('customer/expenses')
export class CustomerExpensesController {
  constructor(private readonly expenses:ExpensesService) {}
  @Get() @Header('Cache-Control','no-store') @ApiResponse({status:200,type:ExpenseList})
  list(@Req() r:Auth,@Query() q:ExpenseQuery) {return this.expenses.list(r.session.userId,q);}
  @Post() @Header('Cache-Control','no-store') @ApiHeader({name:'Idempotency-Key',required:true}) @ApiResponse({status:201,type:ExpenseMutation})
  create(@Req() r:Auth,@Headers('Idempotency-Key') key:string,@Body() input:ExpenseInput) {return this.expenses.create(r.session.userId,key,input);}
  @Patch(':id') @Header('Cache-Control','no-store') @ApiHeader({name:'Idempotency-Key',required:true}) @ApiResponse({status:200,type:ExpenseMutation})
  patch(@Req() r:Auth,@Headers('Idempotency-Key') key:string,@Param('id',ParseUUIDPipe) id:string,@Body() input:ExpensePatch) {return this.expenses.patch(r.session.userId,key,id,input);}
  @Delete(':id') @Header('Cache-Control','no-store') @ApiHeader({name:'Idempotency-Key',required:true}) @ApiResponse({status:200,type:ExpenseMutation})
  delete(@Req() r:Auth,@Headers('Idempotency-Key') key:string,@Param('id',ParseUUIDPipe) id:string,@Body() input:ExpenseVersion) {return this.expenses.delete(r.session.userId,key,id,input);}
}
