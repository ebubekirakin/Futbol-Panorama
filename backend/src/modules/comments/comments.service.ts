import { Injectable } from '@nestjs/common';
import { SupabaseService } from '../../config/supabase.config';
import { CreateCommentDto } from './dto/create-comment.dto';

@Injectable()
export class CommentsService {
  constructor(private supabaseService: SupabaseService) {}

  async createComment(createCommentDto: CreateCommentDto) {
    const supabase = this.supabaseService.getAdminClient();

    const { data, error } = await supabase
      .from('comments')
      .insert({
        analysis_id: createCommentDto.analysis_id,
        author_id: createCommentDto.author_id,
        content: createCommentDto.content,
        created_at: new Date().toISOString(),
      })
      .select()
      .single();

    if (error) {
      throw new Error(`Yorum eklenemedi: ${error.message}`);
    }

    return data;
  }

  async getCommentsByAnalysisId(analysisId: string) {
    const supabase = this.supabaseService.getClient();

    const { data, error } = await supabase
      .from('comments')
      .select(
        `
        id,
        analysis_id,
        author_id,
        content,
        created_at,
        users (
          name
        )
      `,
      )
      .eq('analysis_id', analysisId)
      .order('created_at', { ascending: false });

    if (error) {
      throw new Error(`Yorumlar getirilemedi: ${error.message}`);
    }

    return data;
  }

  async deleteComment(commentId: string, userId: string) {
    const supabase = this.supabaseService.getAdminClient();

    const { error } = await supabase
      .from('comments')
      .delete()
      .eq('id', commentId)
      .eq('author_id', userId);

    if (error) {
      throw new Error(`Yorum silinemedi: ${error.message}`);
    }

    return { message: 'Yorum başarıyla silindi' };
  }
}
