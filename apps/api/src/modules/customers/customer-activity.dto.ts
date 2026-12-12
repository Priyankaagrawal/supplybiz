import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { IsInt, Max, Min } from 'class-validator';

export class CustomerActivityQuery {
  @ApiPropertyOptional({type:'integer',minimum:0,maximum:1000000,default:0}) @Type(()=>Number) @IsInt() @Min(0) @Max(1000000) ordersOffset: number = 0;
  @ApiPropertyOptional({type:'integer',minimum:0,maximum:1000000,default:0}) @Type(()=>Number) @IsInt() @Min(0) @Max(1000000) paymentsOffset: number = 0;
  @ApiPropertyOptional({type:'integer',minimum:0,maximum:1000000,default:0}) @Type(()=>Number) @IsInt() @Min(0) @Max(1000000) subscriptionsOffset: number = 0;
}
export class CustomerActivityOrder {
  @ApiProperty({format:'uuid'}) id!:string;
  @ApiProperty() orderNo!:string;
  @ApiProperty() status!:string;
  @ApiProperty({format:'date'}) deliveryDate!:string;
  @ApiProperty({pattern:'^[0-9]+$'}) totalPaise!:string;
}
export class CustomerActivityPayment {
  @ApiProperty({format:'uuid'}) id!:string;
  @ApiProperty({format:'date'}) receivedOn!:string;
  @ApiProperty() method!:string;
  @ApiProperty({enum:['PAYMENT','POS','CLAIM']}) source!:string;
  @ApiProperty({pattern:'^[0-9]+$'}) amountPaise!:string;
}
export class CustomerActivitySubscription {
  @ApiProperty({format:'uuid'}) id!:string;
  @ApiProperty() productName!:string;
  @ApiProperty() status!:string;
  @ApiProperty({type:'integer'}) qty!:number;
  @ApiProperty({format:'date'}) effectiveFrom!:string;
}
export class CustomerActivityResponse {
  @ApiProperty({type:'integer'}) ordersTotal!:number;
  @ApiProperty({type:'integer'}) paymentsTotal!:number;
  @ApiProperty({type:'integer'}) subscriptionsTotal!:number;
  @ApiProperty({pattern:'^[0-9]+$',description:'Delivered order value plus customer-linked POS sales. Not payments received.'}) purchaseTotalPaise!:string;
  @ApiProperty({pattern:'^-?[0-9]+$',description:'Signed debit minus credit from the owned immutable ledger; negative means credit.'}) duePaise!:string;
  @ApiProperty({type:[CustomerActivityOrder]}) orders!:CustomerActivityOrder[];
  @ApiProperty({type:[CustomerActivityPayment]}) payments!:CustomerActivityPayment[];
  @ApiProperty({type:[CustomerActivitySubscription]}) subscriptions!:CustomerActivitySubscription[];
  @ApiProperty() ordersHasMore!:boolean;
  @ApiProperty() paymentsHasMore!:boolean;
  @ApiProperty() subscriptionsHasMore!:boolean;
}
