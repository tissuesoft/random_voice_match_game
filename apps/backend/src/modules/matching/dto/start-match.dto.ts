import { ArrayMinSize, IsArray, IsString, IsUUID } from 'class-validator';

export class StartMatchDto {
  @IsUUID()
  gameId: string;

  @IsArray()
  @ArrayMinSize(1)
  @IsString({ each: true })
  playStyles: string[];
}
