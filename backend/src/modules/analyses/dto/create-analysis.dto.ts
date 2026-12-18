import { IsString, IsEnum, IsOptional, IsUUID } from 'class-validator';

export enum AnalysisType {
  PRE_MATCH = 'pre-match',
  POST_MATCH = 'post-match',
  PLAYER = 'player',
}

export class CreateAnalysisDto {
  @IsString()
  title: string;

  @IsUUID()
  author_id: string;

  @IsEnum(AnalysisType)
  type: AnalysisType;

  @IsString()
  content: string;

  @IsOptional()
  @IsUUID()
  match_id?: string;

  @IsOptional()
  @IsUUID()
  player_id?: string;
}
