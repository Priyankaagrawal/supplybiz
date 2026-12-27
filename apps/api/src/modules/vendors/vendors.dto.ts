import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Transform, Type } from 'class-transformer';
import { ArrayMaxSize, ArrayUnique, IsArray, IsBoolean, IsInt, Max, Min, IsNumber, IsLatitude, IsLongitude, IsOptional, IsString, IsUUID, Length, Matches, ValidateIf, ValidateNested } from 'class-validator';

const trimmed = ({ value }: { value: unknown }) => typeof value === 'string' ? value.trim() : value;
export class ServiceAreaDto {
  @ApiProperty({ type: 'integer', minimum: 1, maximum: 20, nullable: true, description: 'Null disables radius coverage.' })
  @ValidateIf((_object, value: unknown) => value !== null) @IsInt() @Min(1) @Max(20)
  serviceRadiusKm!: number | null;
  @ApiProperty({ type: [String], description: 'Additional coverage; six-digit Indian pincodes.' })
  @IsArray() @ArrayUnique() @Matches(/^[1-9]\d{5}$/, { each: true }) pincodes!: string[];
}
export class VendorCategoryDto {
  @ApiProperty({ format: 'uuid' }) @IsUUID() categoryId!: string;
}
export class VendorRegistrationDto extends VendorCategoryDto {
  @ApiProperty() @Transform(trimmed) @IsString() @Length(2,120) ownerName!: string;
  @ApiProperty() @Transform(trimmed) @IsString() @Length(2,80) businessName!: string;
  @ApiProperty() @Transform(trimmed) @IsString() @Length(5,200) addressLine!: string;
  @ApiProperty() @Transform(trimmed) @IsString() @Length(1,120) city!: string;
  @ApiProperty({ pattern: '^[1-9]\\d{5}$' }) @Matches(/^[1-9]\d{5}$/) pincode!: string;
  @ApiProperty() @Transform(trimmed) @IsString() @Length(1,120) state!: string;
  @ApiProperty({ type: Number }) @IsNumber() @IsLatitude() latitude!: number;
  @ApiProperty({ type: Number }) @IsNumber() @IsLongitude() longitude!: number;
}
export class VendorBankProfileDto {
  @ApiProperty() @Transform(trimmed) @IsString() @Length(2,120) holderName!: string;
  @ApiProperty() @Transform(trimmed) @IsString() @Length(2,120) bankName!: string;
  @ApiProperty() @Matches(/^\d{9,18}$/) accountNumber!: string;
  @ApiProperty() @Matches(/^\d{9,18}$/) accountNumberConfirmation!: string;
  @ApiProperty() @Matches(/^[A-Z]{4}0[A-Z0-9]{6}$/) ifsc!: string;
}
export class VendorOptionalProfileDto {
  @ApiProperty({ format: 'date-time' }) @IsString() @Length(1,40) expectedUpdatedAt!: string;
  @ApiProperty() @Transform(trimmed) @IsString() @Length(2,120) ownerName!: string;
  @ApiProperty({ type: String, nullable: true, format: 'uuid' }) @ValidateIf((_o,v:unknown)=>v!==null) @IsUUID() shopPhotoMediaId!: string|null;
  @ApiPropertyOptional({ type: VendorBankProfileDto }) @IsOptional() @ValidateNested() @Type(()=>VendorBankProfileDto) bank?: VendorBankProfileDto;
}
export class VendorBusinessDto {
  @ApiProperty() @Transform(trimmed) @IsString() @Length(2, 80) businessName!: string;
  @ApiPropertyOptional({ type: String, nullable: true }) @IsOptional() @Transform(trimmed)
  @Matches(/^(?:\d{2}[A-Z]{5}\d{4}[A-Z][1-9A-Z]Z[0-9A-Z])?$/) gstin?: string | null;
  @ApiProperty() @Transform(trimmed) @IsString() @Length(5, 200) addressLine!: string;
  @ApiProperty() @Transform(trimmed) @IsString() @Length(1, 120) city!: string;
  @ApiProperty() @Transform(trimmed) @IsString() @Length(1, 120) state!: string;
  @ApiProperty({ pattern: '^[1-9]\\d{5}$' }) @Matches(/^[1-9]\d{5}$/) pincode!: string;
  @ApiProperty({ type: Number, minimum: -90, maximum: 90 }) @IsNumber() @IsLatitude() latitude!: number;
  @ApiProperty({ type: Number, minimum: -180, maximum: 180 }) @IsNumber() @IsLongitude() longitude!: number;
  @ApiPropertyOptional({ type: String, format: 'uuid', nullable: true })
  @ValidateIf((_object, value: unknown) => value !== undefined && value !== null) @IsUUID() shopPhotoMediaId?: string | null;
}
export class VendorCategoryResponse {
  @ApiProperty({ format: 'uuid' }) id!: string;
  @ApiProperty() code!: string;
  @ApiProperty() name!: string;
  @ApiProperty({ type: String, nullable: true }) icon!: string | null;
}
export class VendorBusinessEditDto extends VendorBusinessDto {
  @ApiProperty({ type: 'integer', minimum: 1 }) @IsInt() @Min(1) version!: number;
}
export class DeliverySlotCutoff {
  @ApiProperty({ description: 'Configured IST HH:mm-HH:mm delivery slot.' })
  @Matches(/^(?:[01]\d|2[0-3]):[0-5]\d-(?:[01]\d|2[0-3]):[0-5]\d$/) timeSlot!: string;
  @ApiProperty({ description: 'IST HH:mm same-day order cutoff; must be before this slot starts.' })
  @Matches(/^(?:[01]\d|2[0-3]):[0-5]\d$/) cutoff!: string;
}
export class VendorDeliveryDto {
  @ApiProperty({ type: 'integer', minimum: 1 }) @IsInt() @Min(1) version!: number;
  @ApiProperty({ type: 'integer', minimum: 0, maximum: 2147483647 }) @IsInt() @Min(0) @Max(2147483647) deliveryChargePaise!: number;
  @ApiProperty({ type: 'integer', minimum: 0, maximum: 2147483647 }) @IsInt() @Min(0) @Max(2147483647) minOrderPaise!: number;
  @ApiProperty({ type: [String], description: 'Explicit IST HH:mm-HH:mm slots; no overnight/overlapping slots. Empty disables checkout slots.' })
  @IsArray() @ArrayMaxSize(12) @ArrayUnique() @Matches(/^(?:[01]\d|2[0-3]):[0-5]\d-(?:[01]\d|2[0-3]):[0-5]\d$/, { each: true }) timeSlots!: string[];
  @ApiProperty() @IsBoolean() acceptingToday!: boolean;
  @ApiProperty({ type: String, nullable: true, description: 'Shared IST HH:mm fallback; nullable when every same-day slot has its own cutoff.' })
  @ValidateIf((_o, v: unknown) => v !== null) @Matches(/^(?:[01]\d|2[0-3]):[0-5]\d$/) sameDayCutoff!: string | null;
  @ApiPropertyOptional({ type: [DeliverySlotCutoff], description: 'Per-slot overrides. Empty explicitly selects the shared cutoff; omission preserves existing matching overrides.' })
  @ValidateIf((_o, v: unknown) => v !== undefined) @IsArray() @ArrayMaxSize(12)
  @ArrayUnique((row: DeliverySlotCutoff) => row?.timeSlot) @ValidateNested({ each: true }) @Type(() => DeliverySlotCutoff)
  slotCutoffs?: DeliverySlotCutoff[];
}
export class VendorSettingsResponse {
  @ApiPropertyOptional({ type: [DeliverySlotCutoff], description: 'Per-slot same-day cutoffs; legacy responses may omit this list.' }) slotCutoffs?: DeliverySlotCutoff[];
  @ApiPropertyOptional({ type: String, nullable: true, description: 'IST HH:mm; older replay snapshots may omit it.' }) sameDayCutoff?: string | null;
  @ApiPropertyOptional({ type: [String], description: 'Present on fresh reads/writes; older onboarding replay snapshots may omit it.' }) pincodes?: string[];
  @ApiProperty({ type: 'integer', nullable: true }) serviceRadiusKm!: number | null;
  @ApiProperty({ type: 'integer' }) deliveryChargePaise!: number;
  @ApiProperty({ type: 'integer' }) minOrderPaise!: number;
  @ApiProperty({ type: [String] }) timeSlots!: string[];
  @ApiProperty() autoAcceptSubscriptions!: boolean;
  @ApiProperty() acceptingToday!: boolean;
  @ApiProperty() deliveryPaused!: boolean;
  @ApiProperty() allowKhataOrders!: boolean;
  @ApiProperty({ type: 'integer' }) version!: number;
}
export class VendorProfileResponse {
  @ApiPropertyOptional() registered?: boolean;
  @ApiPropertyOptional() profileComplete?: boolean;
  @ApiPropertyOptional({ type: String, nullable: true }) ownerName?: string|null;
  @ApiPropertyOptional() mobile?: string;
  @ApiPropertyOptional({ format: 'date-time' }) profileUpdatedAt?: string;
  @ApiPropertyOptional({ type: String, nullable: true }) bankAccountLast4?: string|null;
  @ApiPropertyOptional({ type: String, nullable: true, format: 'date-time' }) trialStartsAt?: string|null;
  @ApiPropertyOptional({ type: String, nullable: true, format: 'date-time' }) trialEndsAt?: string|null;
  @ApiPropertyOptional({ type: [String] }) lifecycleStatuses?: string[];
  @ApiProperty({ format: 'uuid' }) id!: string;
  @ApiProperty({ format: 'uuid' }) categoryId!: string;
  @ApiProperty({ type: 'integer', description: 'Next onboarding screen: 2 business, 3 KYC, 4 status. Never regresses.' }) onboardingStep!: number;
  @ApiProperty() kycStatus!: string;
  @ApiProperty({ type: String, nullable: true }) businessName!: string | null;
  @ApiProperty({ type: String, nullable: true }) gstin!: string | null;
  @ApiProperty({ type: String, nullable: true }) addressLine!: string | null;
  @ApiProperty({ type: String, nullable: true }) city!: string | null;
  @ApiProperty({ type: String, nullable: true }) state!: string | null;
  @ApiProperty({ type: String, nullable: true }) pincode!: string | null;
  @ApiProperty({ type: Number, nullable: true }) latitude!: number | null;
  @ApiProperty({ type: Number, nullable: true }) longitude!: number | null;
  @ApiProperty({ type: String, format: 'uuid', nullable: true }) shopPhotoMediaId!: string | null;
  @ApiProperty({ type: VendorSettingsResponse }) settings!: VendorSettingsResponse;
}
