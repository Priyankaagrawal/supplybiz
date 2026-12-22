import { BadRequestException, ConflictException, Injectable, NotFoundException } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { KhataAccess, KhataTx, khataAmount, khataMonth, khataUnavailable } from '../khata/khata-access.service';
import { dateOnly, dayString } from '../subscriptions/subscription-policy';
import { ExpenseInput, ExpensePatch, ExpenseQuery, ExpenseVersion } from './expenses.dto';
type Row = {id:string;kind:string;source:string;date:Date;amount:string;category:string;note:string;version:number|null;order_id:string|null;order_no:string|null;vendor_name:string|null;upcoming:boolean};
@Injectable()
export class ExpensesService {
  constructor(private readonly access:KhataAccess) {}
  private rows(userId:string,from:Date,to:Date,today:Date) {
    return Prisma.sql`WITH expense_rows AS (
      SELECT e.id, e.kind, 'MANUAL'::text AS source, e.expense_date AS date, e.amount_paise::numeric AS amount,
        e.category, e.note, e.version, NULL::uuid AS order_id, NULL::text AS order_no,
        NULL::text AS vendor_name, false AS upcoming
      FROM customer_expenses e WHERE e.user_id=${userId}::uuid AND e.deleted_at IS NULL
        AND e.expense_date>=${dayString(from)}::date AND e.expense_date<${dayString(to)}::date
      UNION ALL
      SELECT o.id, 'EXPENSE'::varchar(7), CASE WHEN o.subscription_id IS NOT NULL OR o.source='SUBSCRIPTION' THEN 'SUBSCRIPTION' ELSE 'ORDER' END,
        o.delivery_date, o.total_paise::numeric, '', '', NULL::integer, o.id, o.order_no, v.business_name,
        o.status<>'DELIVERED'
      FROM orders o JOIN vendor_customers c ON c.id=o.vendor_customer_id JOIN vendors v ON v.id=o.vendor_id
      WHERE c.user_id=${userId}::uuid AND o.delivery_date>=${dayString(from)}::date AND o.delivery_date<${dayString(to)}::date
        AND (o.status='DELIVERED' OR (o.status IN ('NEW','ACCEPTED','PREPARING','OUT_FOR_DELIVERY') AND o.delivery_date>=${dayString(today)}::date))
    )`;
  }
  list(userId:string,q:ExpenseQuery) {
    return this.access.db.$transaction(async tx=>{
      await this.access.actor(tx,userId,'CUSTOMER');
      const [clock]=await tx.$queryRaw<{day:string}[]>`SELECT (clock_timestamp() AT TIME ZONE 'Asia/Kolkata')::date::text AS day`;
      const month=q.month??clock!.day.slice(0,7),range=khataMonth(month);
      const cte=this.rows(userId,range.from,range.to,dateOnly(clock!.day));
      const groups=await tx.$queryRaw<{source:string;kind:string;upcoming:boolean;amount:string;count:bigint}[]>(Prisma.sql`${cte} SELECT source,kind,upcoming,SUM(amount)::text AS amount,COUNT(*) AS count FROM expense_rows GROUP BY source,kind,upcoming`);
      const [lifetime]=await tx.$queryRaw<{amount:string}[]>`SELECT (
        COALESCE((SELECT SUM(e.amount_paise::numeric) FROM customer_expenses e WHERE e.user_id=${userId}::uuid AND e.deleted_at IS NULL AND e.kind='EXPENSE'),0)
        + COALESCE((SELECT SUM(o.total_paise::numeric) FROM orders o JOIN vendor_customers c ON c.id=o.vendor_customer_id WHERE c.user_id=${userId}::uuid AND o.status='DELIVERED'),0))::text AS amount`;
      const [scheduled]=await tx.$queryRaw<{count:bigint}[]>`SELECT COUNT(*) AS count FROM orders o JOIN vendor_customers c ON c.id=o.vendor_customer_id WHERE c.user_id=${userId}::uuid
        AND o.status IN ('NEW','ACCEPTED','PREPARING','OUT_FOR_DELIVERY') AND o.delivery_date>=${clock!.day}::date`;
      const summary={earningPaise:'0',balancePaise:'0',allTimeTotalPaise:lifetime!.amount,allUpcomingCount:Number(scheduled!.count),totalPaise:'0',orderPaise:'0',subscriptionPaise:'0',manualPaise:'0',upcomingPaise:'0',upcomingCount:0};
      for(const g of groups) {
        if(g.upcoming) {summary.upcomingPaise=String(BigInt(summary.upcomingPaise)+BigInt(g.amount));summary.upcomingCount+=Number(g.count);}
        else if(g.kind==='EARNING') {summary.earningPaise=String(BigInt(summary.earningPaise)+BigInt(g.amount));}
        else {summary.totalPaise=String(BigInt(summary.totalPaise)+BigInt(g.amount));
          if(g.source==='ORDER') summary.orderPaise=g.amount;
          if(g.source==='SUBSCRIPTION') summary.subscriptionPaise=g.amount;
          if(g.source==='MANUAL') summary.manualPaise=g.amount;}
      }
      summary.balancePaise=String(BigInt(summary.earningPaise)-BigInt(summary.totalPaise));
      const where=Prisma.sql`(${q.kind??'EXPENSE'}='ALL' OR kind=${q.kind??'EXPENSE'}) AND upcoming=${q.view==='UPCOMING'} AND (${q.source??'ALL'}='ALL' OR source=${q.source??'ALL'})`;
      const rows=await tx.$queryRaw<Row[]>(Prisma.sql`${cte} SELECT id,kind,source,date,amount::text,category,note,version,order_id,order_no,vendor_name,upcoming FROM expense_rows WHERE ${where} ORDER BY date DESC,source,id DESC LIMIT ${q.limit??20} OFFSET ${q.offset??0}`);
      const [count]=await tx.$queryRaw<{count:bigint}[]>(Prisma.sql`${cte} SELECT COUNT(*) AS count FROM expense_rows WHERE ${where}`);
      return {businessDate:clock!.day,month,summary,total:Number(count!.count),items:rows.map(r=>({id:r.id,kind:r.kind,source:r.source,date:dayString(r.date),amountPaise:r.amount,category:r.category,note:r.note,version:r.version,orderId:r.order_id,orderNo:r.order_no,vendorName:r.vendor_name,upcoming:r.upcoming}))};
    },{isolationLevel:'RepeatableRead'}).catch(khataUnavailable);
  }
  private data(input:ExpenseInput) {
    if(input.date.startsWith('0000-')) throw new BadRequestException({code:'INVALID_DATE'});
    if(!input.category.trim()) throw new BadRequestException({code:'EXPENSE_CATEGORY_REQUIRED'});
    return {...(input.kind!==undefined?{kind:input.kind}:{}),amount_paise:khataAmount(input.amountPaise),expense_date:dateOnly(input.date),category:input.category.trim(),note:input.note.trim()};
  }
  private async owned(tx:KhataTx,userId:string,id:string) {
    const row=await tx.customer_expenses.findFirst({where:{id,user_id:userId,deleted_at:null}});
    if(!row) throw new NotFoundException({code:'EXPENSE_NOT_FOUND'});return row;
  }
  private audit(tx:KhataTx,userId:string,id:string,version:number,deleted:boolean) {
    return tx.audit_logs.create({data:{actor_type:'USER',actor_id:userId,action:'CUSTOMER_EXPENSE_CHANGED',entity:'CUSTOMER_EXPENSE',entity_id:id,after:{version,deleted}}});
  }
  create(userId:string,key:string,input:ExpenseInput) {
    return this.access.mutate(userId,'CUSTOMER',key,'POST customer-expense',input,async tx=>{
      const row=await tx.customer_expenses.create({data:{user_id:userId,...this.data(input)}});
      await this.audit(tx,userId,row.id,1,false);return {id:row.id,version:1,deleted:false};
    });
  }
  patch(userId:string,key:string,id:string,input:ExpensePatch) {
    return this.access.mutate(userId,'CUSTOMER',key,`PATCH customer-expense/${id}`,input,async tx=>{
      const row=await this.owned(tx,userId,id);if(row.version!==input.version)throw new ConflictException({code:'VERSION_CONFLICT'});
      const updated=await tx.customer_expenses.update({where:{id},data:{...this.data(input),version:{increment:1}}});
      await this.audit(tx,userId,id,updated.version,false);return {id,version:updated.version,deleted:false};
    });
  }
  delete(userId:string,key:string,id:string,input:ExpenseVersion) {
    return this.access.mutate(userId,'CUSTOMER',key,`DELETE customer-expense/${id}`,input,async tx=>{
      const row=await this.owned(tx,userId,id);if(row.version!==input.version)throw new ConflictException({code:'VERSION_CONFLICT'});
      await tx.customer_expenses.update({where:{id},data:{deleted_at:new Date(),version:{increment:1},note:''}});
      await this.audit(tx,userId,id,row.version+1,true);return {id,version:row.version+1,deleted:true};
    });
  }
}
