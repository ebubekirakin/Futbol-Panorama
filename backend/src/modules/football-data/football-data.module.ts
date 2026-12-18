import { Module } from '@nestjs/common';
import { FootballDataController } from './football-data.controller';
import { FootballDataService } from './football-data.service';
import { SupabaseService } from '../../config/supabase.config';
import { HttpModule } from '@nestjs/axios';

@Module({
  imports: [HttpModule],
  controllers: [FootballDataController],
  providers: [FootballDataService, SupabaseService],
})
export class FootballDataModule {}
