import { IsOptional, IsString, IsUUID, MaxLength } from 'class-validator';

export class FriendRequestDto {
  @IsUUID()
  addresseeId: string;
}

export class ReportDto {
  @IsUUID()
  reportedId: string;

  @IsOptional()
  @IsUUID()
  matchRoomId?: string;

  @IsString()
  @MaxLength(64)
  reason: string;

  @IsOptional()
  @IsString()
  @MaxLength(1000)
  detail?: string;
}

export class BlockDto {
  @IsUUID()
  blockedId: string;
}
