import {
  IsArray,
  IsInt,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
  MinLength,
  ValidateNested,
} from 'class-validator';
import { Type } from 'class-transformer';

export class GameProfileDto {
  @IsString()
  gameId: string;

  @IsOptional()
  @IsString()
  @MaxLength(64)
  tier?: string;

  @IsOptional()
  @IsString()
  @MaxLength(64)
  inGameName?: string;
}

export class UpdateProfileDto {
  @IsOptional()
  @IsString()
  @MinLength(2)
  @MaxLength(20)
  nickname?: string;

  @IsOptional()
  @IsInt()
  @Min(13)
  @Max(99)
  age?: number;

  @IsOptional()
  @IsString()
  gender?: string;

  @IsOptional()
  @IsString()
  @MaxLength(8)
  country?: string;

  @IsOptional()
  @IsString()
  @MaxLength(16)
  language?: string;

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  favoriteGameIds?: string[];

  @IsOptional()
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => GameProfileDto)
  gameProfiles?: GameProfileDto[];
}
