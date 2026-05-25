import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../../providers/product_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/notification_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/location_service.dart';
import '../../../shared/widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _city = 'İstanbul';
  String _district = 'Türkiye';
  bool _isLocating = false;

  // Ses tanıma
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initLocationAndProducts();
      _speech.initialize();
    });
  }

  Future<void> _startListening() async {
    final available = await _speech.initialize(
      onError: (_) => setState(() => _isListening = false),
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          setState(() => _isListening = false);
        }
      },
    );
    if (!available || !mounted) return;

    setState(() => _isListening = true);
    _speech.listen(
      onResult: (result) {
        if (result.finalResult && result.recognizedWords.isNotEmpty) {
          setState(() => _isListening = false);
          _speech.stop();
          // Tanınan metni arama ekranına geçir
          context.push('/search',
              extra: {'query': result.recognizedWords});
        }
      },
      localeId: 'tr_TR',
      pauseFor: const Duration(seconds: 3),
    );
  }

  Future<void> _initLocationAndProducts() async {
    final provider = context.read<ProductProvider>();
    setState(() => _isLocating = true);
    try {
      final position = await LocationService.getCurrentPosition();
      if (position != null) {
        final placemark = await LocationService.getPlacemarkFromCoordinates(
            position.latitude, position.longitude);
        if (placemark != null) {
          setState(() {
            _city = placemark.administrativeArea ??
                placemark.subAdministrativeArea ??
                'Bilinmiyor';
            _district =
                placemark.subAdministrativeArea ?? placemark.locality ?? 'Konum';
          });
          provider.setUserLocation(_city, _district);
          return;
        }
      }
    } catch (e) {
      debugPrint('Ana ekran konum hatası: $e');
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
    provider.loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => context.read<ProductProvider>().loadProducts(),
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── Header ─────────────────────────────────────────────
              SliverToBoxAdapter(child: _buildHeader(context)),

                  // ── Sticky Search Bar (SliverPersistentHeader) ─────────
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _SearchBarDelegate(
                      onTap: () => context.push('/search'),
                      onMicTap: _startListening,
                      isListening: _isListening,
                    ),
                  ),

                  // ── Categories ─────────────────────────────────────────
                  _buildSectionTitle('Kategoriler', topPadding: 16),
                  _buildCategories(context),

                  // ── Products ───────────────────────────────────────────
                  _buildSectionTitle('Sizin İçin Seçilenler 🌟', topPadding: 24),
                  _buildProductGrid(context),

              // Bottom space for floating nav bar
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final name = auth.user?.name.split(' ').first ?? 'Misafir';

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Merhaba, $name 👋',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.location_on,
                        color: AppColors.primary, size: 12),
                  ),
                  const SizedBox(width: 8),
                  _isLocating
                      ? const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AppColors.primary),
                        )
                      : Text(
                          '$_district, $_city',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ],
              ),
            ],
          ),
          const Spacer(),
          Consumer<NotificationProvider>(
            builder: (context, notifProvider, _) {
              return GestureDetector(
                onTap: () => context.push('/notifications'),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: AppColors.divider.withOpacity(0.3)),
                      ),
                      child: const Icon(Icons.notifications_outlined,
                          color: AppColors.textPrimary),
                    ),
                    if (notifProvider.unreadCount > 0)
                      Positioned(
                        top: -2,
                        right: -2,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppColors.background, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  SliverToBoxAdapter _buildCategories(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 110,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          itemCount: AppConstants.categories.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              final isSelected = provider.selectedCategoryId.isEmpty;
              return _CategoryChip(
                emoji: '🔥',
                label: 'Hepsi',
                isSelected: isSelected,
                onTap: () => provider.selectCategory(''),
              );
            }
            final cat = AppConstants.categories[index - 1];
            final isSelected =
                provider.selectedCategoryId == cat['id'].toString();
            return _CategoryChip(
              emoji: cat['icon'] as String,
              label: cat['name'] as String,
              isSelected: isSelected,
              onTap: () => provider.selectCategory(cat['id'].toString()),
            );
          },
        ),
      ),
    );
  }

  SliverToBoxAdapter _buildSectionTitle(String title,
      {double topPadding = 16}) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, topPadding, 24, 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
            if (title.contains('Seçilenler'))
              GestureDetector(
                onTap: () {
                  context.read<ProductProvider>().selectCategory('');
                  context.push('/search');
                },
                child: const Text(
                  'Tümünü Gör',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductGrid(BuildContext context) {
    final provider = context.watch<ProductProvider>();

    if (provider.isLoading) {
      return SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        sliver: SliverGrid(
          delegate: SliverChildBuilderDelegate(
            (_, __) => const ProductCardSkeleton(),
            childCount: 6,
          ),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.68,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
        ),
      );
    }

    if (provider.products.isEmpty) {
      return SliverToBoxAdapter(
        child: SizedBox(
          height: 300,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Text('🔍', style: TextStyle(fontSize: 48)),
              SizedBox(height: 16),
              Text(
                'Bu kategoride ilan bulunamadı',
                style:
                    TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final product = provider.products[index];
            return ProductCard(
              product: product,
              onTap: () => context.push('/product/${product.id}'),
            );
          },
          childCount: provider.products.length,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.68,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
      ),
    );
  }
}

// ─── Sticky Search Bar Delegate ───────────────────────────────────────────────

class _SearchBarDelegate extends SliverPersistentHeaderDelegate {
  final VoidCallback onTap;
  final VoidCallback onMicTap;
  final bool isListening;

  _SearchBarDelegate({
    required this.onTap,
    required this.onMicTap,
    required this.isListening,
  });

  @override
  double get minExtent => 64;
  @override
  double get maxExtent => 64;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    final isStuck = overlapsContent;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: isStuck
            ? AppColors.background.withOpacity(0.95)
            : Colors.transparent,
        border: isStuck
            ? const Border(
                bottom: BorderSide(color: AppColors.divider, width: 0.5))
            : null,
      ),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          // Arama alanı (geniş, tıklanabilir)
          Expanded(
            child: GestureDetector(
              onTap: onTap,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                      color: AppColors.divider.withOpacity(0.5), width: 1),
                  boxShadow: isStuck
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          )
                        ]
                      : null,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search,
                        color: AppColors.textHint, size: 22),
                    const SizedBox(width: 12),
                    const Text(
                      'Ne aramıştınız?',
                      style: TextStyle(
                        color: AppColors.textHint,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(width: 10),

          // Mikrofon butonu — ayrı, tıklanabilir
          GestureDetector(
            onTap: onMicTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isListening
                    ? AppColors.primary.withOpacity(0.2)
                    : AppColors.surfaceVariant.withOpacity(0.6),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isListening
                      ? AppColors.primary
                      : AppColors.divider.withOpacity(0.5),
                  width: 1,
                ),
              ),
              child: Icon(
                isListening ? Icons.mic : Icons.mic_none,
                color:
                    isListening ? AppColors.primary : AppColors.textPrimary,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_SearchBarDelegate oldDelegate) =>
      oldDelegate.isListening != isListening ||
      oldDelegate.onTap != onTap ||
      oldDelegate.onMicTap != onMicTap;
}

// ─── Category Chip ────────────────────────────────────────────────────────────

class _CategoryChip extends StatelessWidget {
  final String emoji;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.emoji,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : AppColors.surfaceVariant.withOpacity(0.5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryLight
                : AppColors.divider.withOpacity(0.3),
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withOpacity(0.2)
                    : AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: Text(emoji, style: const TextStyle(fontSize: 22)),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
