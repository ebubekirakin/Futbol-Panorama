import { Module } from '@nestjs/common';
import { AnalysesController } from './analyses.controller';
import { AnalysesService } from './analyses.service';
import { SupabaseService } from '../../config/supabase.config';

@Module({
  imports: [],
  controllers: [AnalysesController],
  providers: [AnalysesService, SupabaseService],
  exports: [AnalysesService],
})
export class AnalysesModule {}
