import { IsInt, IsOptional, IsString, Max, Min } from 'class-validator';

export class RateAnalysisDto {
  @IsInt()
  @Min(1)
  @Max(5)
  user_rating: number;

  @IsOptional()
  @IsString()
  user_feedback?: string;
}
