import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import 'dart:math' as math;

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  late AnimationController _particleController;
  late AnimationController _cardController;
  late Animation<double> _cardRotation;

  final List<_OnboardingData> _pages = const [
    _OnboardingData(
      emoji: '🔍',
      title: 'Hayalindeki Ürünü\nBul',
      subtitle:
          'Binlerce ikinci el ürün arasından arama yap. Konumuna en yakın ilanları anında keşfet.',
      gradient: [Color(0xFFFF5E00), Color(0xFFFFB800)],
      particleColor: Color(0xFFFF7A2F),
    ),
    _OnboardingData(
      emoji: '📸',
      title: 'İlanını Saniyeler\niçinde Ver',
      subtitle:
          'Fotoğraf çek, fiyat belirle, yayınla. Bu kadar basit! Ürünlerini kolayca sat.',
      gradient: [Color(0xFF6C63FF), Color(0xFF9C96FF)],
      particleColor: Color(0xFF8B84FF),
    ),
    _OnboardingData(
      emoji: '💬',
      title: 'Güvenle Al,\nGüvenle Sat',
      subtitle:
          'Satıcıyla direkt mesajlaş, pazarlık yap. Güvenli alışverişin tadını çıkar.',
      gradient: [Color(0xFF00C9A7), Color(0xFF00E5C5)],
      particleColor: Color(0xFF00D9B5),
    ),
  ];

  @override
  void initState() {
    super.initState();

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _cardController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _cardRotation = Tween<double>(begin: -0.06, end: 0.06).animate(
      CurvedAnimation(parent: _cardController, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _particleController.dispose();
    _cardController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyOnboardingDone, true);
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_currentPage];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── Animated Particle Background ─────────────────────────────
          AnimatedBuilder(
            animation: _particleController,
            builder: (context, _) {
              return CustomPaint(
                painter: _ParticlePainter(
                  progress: _particleController.value,
                  color: page.particleColor,
                ),
                size: Size.infinite,
              );
            },
          ),

          // ── Gradient background glow ──────────────────────────────────
          AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.4),
                radius: 0.9,
                colors: [
                  page.gradient.first.withOpacity(0.18),
                  Colors.transparent,
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Skip button
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: TextButton(
                      onPressed: _finish,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                              color: AppColors.divider.withOpacity(0.5)),
                        ),
                      ),
                      child: const Text('Geç',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),

                // Page View
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _pages.length,
                    onPageChanged: (i) => setState(() => _currentPage = i),
                    itemBuilder: (context, index) {
                      return _OnboardingPage(
                        data: _pages[index],
                        cardRotation: _cardRotation,
                        isActive: index == _currentPage,
                      );
                    },
                  ),
                ),

                // Bottom Controls
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 0, 32, 40),
                  child: Column(
                    children: [
                      // Page Indicator
                      SmoothPageIndicator(
                        controller: _pageController,
                        count: _pages.length,
                        effect: ExpandingDotsEffect(
                          activeDotColor: page.gradient.first,
                          dotColor: AppColors.surfaceVariant,
                          dotHeight: 8,
                          dotWidth: 8,
                          expansionFactor: 3,
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Next / Finish Button
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOutCubic,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: page.gradient,
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: page.gradient.first.withOpacity(0.45),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () {
                              if (_currentPage < _pages.length - 1) {
                                _pageController.nextPage(
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.easeOutCubic,
                                );
                              } else {
                                _finish();
                              }
                            },
                            child: SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: Center(
                                child: Text(
                                  _currentPage < _pages.length - 1
                                      ? 'Devam Et →'
                                      : 'Hemen Başla 🚀',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Onboarding Page ─────────────────────────────────────────────────────────

class _OnboardingPage extends StatefulWidget {
  final _OnboardingData data;
  final Animation<double> cardRotation;
  final bool isActive;

  const _OnboardingPage({
    required this.data,
    required this.cardRotation,
    required this.isActive,
  });

  @override
  State<_OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<_OnboardingPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _entryController;
  late Animation<double> _entryScale;
  late Animation<double> _entryOpacity;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _entryScale = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _entryController, curve: Curves.elasticOut),
    );
    _entryOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _entryController, curve: Curves.easeOut),
    );
    _entryController.forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 3D Rotating Card
          AnimatedBuilder(
            animation: widget.cardRotation,
            builder: (context, child) {
              return Transform(
                alignment: FractionalOffset.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(widget.cardRotation.value)
                  ..rotateZ(widget.cardRotation.value * 0.3),
                child: child,
              );
            },
            child: FadeTransition(
              opacity: _entryOpacity,
              child: ScaleTransition(
                scale: _entryScale,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: widget.data.gradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(
                        color: widget.data.gradient.first.withOpacity(0.5),
                        blurRadius: 50,
                        spreadRadius: 5,
                        offset: const Offset(0, 12),
                      ),
                      BoxShadow(
                        color: widget.data.gradient.last.withOpacity(0.3),
                        blurRadius: 30,
                        spreadRadius: -5,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Speküler parlaklık
                      Positioned(
                        top: 12,
                        left: 12,
                        right: 60,
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.white.withOpacity(0.3),
                                Colors.transparent,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                      Center(
                        child: Text(
                          widget.data.emoji,
                          style: const TextStyle(fontSize: 80),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 52),

          FadeTransition(
            opacity: _entryOpacity,
            child: Text(
              widget.data.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.bold,
                height: 1.3,
                letterSpacing: -0.5,
              ),
            ),
          ),

          const SizedBox(height: 16),

          FadeTransition(
            opacity: _entryOpacity,
            child: Text(
              widget.data.subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 15,
                height: 1.65,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Particle Painter ─────────────────────────────────────────────────────────

class _ParticlePainter extends CustomPainter {
  final double progress;
  final Color color;
  static final _rng = math.Random(42);
  static final List<_Particle> _particles = List.generate(
    28,
    (i) => _Particle(
      x: _rng.nextDouble(),
      y: _rng.nextDouble(),
      radius: _rng.nextDouble() * 3 + 1,
      speed: _rng.nextDouble() * 0.12 + 0.04,
      opacity: _rng.nextDouble() * 0.4 + 0.1,
      phase: _rng.nextDouble(),
    ),
  );

  const _ParticlePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _particles) {
      final t = (progress + p.phase) % 1.0;
      final y = (p.y - t * p.speed) % 1.0;
      final x = p.x + math.sin(t * math.pi * 2 + p.phase * 6) * 0.04;

      final paint = Paint()
        ..color = color.withOpacity(p.opacity * (1 - (t * 0.6)))
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(x * size.width, y * size.height),
        p.radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class _Particle {
  final double x, y, radius, speed, opacity, phase;
  const _Particle({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.opacity,
    required this.phase,
  });
}

// ─── Data Model ───────────────────────────────────────────────────────────────

class _OnboardingData {
  final String emoji;
  final String title;
  final String subtitle;
  final List<Color> gradient;
  final Color particleColor;

  const _OnboardingData({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.particleColor,
  });
}
