import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsBoolean, IsString, Length, Matches, ValidateIf } from 'class-validator';
export const BANNER_SLOTS = ['WELCOME', 'PROMOTION'] as const;
export type BannerSlot = typeof BANNER_SLOTS[number];
export class BannerCrop {
 @ApiProperty() x!: number;
 @ApiProperty() y!: number;
 @ApiProperty() width!: number;
 @ApiProperty() height!: number;
}
export class CategoryBannerImage {
 @ApiProperty({enum:['DEFAULT','UPLOAD']}) source!: 'DEFAULT'|'UPLOAD';
 @ApiProperty() revision!: string;
 @ApiProperty() width!: number;
 @ApiProperty() height!: number;
 @ApiProperty({type:BannerCrop}) crop!: BannerCrop;
 @ApiProperty() altText!: string;
}
export class CategoryBanner {
 @ApiProperty({enum:[...BANNER_SLOTS]}) slot!: BannerSlot;
 @ApiProperty() active!: boolean;
 @ApiProperty({type:CategoryBannerImage,nullable:true}) image!: CategoryBannerImage|null;
 @ApiProperty() hasDefault!: boolean;
}
export class CategoryBannerList {
 @ApiProperty({format:'uuid'}) categoryId!: string;
 @ApiProperty() categoryCode!: string;
 @ApiProperty() categoryName!: string;
 @ApiProperty({type:[CategoryBanner]}) banners!: CategoryBanner[];
}
export class BannerSettingsInput {
 @ApiProperty() @IsBoolean() active!: boolean;
 @ApiProperty() @IsBoolean() useDefault!: boolean;
 @ApiProperty() @IsString() @Length(1,200) @Matches(/\S/) altText!: string;
}
export class BannerUploadQuery {
 @ApiProperty() @IsString() @Length(1,200) @Matches(/\S/) altText!: string;
}
export class BannerContentQuery {
 @ApiPropertyOptional() @ValidateIf((_:unknown,v:unknown)=>v!==undefined) @Matches(/^[a-f0-9]{64}$/) revision?: string;
}
