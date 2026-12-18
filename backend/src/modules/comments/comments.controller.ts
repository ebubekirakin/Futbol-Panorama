import {
  Controller,
  Get,
  Post,
  Delete,
  Body,
  Param,
  Query,
  ValidationPipe,
  UsePipes,
} from '@nestjs/common';
import { CommentsService } from './comments.service';
import { CreateCommentDto } from './dto/create-comment.dto';

@Controller('comments')
export class CommentsController {
  constructor(private readonly commentsService: CommentsService) {}

  @Post()
  @UsePipes(new ValidationPipe({ transform: true }))
  async create(@Body() createCommentDto: CreateCommentDto) {
    return this.commentsService.createComment(createCommentDto);
  }

  @Get()
  async findByAnalysis(@Query('analysis_id') analysisId: string) {
    return this.commentsService.getCommentsByAnalysisId(analysisId);
  }

  @Delete(':id')
  async delete(@Param('id') id: string, @Query('user_id') userId: string) {
    return this.commentsService.deleteComment(id, userId);
  }
}
