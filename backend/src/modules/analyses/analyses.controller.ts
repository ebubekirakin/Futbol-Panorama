import {
  Controller,
  Get,
  Post,
  Body,
  Param,
  Query,
  ValidationPipe,
  UsePipes,
  Patch,
  Headers,
  UnauthorizedException,
  Delete,
} from '@nestjs/common';
import { AnalysesService } from './analyses.service';
import { CreateAnalysisDto } from './dto/create-analysis.dto';
import { RateAnalysisDto } from './dto/rate-analysis.dto';

@Controller('analyses')
export class AnalysesController {
  constructor(private readonly analysesService: AnalysesService) {}

  @Post()
  @UsePipes(new ValidationPipe({ transform: true }))
  async create(@Body() createAnalysisDto: CreateAnalysisDto) {
    return this.analysesService.createAnalysis(createAnalysisDto);
  }

  @Get()
  async findAll(@Query('sort') sort: 'newest' | 'best' = 'newest') {
    return this.analysesService.getAllAnalyses(sort);
  }

  @Get('search')
  async search(@Query('q') query: string, @Query('type') type?: string) {
    return this.analysesService.searchAnalyses(query, type);
  }

  @Get('user/:authorId')
  async findByAuthor(@Param('authorId') authorId: string) {
    return this.analysesService.getAnalysesByAuthor(authorId);
  }

  @Get(':id')
  async findOne(@Param('id') id: string) {
    return this.analysesService.getAnalysisById(id);
  }

  @Patch(':id/rating')
  @UsePipes(new ValidationPipe({ transform: true }))
  async rateAnalysis(
    @Param('id') id: string,
    @Body() rateDto: RateAnalysisDto,
    @Headers('x-user-id') userId?: string,
  ) {
    if (!userId) {
      throw new UnauthorizedException('Kullanıcı kimliği gerekli');
    }
    return this.analysesService.rateAnalysis(id, userId, rateDto);
  }

  @Post(':id/evaluate')
  async evaluate(
    @Param('id') id: string,
    @Body('score') score: number,
    @Headers('x-user-id') userId?: string,
  ) {
    if (!userId) {
      throw new UnauthorizedException('Kullanıcı kimliği gerekli');
    }
    if (score < 1 || score > 10) {
      throw new Error('Puan 1 ile 10 arasında olmalıdır');
    }
    return this.analysesService.evaluateAnalysis(id, userId, score);
  }

  @Delete(':id')
  async delete(
    @Param('id') id: string,
    @Headers('x-user-id') userId?: string,
  ) {
    if (!userId) {
      throw new UnauthorizedException('Kullanıcı kimliği gerekli');
    }
    return this.analysesService.deleteAnalysis(id, userId);
  }
}
