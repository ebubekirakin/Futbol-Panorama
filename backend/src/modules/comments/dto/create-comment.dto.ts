import { IsString, IsUUID } from 'class-validator';

export class CreateCommentDto {
  @IsUUID()
  analysis_id: string;

  @IsUUID()
  author_id: string;

  @IsString()
  content: string;
}
