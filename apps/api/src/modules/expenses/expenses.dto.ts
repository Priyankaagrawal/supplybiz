// T-197: customer spending, separate from Khata balances and payment totals.
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsIn, IsInt, IsString, Length, Matches, Max, Min } from 'class-validator';
import { KhataMonthQuery } from '../khata/khata.dto';
import { ValidateIf } from 'class-validator';
const defined = (_: unknown, value: unknown) => value !== undefined;
export class ExpenseQuery extends KhataMonthQuery {
  @ApiPropertyOptional({enum:['ALL','EXPENSE','EARNING'],description:'Defaults to EXPENSE for legacy clients; combined screen requests ALL.'}) @ValidateIf(defined) @IsIn(['ALL','EXPENSE','EARNING']) kind?: string;
  @ApiPropertyOptional({enum:['ALL','ORDER','SUBSCRIPTION','MANUAL']}) @ValidateIf(defined) @IsIn(['ALL','ORDER','SUBSCRIPTION','MANUAL']) source?: string;
  @ApiPropertyOptional({enum:['EXPENSES','UPCOMING']}) @ValidateIf(defined) @IsIn(['EXPENSES','UPCOMING']) view?: string;
}
export class ExpenseInput {
  @ApiPropertyOptional({enum:['EXPENSE','EARNING'],description:'Defaults to EXPENSE on create; omission on edit preserves the saved kind.'}) @ValidateIf(defined) @IsIn(['EXPENSE','EARNING']) kind?: string;
  @ApiProperty({type:String,pattern:'^[1-9][0-9]{0,18}$'}) @IsString() @Matches(/^[1-9]\d{0,18}$/) amountPaise!: string;
  @ApiProperty({type:String,pattern:'^\\d{4}-\\d{2}-\\d{2}$'}) @IsString() @Matches(/^\d{4}-\d{2}-\d{2}$/) date!: string;
  @ApiProperty({maxLength:60}) @IsString() @Length(1,60) category!: string;
  @ApiProperty({maxLength:500}) @IsString() @Length(0,500) note!: string;
}
export class ExpenseVersion { @ApiProperty({type:'integer',minimum:1,maximum:2147483647}) @IsInt() @Min(1) @Max(2147483647) version!: number; }
export class ExpensePatch extends ExpenseInput { @ApiProperty({type:'integer',minimum:1,maximum:2147483647}) @IsInt() @Min(1) @Max(2147483647) version!: number; }
export class ExpenseMutation {
  @ApiProperty({format:'uuid'}) id!: string;
  @ApiProperty({type:'integer'}) version!: number;
  @ApiProperty() deleted!: boolean;
}
export class ExpenseRecord {
  @ApiPropertyOptional({enum:['EXPENSE','EARNING'],description:'App purchases are always EXPENSE.'}) kind?: string;
  @ApiProperty({format:'uuid'}) id!: string;
  @ApiProperty({enum:['ORDER','SUBSCRIPTION','MANUAL']}) source!: string;
  @ApiProperty() date!: string;
  @ApiProperty({description:'Exact integer paise as a decimal string.'}) amountPaise!: string;
  @ApiProperty() category!: string;
  @ApiProperty() note!: string;
  @ApiProperty({type:'integer',nullable:true}) version!: number|null;
  @ApiProperty({type:String,nullable:true,format:'uuid'}) orderId!: string|null;
  @ApiProperty({type:String,nullable:true}) orderNo!: string|null;
  @ApiProperty({type:String,nullable:true}) vendorName!: string|null;
  @ApiProperty() upcoming!: boolean;
}
export class ExpenseSummary {
  @ApiPropertyOptional({description:'Selected-month manual earnings, integer paise.'}) earningPaise?: string;
  @ApiPropertyOptional({description:'Selected-month earnings minus expenses, signed integer paise; upcoming excluded.'}) balancePaise?: string;
  @ApiPropertyOptional({description:'All-time owned delivered order costs plus nondeleted external expenses.'}) allTimeTotalPaise?: string;
  @ApiPropertyOptional({type:'integer',description:'All existing nonterminal owned orders from server IST today onward, across months.'}) allUpcomingCount?: number;
  @ApiProperty() totalPaise!: string;
  @ApiProperty() orderPaise!: string;
  @ApiProperty() subscriptionPaise!: string;
  @ApiProperty() manualPaise!: string;
  @ApiProperty() upcomingPaise!: string;
  @ApiProperty({type:'integer'}) upcomingCount!: number;
}
export class ExpenseList {
  @ApiProperty() businessDate!: string;
  @ApiProperty() month!: string;
  @ApiProperty({type:ExpenseSummary}) summary!: ExpenseSummary;
  @ApiProperty({type:[ExpenseRecord]}) items!: ExpenseRecord[];
  @ApiProperty({type:'integer'}) total!: number;
}
