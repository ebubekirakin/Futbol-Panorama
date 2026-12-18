import { Injectable, Logger } from '@nestjs/common';
import { HttpService } from '@nestjs/axios';
import { ConfigService } from '@nestjs/config';
import { SupabaseService } from '../../config/supabase.config';
import { firstValueFrom } from 'rxjs';

@Injectable()
export class FootballDataService {
  private readonly logger = new Logger(FootballDataService.name);
  private readonly API_URL = 'https://v3.football.api-sports.io';

  constructor(
    private httpService: HttpService,
    private configService: ConfigService,
    private supabaseService: SupabaseService,
  ) {}

  async syncFootballData() {
    const apiKey = this.configService.get<string>('API_FOOTBALL_KEY');

    if (!apiKey) {
      throw new Error('API_FOOTBALL_KEY bulunamadı');
    }

    const headers = {
      'x-rapidapi-host': 'v3.football.api-sports.io',
      'x-rapidapi-key': apiKey,
    };

    try {
      // Maçları çek
      this.logger.log('Maçlar çekiliyor...');
      const fixtureResponse = await firstValueFrom(
        this.httpService.get(
          `${this.API_URL}/fixtures?league=203&season=2023&last=5`,
          { headers },
        ),
      );

      const fetchedMatches = fixtureResponse.data.response || [];
      this.logger.log(`${fetchedMatches.length} maç bulundu`);

      const supabase = this.supabaseService.getAdminClient();

      for (const match of fetchedMatches) {
        const matchId = match.fixture.id;

        // Rate limit önlemi
        await this.delay(1000);

        // Oyuncu istatistiklerini çek
        this.logger.log(`Maç ${matchId} için oyuncu istatistikleri çekiliyor...`);
        const playerStatResponse = await firstValueFrom(
          this.httpService.get(
            `${this.API_URL}/fixtures/players?fixture=${matchId}`,
            { headers },
          ),
        );

        const playerStatData = playerStatResponse.data;

        // 1. Takımları kaydet
        const homeTeam = {
          id: match.teams.home.id,
          name: match.teams.home.name,
          logo: match.teams.home.logo,
        };
        const awayTeam = {
          id: match.teams.away.id,
          name: match.teams.away.name,
          logo: match.teams.away.logo,
        };

        await supabase.from('teams').upsert([homeTeam, awayTeam], {
          onConflict: 'id',
        });

        // 2. Maçı kaydet
        const matchRecord = {
          id: matchId,
          home_team_id: match.teams.home.id,
          away_team_id: match.teams.away.id,
          goals_home: match.goals.home,
          goals_away: match.goals.away,
          date: match.fixture.date,
          status: match.fixture.status.short,
        };

        await supabase.from('matches').upsert(matchRecord, {
          onConflict: 'id',
        });

        // 3. Oyuncuları kaydet
        if (playerStatData.response && playerStatData.response.length > 0) {
          const playerRecords = playerStatData.response.flatMap(
            (teamData: any) =>
              teamData.players.map((p: any) => ({
                id: p.player.id,
                team_id: teamData.team.id,
                name: p.player.name,
                photo: p.player.photo,
                last_rating: p.statistics[0].games.rating
                  ? parseFloat(p.statistics[0].games.rating)
                  : null,
              })),
          );

          await supabase.from('players').upsert(playerRecords, {
            onConflict: 'id',
          });

          this.logger.log(`${playerRecords.length} oyuncu kaydedildi`);
        }
      }

      this.logger.log('Futbol verileri başarıyla senkronize edildi');
      return {
        success: true,
        message: 'Futbol verileri başarıyla senkronize edildi',
        matchesProcessed: fetchedMatches.length,
      };
    } catch (error) {
      this.logger.error('Futbol verileri senkronize edilirken hata:', error);
      throw error;
    }
  }

  private delay(ms: number): Promise<void> {
    return new Promise((resolve) => setTimeout(resolve, ms));
  }
}
