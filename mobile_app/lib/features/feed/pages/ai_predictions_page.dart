import 'dart:math';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RealMatch {
  final int matchID;
  final String team1;
  final String team2;
  final String date;
  final int homeProb;
  final int drawProb;
  final int awayProb;
  final String analysis;

  RealMatch({
    required this.matchID,
    required this.team1,
    required this.team2,
    required this.date,
    required this.homeProb,
    required this.drawProb,
    required this.awayProb,
    required this.analysis,
  });
}

class AiPredictionsPage extends StatefulWidget {
  const AiPredictionsPage({super.key});

  @override
  State<AiPredictionsPage> createState() => _AiPredictionsPageState();
}

class _AiPredictionsPageState extends State<AiPredictionsPage> with SingleTickerProviderStateMixin {
  late AnimationController _radarController;
  List<RealMatch> _matches = [];
  bool _isLoading = true;
  int _expandedIndex = -1;

  static const Map<String, String> _teamTranslations = {
    'Mexiko': 'Meksika',
    'Südafrika': 'Güney Afrika',
    'Südkorea': 'Güney Kore',
    'Tschechien': 'Çekya',
    'Kanada': 'Kanada',
    'Bosnien und Herzegowina': 'Bosna Hersek',
    'Bosnien-Herzegowina': 'Bosna Hersek',
    'Frankreich': 'Fransa',
    'Italien': 'İtalya',
    'Spanien': 'İspanya',
    'England': 'İngiltere',
    'Deutschland': 'Almanya',
    'Argentinien': 'Arjantin',
    'Brasilien': 'Brezilya',
    'Niederlande': 'Hollanda',
    'Belgien': 'Belçika',
    'Kroatien': 'Hırvatistan',
    'Portugal': 'Portekiz',
    'Schweiz': 'İsviçre',
    'Dänemark': 'Danimarka',
    'Schweden': 'İsveç',
    'Polen': 'Polonya',
    'Österreich': 'Avusturya',
    'Türkei': 'Türkiye',
    'Ungarn': 'Macaristan',
    'Schottland': 'İskoçya',
    'Slowakei': 'Slovakya',
    'Rumänien': 'Romanya',
    'Slowenien': 'Slovenya',
    'Georgien': 'Gürcistan',
    'Albanien': 'Arnavutluk',
    'Serbien': 'Sırbistan',
    'Irland': 'İrlanda',
    'Nordirland': 'Kuzey İrlanda',
    'Wales': 'Galler',
    'Ukraine': 'Ukrayna',
    'Griechenland': 'Yunanistan',
    'Finnland': 'Finlandiya',
    'Island': 'İzlanda',
    'Marokko': 'Fas',
    'Kamerun': 'Kamerun',
    'Senegal': 'Senegal',
    'Ghana': 'Gana',
    'Tunesien': 'Tunus',
    'Ägypten': 'Mısır',
    'Algerien': 'Cezayir',
    'Nigeria': 'Nijerya',
    'Elfenbeinküste': 'Fildişi Sahili',
    'Japan': 'Japonya',
    'Australien': 'Avustralya',
    'Saudi-Arabien': 'Suudi Arabistan',
    'Iran': 'İran',
    'Irak': 'Irak',
    'Katar': 'Katar',
    'Uruguay': 'Uruguay',
    'Kolumbien': 'Kolombiya',
    'Chile': 'Şili',
    'Peru': 'Peru',
    'Ecuador': 'Ekvador',
    'Paraguay': 'Paraguay',
    'Venezuela': 'Venezuela',
    'Bolivien': 'Bolivya',
    'USA': 'ABD',
    'Vereinigte Staaten': 'ABD',
    'Costa Rica': 'Kosta Rika',
    'Honduras': 'Honduras',
    'Jamaika': 'Jamaika',
    'Neuseeland': 'Yeni Zelanda',
    'China': 'Çin',
    'Bayern München': 'Bayern Münih',
    'Hertha BSC': 'Hertha Berlin',
  };

  String _translateTeam(String name) {
    return _teamTranslations[name] ?? name;
  }

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _fetchMatches();
  }

  @override
  void dispose() {
    _radarController.dispose();
    super.dispose();
  }

  // Same deterministic LCG probability generator as the web app
  Map<String, dynamic> _generatePrediction(String t1, String t2, int id) {
    final seed = (id * 9301 + 49297) % 233280;
    final home = seed % 30 + 35; // 35 - 65
    final draw = (seed >> 2) % 15 + 15; // 15 - 30
    final away = 100 - home - draw;

    String analysis = "";
    if (home > away + 8) {
      analysis = "Ev sahibi $t1 hücum gücü ve turnuva formuyla öne çıkıyor. Konuk ekip $t2 savunmada kalıp hızlı geçişlerle pozisyon arayacaktır.";
    } else if (away > home + 8) {
      analysis = "Deplasman ekibi $t2 son maçlardaki dinamik oyunuyla bir adım önde. Ev sahibi $t1 takımının kompakt savunma bloğuyla başlaması kritik olacaktır.";
    } else {
      analysis = "Her iki ekibin de taktik şablonları oldukça dengeli. Orta alanda yoğun ikili mücadelelerin geçeceği, az gollü bir karşılaşma bekliyoruz.";
    }

    return {
      'home': home,
      'draw': draw,
      'away': away,
      'analysis': analysis,
    };
  }

  Future<void> _fetchMatches() async {
    setState(() {
      _isLoading = true;
    });

    try {
      List<dynamic> fetched = [];
      
      // 1. Try World Cup 2026 matches
      try {
        final res = await http.get(Uri.parse('https://api.openligadb.de/getmatchdata/wm26'));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          if (data is List && data.isNotEmpty) {
            fetched = data;
          }
        }
      } catch (e) {
        debugPrint('Failed to fetch wm26: $e');
      }

      // 2. Fallback to Bundesliga
      if (fetched.isEmpty) {
        try {
          final res = await http.get(Uri.parse('https://api.openligadb.de/getmatchdata/bl1'));
          if (res.statusCode == 200) {
            final data = jsonDecode(res.body);
            if (data is List && data.isNotEmpty) {
              fetched = data;
            }
          }
        } catch (e) {
          debugPrint('Failed to fetch bl1: $e');
        }
      }

      if (fetched.isNotEmpty) {
        // Sort by date
        fetched.sort((a, b) {
          final ad = DateTime.tryParse(a['matchDateTime'] ?? '') ?? DateTime.now();
          final bd = DateTime.tryParse(b['matchDateTime'] ?? '') ?? DateTime.now();
          return ad.compareTo(bd);
        });

        // Map first 3 matches
        final mapped = fetched.take(3).map((m) {
          final t1 = _translateTeam(m['team1']['teamName'] as String);
          final t2 = _translateTeam(m['team2']['teamName'] as String);
          final matchID = m['matchID'] as int;
          
          final pred = _generatePrediction(t1, t2, matchID);
          
          final dateStr = m['matchDateTime'] as String;
          final parsed = DateTime.tryParse(dateStr) ?? DateTime.now();
          
          // Format like "14 Haz, 19:00"
          final months = ["Oca", "Şub", "Mar", "Nis", "May", "Haz", "Tem", "Ağu", "Eyl", "Eki", "Kas", "Ara"];
          final formattedDate = "${parsed.day} ${months[parsed.month - 1]}, ${parsed.hour.toString().padLeft(2, '0')}:${parsed.minute.toString().padLeft(2, '0')}";

          return RealMatch(
            matchID: matchID,
            team1: t1,
            team2: t2,
            date: formattedDate,
            homeProb: pred['home'] as int,
            drawProb: pred['draw'] as int,
            awayProb: pred['away'] as int,
            analysis: pred['analysis'] as String,
          );
        }).toList();

        setState(() {
          _matches = mapped;
        });
      } else {
        _useFallbackMockData();
      }
    } catch (e) {
      debugPrint('Overall predictions fetch failed: $e');
      _useFallbackMockData();
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _useFallbackMockData() {
    setState(() {
      _matches = [
        RealMatch(
          matchID: 10001,
          team1: "Real Madrid",
          team2: "Bayern Münih",
          date: "12 Haz, 22:00",
          homeProb: 48,
          drawProb: 24,
          awayProb: 28,
          analysis: "Ev sahibi Real Madrid ev saha avantajıyla favori. Bayern Münih geçiş hücumlarında şans arayacak.",
        ),
        RealMatch(
          matchID: 10002,
          team1: "Manchester City",
          team2: "Arsenal",
          date: "14 Haz, 18:30",
          homeProb: 54,
          drawProb: 22,
          awayProb: 24,
          analysis: "Manchester City topa sahip olma oyunuyla baskı kuracak. Arsenal kompakt savunmayla yanıt verecektir.",
        ),
        RealMatch(
          matchID: 10003,
          team1: "İtalya",
          team2: "İspanya",
          date: "15 Haz, 22:00",
          homeProb: 34,
          drawProb: 32,
          awayProb: 34,
          analysis: "Dünya Kupası devler karşılaşması dengeli geçmeye aday. İki takımın da orta saha kontrolü ön planda olacak.",
        ),
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'AI Analiz & Tahmin',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _fetchMatches,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Radar Scan Section
                Card(
                  elevation: 0,
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.blueAccent,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(color: Colors.blueAccent, blurRadius: 6),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'AI Analiz Radarı',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Radar Drawing
                        AspectRatio(
                          aspectRatio: 1.5,
                          child: Center(
                            child: Container(
                              width: 150,
                              height: 150,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.blueAccent.withValues(alpha: 0.15),
                                ),
                              ),
                              child: AnimatedBuilder(
                                animation: _radarController,
                                builder: (context, child) {
                                  return CustomPaint(
                                    painter: RadarPainter(
                                      angle: _radarController.value * 2 * pi,
                                      isDark: isDark,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // AI Log display
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('> AI Tarama Motoru aktif...', style: TextStyle(fontFamily: 'monospace', fontSize: 11, color: Colors.green)),
                              SizedBox(height: 2),
                              Text('> Taktik eğilimler izleniyor.', style: TextStyle(fontFamily: 'monospace', fontSize: 11, color: Colors.green)),
                              SizedBox(height: 2),
                              Text('> Son fikstür verileri yükleniyor...', style: TextStyle(fontFamily: 'monospace', fontSize: 11, color: Colors.green)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Match predictions Header
                Row(
                  children: [
                    Icon(Icons.auto_awesome_rounded, color: theme.colorScheme.primary, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      'Yapay Zeka Fikstür Analizleri',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Loader / List
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  Column(
                    children: List.generate(_matches.length, (index) {
                      final match = _matches[index];
                      final isExpanded = _expandedIndex == index;

                      return Card(
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 12),
                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            setState(() {
                              _expandedIndex = isExpanded ? -1 : index;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Teams & Date
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        "${match.team1} - ${match.team2}",
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      match.date,
                                      style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),

                                // Probability chart bar
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: Container(
                                    height: 8,
                                    width: double.infinity,
                                    color: Colors.grey.withValues(alpha: 0.1),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          flex: match.homeProb,
                                          child: Container(color: const Color(0xFF10B981)),
                                        ),
                                        Expanded(
                                          flex: match.drawProb,
                                          child: Container(color: Colors.grey),
                                        ),
                                        Expanded(
                                          flex: match.awayProb,
                                          child: Container(color: Colors.blueAccent),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),

                                // Percent labels
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('%${match.homeProb} (MS 1)', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF10B981))),
                                    Text('%${match.drawProb} (X)', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.grey)),
                                    Text('%${match.awayProb} (MS 2)', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.blueAccent)),
                                  ],
                                ),

                                // Expandable AI Analysis
                                AnimatedCrossFade(
                                  duration: const Duration(milliseconds: 300),
                                  crossFadeState: isExpanded
                                      ? CrossFadeState.showSecond
                                      : CrossFadeState.showFirst,
                                  firstChild: const SizedBox.shrink(),
                                  secondChild: Padding(
                                    padding: const EdgeInsets.only(top: 14),
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.04),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.08),
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Yapay Zeka Yorumu:',
                                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            match.analysis,
                                            style: TextStyle(
                                              fontSize: 13,
                                              height: 1.45,
                                              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.9),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),

                // Metrics summary
                const SizedBox(height: 16),
                Card(
                  elevation: 0,
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Yapay Zeka Başarı Oranları',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 16),
                        _buildMetricRow('Toplam Maç Analizi', '38', 1.0, Colors.blueAccent),
                        const SizedBox(height: 12),
                        _buildMetricRow('AI Tahmin İsabeti', '%68.4', 0.684, theme.colorScheme.primary),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricRow(String label, String value, double progress, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
            Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: Colors.grey.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class RadarPainter extends CustomPainter {
  final double angle;
  final bool isDark;

  RadarPainter({required this.angle, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double cy = size.height / 2;
    final double r = min(cx, cy);

    final linePaint = Paint()
      ..color = Colors.blueAccent.withValues(alpha: 0.2)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    // Circles
    canvas.drawCircle(Offset(cx, cy), r, linePaint);
    canvas.drawCircle(Offset(cx, cy), r * 0.66, linePaint);
    canvas.drawCircle(Offset(cx, cy), r * 0.33, linePaint);

    // Crosshairs
    canvas.drawLine(Offset(cx - r, cy), Offset(cx + r, cy), linePaint);
    canvas.drawLine(Offset(cx, cy - r), Offset(cx, cy + r), linePaint);

    // Radar Sweeper cone (rotating)
    final sweepPaint = Paint()
      ..shader = SweepGradient(
        center: Alignment.center,
        startAngle: 0.0,
        endAngle: pi / 2,
        colors: [
          Colors.blueAccent.withValues(alpha: 0.4),
          Colors.blueAccent.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTRB(0, 0, size.width, size.height));

    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(angle);
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: r),
      -pi / 4,
      pi / 2,
      true,
      sweepPaint,
    );
    canvas.restore();

    // Targets detected (blips)
    final dotPaint = Paint()
      ..color = Colors.blueAccent
      ..style = PaintingStyle.fill;
    
    // Draw 3 static simulated target blips
    canvas.drawCircle(Offset(cx - r * 0.4, cy - r * 0.4), 3, dotPaint);
    canvas.drawCircle(Offset(cx + r * 0.6, cy - r * 0.1), 2.5, dotPaint);
    canvas.drawCircle(Offset(cx + r * 0.2, cy + r * 0.5), 3, dotPaint);
  }

  @override
  bool shouldRepaint(covariant RadarPainter oldDelegate) {
    return oldDelegate.angle != angle;
  }
}
