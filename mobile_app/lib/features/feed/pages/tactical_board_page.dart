import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

class TacticModel {
  final String title;
  final String formation;
  final String desc;
  final List<Offset> players;
  final List<Offset> pulsingPlayers;
  final List<Offset> opponents;
  final List<Offset> ball;
  final List<List<Offset>> paths; // Quad curves or lines
  final List<Offset> shootPath;   // Shoot line

  TacticModel({
    required this.title,
    required this.formation,
    required this.desc,
    required this.players,
    required this.pulsingPlayers,
    required this.opponents,
    required this.ball,
    required this.paths,
    required this.shootPath,
  });
}

class TacticalBoardPage extends StatefulWidget {
  const TacticalBoardPage({super.key});

  @override
  State<TacticalBoardPage> createState() => _TacticalBoardPageState();
}

class _TacticalBoardPageState extends State<TacticalBoardPage> with SingleTickerProviderStateMixin {
  late PageController _pageController;
  int _currentIndex = 0;
  late AnimationController _animController;
  String _selectedTag = '#Gegenpress';

  static const Map<String, String> _tacticalDescriptions = {
    '#Gegenpress': 'Top kaybedildiğinde şok pres uygulayarak topu 6 saniye içinde geri kazanmayı hedefleyen yoğun baskı taktiği.',
    '#LowBlock': 'Kendi yarı alanında dar mesafelerle savunma hattı kurarak rakibe boş alan bırakmayan savunma düzeni.',
    '#Sahte9': 'Forvetin geriye gelip oyun kurucu gibi davranmasıyla rakip stoperleri alan dışına çekme taktiği.',
    '#GeçişOyunu': 'Top kazanıldığı anda hızlı, dikine paslarla en kısa sürede rakip kaleye hücum etme stratejisi.',
    '#AlanKapatma': 'Rakibe pres yapmak yerine pas kanallarını tıkayarak oyun kurmasını engelleme planı.',
    '#GenişHücum': 'Kanat oyuncularının taç çizgisine yaslanarak rakip savunma bloğunu enlemesine esnetme taktiği.',
  };

  final List<TacticModel> _tactics = [
    TacticModel(
      title: "Hücum Planı",
      formation: "4-3-3 Ofansif",
      desc: "Top kaybından sonra 3. bölgede Gegenpressing uygulanır. Bek oyuncuları hücuma bindirirken, kanat forvetler içeri kat ederek gol arar.",
      players: [const Offset(45, 28)],
      pulsingPlayers: [const Offset(20, 20), const Offset(60, 25)],
      opponents: [const Offset(35, 26), const Offset(55, 40), const Offset(72, 28)],
      ball: [const Offset(82, 46)],
      paths: [
        [const Offset(20, 20), const Offset(35, 15), const Offset(45, 28)], // Quad bezier representation
        [const Offset(45, 28), const Offset(60, 25)],
      ],
      shootPath: [const Offset(60, 25), const Offset(80, 45)],
    ),
    TacticModel(
      title: "Kanat Akını",
      formation: "4-4-2 Klasik",
      desc: "Orta saha ve kanat oyuncularının derinlemesine paslarıyla hücum şekillenir. Kanattan yapılan ortalarla çift santrafor gol arar.",
      players: [const Offset(30, 35), const Offset(80, 50)],
      pulsingPlayers: [const Offset(50, 55), const Offset(88, 35)],
      opponents: [const Offset(45, 28), const Offset(68, 42), const Offset(84, 18)],
      ball: [],
      paths: [
        [const Offset(30, 35), const Offset(50, 55)],
        [const Offset(50, 55), const Offset(75, 60), const Offset(80, 50)],
      ],
      shootPath: [const Offset(80, 50), const Offset(88, 35)],
    ),
    TacticModel(
      title: "Hızlı Geçiş",
      formation: "3-5-2 Kontra",
      desc: "Kalabalık orta saha ile top kazanılır. Hızlı ve dikine paslarla savunma arkasına sarkan iki forvet buluşturulur.",
      players: [const Offset(15, 35), const Offset(92, 32)],
      pulsingPlayers: [const Offset(40, 35), const Offset(85, 20)],
      opponents: [const Offset(30, 45), const Offset(60, 28), const Offset(80, 45)],
      ball: [],
      paths: [
        [const Offset(15, 35), const Offset(40, 35)],
        [const Offset(40, 35), const Offset(65, 20), const Offset(85, 20)],
      ],
      shootPath: [const Offset(85, 20), const Offset(92, 32)],
    ),
    TacticModel(
      title: "Oyun Kurucu",
      formation: "4-2-3-1 Taktiksel",
      desc: "Çift pivot ile savunma güvenliği sağlanır. Yaratıcı 10 numara üzerinden şekillenen ataklarla tek santrafor desteklenir.",
      players: [const Offset(20, 35), const Offset(85, 35)],
      pulsingPlayers: [const Offset(42, 35), const Offset(65, 20)],
      opponents: [const Offset(35, 20), const Offset(55, 50), const Offset(75, 25)],
      ball: [],
      paths: [
        [const Offset(20, 35), const Offset(42, 35)],
        [const Offset(42, 35), const Offset(65, 35), const Offset(65, 20)],
      ],
      shootPath: [const Offset(65, 20), const Offset(85, 35)],
    ),
    TacticModel(
      title: "Katı Defans",
      formation: "5-3-2 Blok",
      desc: "Derin ve kalabalık savunma hattıyla rakip hücumcular kilitlenir. Kazanılan toplarla ani kontra atak fırsatları aranır.",
      players: [const Offset(15, 20), const Offset(12, 35)],
      pulsingPlayers: [const Offset(30, 50), const Offset(75, 55)],
      opponents: [const Offset(40, 20), const Offset(45, 38), const Offset(65, 25)],
      ball: [],
      paths: [
        [const Offset(15, 20), const Offset(12, 35)],
        [const Offset(12, 35), const Offset(30, 50)],
      ],
      shootPath: [const Offset(30, 50), const Offset(75, 55)],
    ),
    TacticModel(
      title: "Dar Elmas",
      formation: "4-1-2-1-2",
      desc: "Orta sahada elmas diziliş ile sayısal üstünlük kurulur. Kısa ve hızlı paslarla merkezden ceza sahasına sızma hedeflenir.",
      players: [const Offset(30, 35), const Offset(85, 35)],
      pulsingPlayers: [const Offset(45, 20), const Offset(45, 50), const Offset(60, 35)],
      opponents: [const Offset(38, 12), const Offset(52, 56), const Offset(70, 28)],
      ball: [],
      paths: [
        [const Offset(30, 35), const Offset(45, 20)],
        [const Offset(45, 20), const Offset(45, 50)],
        [const Offset(45, 50), const Offset(60, 35)],
      ],
      shootPath: [const Offset(60, 35), const Offset(85, 35)],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Taktik Tahtası',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Pitch Slider Area
              AspectRatio(
                aspectRatio: 1.35,
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      children: [
                        // Sliding Pitch Page View
                        PageView.builder(
                          controller: _pageController,
                          itemCount: _tactics.length,
                          onPageChanged: (index) {
                            setState(() {
                              _currentIndex = index;
                            });
                          },
                          itemBuilder: (context, index) {
                            return AnimatedBuilder(
                              animation: _animController,
                              builder: (context, child) {
                                return CustomPaint(
                                  painter: PitchPainter(
                                    tactic: _tactics[index],
                                    animValue: _animController.value,
                                    isDark: isDark,
                                    primaryColor: theme.colorScheme.primary,
                                  ),
                                );
                              },
                            );
                          },
                        ),
                        
                        // Prev / Next Floating Buttons
                        Positioned(
                          left: 8,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: IconButton.filled(
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.black.withValues(alpha: 0.5),
                              ),
                              onPressed: () {
                                _pageController.previousPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              },
                              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 16),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 8,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: IconButton.filled(
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.black.withValues(alpha: 0.5),
                              ),
                              onPressed: () {
                                _pageController.nextPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              },
                              icon: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Indicators (Dots)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _tactics.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentIndex == index ? 16 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _currentIndex == index
                          ? theme.colorScheme.primary
                          : theme.colorScheme.primary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Tactic details card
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
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _tactics[_currentIndex].title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _tactics[_currentIndex].formation,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 16),
                      Text(
                        _tactics[_currentIndex].desc,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          height: 1.5,
                          color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Tactical tags preview card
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
                        'Popüler Taktik Terimleri',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildTag(theme, '#Gegenpress'),
                          _buildTag(theme, '#LowBlock'),
                          _buildTag(theme, '#Sahte9'),
                          _buildTag(theme, '#GeçişOyunu'),
                          _buildTag(theme, '#AlanKapatma'),
                          _buildTag(theme, '#GenişHücum'),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1),
                      const SizedBox(height: 16),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: theme.colorScheme.primary.withValues(alpha: 0.15),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                color: theme.colorScheme.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _selectedTag,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _tacticalDescriptions[_selectedTag] ?? '',
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        height: 1.4,
                                        color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTag(ThemeData theme, String label) {
    final isSelected = _selectedTag == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTag = label;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.05),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.1),
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
          ),
        ),
      ),
    );
  }
}

class PitchPainter extends CustomPainter {
  final TacticModel tactic;
  final double animValue;
  final bool isDark;
  final Color primaryColor;

  PitchPainter({
    required this.tactic,
    required this.animValue,
    required this.isDark,
    required this.primaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Paints
    final bgPaint = Paint()..color = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
    final linePaint = Paint()
      ..color = isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final pathPaint = Paint()
      ..color = primaryColor
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final shootPaint = Paint()
      ..color = Colors.blueAccent
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final playerPaint = Paint()
      ..color = isDark ? const Color(0xFF1E293B) : Colors.white;

    final playerStrokePaint = Paint()
      ..color = primaryColor
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Background
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    // Field markings
    final fieldRect = Rect.fromLTRB(w * 0.02, h * 0.03, w * 0.98, h * 0.97);
    canvas.drawRect(fieldRect, linePaint);

    // Halfway line
    canvas.drawLine(Offset(w * 0.5, h * 0.03), Offset(w * 0.5, h * 0.97), linePaint);
    
    // Center circle
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), h * 0.15, linePaint);
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), 1.5, linePaint);

    // Penalty box left
    canvas.drawRect(Rect.fromLTRB(w * 0.02, h * 0.22, w * 0.18, h * 0.78), linePaint);
    canvas.drawRect(Rect.fromLTRB(w * 0.02, h * 0.33, w * 0.08, h * 0.67), linePaint);

    // Penalty box right
    canvas.drawRect(Rect.fromLTRB(w * 0.82, h * 0.22, w * 0.98, h * 0.78), linePaint);
    canvas.drawRect(Rect.fromLTRB(w * 0.92, h * 0.33, w * 0.98, h * 0.67), linePaint);

    // Drawing player pass paths (Bezier or straight)
    for (var pts in tactic.paths) {
      if (pts.length == 3) {
        // Quad bezier path
        final start = _scaleOffset(pts[0], w, h);
        final control = _scaleOffset(pts[1], w, h);
        final end = _scaleOffset(pts[2], w, h);
        final path = Path()
          ..moveTo(start.dx, start.dy)
          ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
        
        _drawDashedPath(canvas, path, pathPaint);
      } else if (pts.length == 2) {
        // Straight path
        final start = _scaleOffset(pts[0], w, h);
        final end = _scaleOffset(pts[1], w, h);
        final path = Path()
          ..moveTo(start.dx, start.dy)
          ..lineTo(end.dx, end.dy);

        _drawDashedPath(canvas, path, pathPaint);
      }
    }

    // Drawing shoot path with animated dash offset
    if (tactic.shootPath.length == 2) {
      final start = _scaleOffset(tactic.shootPath[0], w, h);
      final end = _scaleOffset(tactic.shootPath[1], w, h);
      
      // Interpolate shooting ball along the line based on animValue
      final t = (animValue * 1.5) % 1.0;
      final currentPos = Offset.lerp(start, end, t)!;

      canvas.drawLine(start, end, shootPaint);

      // Draw shot target
      final targetPaint = Paint()
        ..color = Colors.blueAccent.withValues(alpha: 0.3)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(end, 8, targetPaint);
      canvas.drawCircle(end, 2, Paint()..color = Colors.blueAccent);

      // Draw ball traveling along shoot path
      final ballPaint = Paint()
        ..color = Colors.orangeAccent
        ..style = PaintingStyle.fill;
      canvas.drawCircle(currentPos, 4, ballPaint);
      canvas.drawCircle(currentPos, 4, Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 1);
    }

    // Draw Opponent X marks
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    for (var opp in tactic.opponents) {
      final pos = _scaleOffset(opp, w, h);
      textPainter.text = TextSpan(
        text: 'X',
        style: TextStyle(
          color: Colors.red.withValues(alpha: 0.45),
          fontWeight: FontWeight.bold,
          fontSize: 10,
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, pos - Offset(textPainter.width / 2, textPainter.height / 2));
    }

    // Draw static players
    for (var player in tactic.players) {
      final pos = _scaleOffset(player, w, h);
      canvas.drawCircle(pos, 6, playerPaint);
      canvas.drawCircle(pos, 6, playerStrokePaint);
    }

    // Draw pulsing players
    for (var player in tactic.pulsingPlayers) {
      final pos = _scaleOffset(player, w, h);
      final pulseRadius = 6.0 + 3.0 * sin(animValue * 2 * pi);
      
      final pulsePaint = Paint()
        ..color = primaryColor.withValues(alpha: 0.15)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(pos, pulseRadius, pulsePaint);
      
      canvas.drawCircle(pos, 6, playerPaint);
      canvas.drawCircle(pos, 6, playerStrokePaint);
    }

    // Draw extra ball (if any)
    for (var b in tactic.ball) {
      final pos = _scaleOffset(b, w, h);
      canvas.drawCircle(pos, 3, Paint()..color = Colors.orangeAccent);
    }
  }

  Offset _scaleOffset(Offset orig, double w, double h) {
    return Offset(orig.dx / 100 * w, orig.dy / 70 * h);
  }

  // Draw dashed line helper
  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    const double dashWidth = 5.0;
    const double dashSpace = 4.0;
    double distance = 0.0;
    
    for (final PathMetric pathMetric in path.computeMetrics()) {
      while (distance < pathMetric.length) {
        final double len = min(dashWidth, pathMetric.length - distance);
        final Path extract = pathMetric.extractPath(distance, distance + len);
        canvas.drawPath(extract, paint);
        distance += dashWidth + dashSpace;
      }
      distance = 0.0;
    }
  }

  @override
  bool shouldRepaint(covariant PitchPainter oldDelegate) {
    return oldDelegate.animValue != animValue ||
        oldDelegate.tactic != tactic ||
        oldDelegate.isDark != isDark;
  }
}
