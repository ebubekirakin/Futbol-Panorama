import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { AnalysesModule } from './modules/analyses/analyses.module';
import { CommentsModule } from './modules/comments/comments.module';
import { FootballDataModule } from './modules/football-data/football-data.module';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      envFilePath: '.env',
    }),
    AnalysesModule,
    CommentsModule,
    FootballDataModule,
  ],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule {}
