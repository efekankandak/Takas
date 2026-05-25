import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/product_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/product_card.dart';

class ProfileScreen extends StatefulWidget {
  final String? userId;

  const ProfileScreen({super.key, this.userId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final uid = widget.userId ?? auth.user?.id ?? '';
      if (uid.isNotEmpty) {
        context.read<ProductProvider>().loadProductsByUser(uid);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isMyProfile = widget.userId == null;
    final provider = context.watch<ProductProvider>();

    final user = auth.user;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            expandedHeight: 0,
            floating: true,
            pinned: true,
            leading: widget.userId != null
                ? IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                    onPressed: () => context.pop(),
                  )
                : null,
            title: Text(isMyProfile ? 'Profilim' : 'Satıcı Profili'),
            actions: isMyProfile
                ? [
                    IconButton(
                      icon: const Icon(Icons.settings_outlined),
                      onPressed: () => _showSettingsSheet(context, auth),
                    ),
                  ]
                : null,
          ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                // Profile Header
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Avatar
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          GestureDetector(
                            onTap: isMyProfile
                                ? () => context.push('/profile/edit')
                                : null,
                            child: CircleAvatar(
                              radius: 50,
                              backgroundColor: AppColors.surfaceVariant,
                              backgroundImage: user?.avatarUrl != null
                                  ? CachedNetworkImageProvider(user!.avatarUrl!)
                                  : null,
                              child: user?.avatarUrl == null
                                  ? Text(
                                      user?.name.isNotEmpty == true
                                          ? user!.name[0].toUpperCase()
                                          : '?',
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                      fontSize: 36,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                : null,
                            ),
                          ),
                          if (isMyProfile)
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: () => context.push('/profile/edit'),
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: AppColors.background, width: 2),
                                  ),
                                  child: const Icon(Icons.edit,
                                      color: Colors.white, size: 14),
                                ),
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            user?.name ?? 'Misafir',
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (user?.isVerified == true) ...[
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.verified,
                              color: Colors.blue,
                              size: 20,
                            ),
                          ],
                        ],
                      ),

                      if (user?.city != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.location_on,
                                color: AppColors.textHint, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              user!.city!,
                              style: const TextStyle(
                                color: AppColors.textHint,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 20),

                      // Stats Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _StatItem(
                            value: provider.products.length.toString(),
                            label: 'İlan',
                          ),
                          _StatDivider(),
                          _StatItem(
                            value:
                                '${(user?.rating ?? 0.0).toStringAsFixed(1)} ⭐',
                            label: 'Puan',
                          ),
                          _StatDivider(),
                          _StatItem(
                            value: user?.createdAt != null
                                ? user!.createdAt.year.toString()
                                : DateTime.now().year.toString(),
                            label: 'Üyelik',
                          ),
                        ],
                      ),

                      if (!isMyProfile) ...[
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Lütfen ilgilendiğiniz ilan üzerinden mesaj gönderin.'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.chat_bubble_outline,
                              size: 16),
                          label: const Text('Mesaj Gönder'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(200, 46),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Tab Bar
                TabBar(
                  controller: _tabController,
                  tabs: const [
                    Tab(text: 'İlanlar'),
                    Tab(text: 'Değerlendirmeler'),
                  ],
                  indicatorColor: AppColors.primary,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.textHint,
                  indicatorSize: TabBarIndicatorSize.tab,
                ),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            // Listings Tab
            provider.products.isEmpty
                ? const Center(
                    child: Text(
                      'Henüz ilan yok',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.72,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: provider.products.length,
                    itemBuilder: (context, index) {
                      final product = provider.products[index];
                      return ProductCard(
                        product: product,
                        onTap: () =>
                            context.push('/product/${product.id}'),
                      );
                    },
                  ),

            // Reviews Tab
            const Center(
              child: Text(
                'Henüz değerlendirme bulunmuyor',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
        ],
      ),
    );
  }

  void _showSettingsSheet(BuildContext context, AuthProvider auth) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          top: 16,
          // floating nav bar height (~64px) + its vertical margins (~24px) + system safe area
          bottom: MediaQuery.of(context).padding.bottom + 100,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            _SettingsItem(
              icon: Icons.person_outline,
              label: 'Profili Düzenle',
              onTap: () {
                Navigator.pop(ctx);
                context.push('/profile/edit');
              },
            ),
            _SettingsItem(
              icon: Icons.notifications_outlined,
              label: 'Bildirimler',
              onTap: () {
                Navigator.pop(ctx);
                context.push('/profile/notifications');
              },
            ),
            _SettingsItem(
              icon: Icons.security_outlined,
              label: 'Güvenlik',
              onTap: () {
                Navigator.pop(ctx);
                context.push('/profile/security');
              },
            ),
            _SettingsItem(
              icon: Icons.help_outline,
              label: 'Yardım & Destek',
              onTap: () {
                Navigator.pop(ctx);
                context.push('/profile/help');
              },
            ),
            const Divider(color: AppColors.divider),
            _SettingsItem(
              icon: Icons.logout,
              label: 'Çıkış Yap',
              isDestructive: true,
              onTap: () {
                Navigator.pop(ctx);
                auth.logout();
                context.go('/login');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Bu özellik çok yakında eklenecektir 🚀'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;

  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textHint,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      width: 1,
      color: AppColors.divider,
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  const _SettingsItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? AppColors.error : AppColors.textSecondary,
      ),
      title: Text(
        label,
        style: TextStyle(
          color: isDestructive ? AppColors.error : AppColors.textPrimary,
          fontSize: 15,
        ),
      ),
      trailing: isDestructive
          ? null
          : const Icon(Icons.chevron_right, color: AppColors.textHint),
      onTap: onTap,
    );
  }
}

class _ReviewItem extends StatelessWidget {
  final int index;
  const _ReviewItem({required this.index});

  @override
  Widget build(BuildContext context) {
    final reviews = [
      {
        'name': 'Ayşe K.',
        'rating': 5,
        'comment': 'Çok hızlı ve güvenilir satış. Ürün tanımlandığı gibi geldi. Kesinlikle tavsiye ederim!',
        'ago': '3 gün önce',
      },
      {
        'name': 'Mehmet D.',
        'rating': 4,
        'comment': 'İletişim iyiydi, ürün biraz geç geldi ama genel olarak memnunum.',
        'ago': '1 hafta önce',
      },
      {
        'name': 'Zeynep A.',
        'rating': 5,
        'comment': 'Mükemmel! Sıfır ayarında ürün, çok teşekkürler.',
        'ago': '2 hafta önce',
      },
    ];

    if (index >= reviews.length) return const SizedBox.shrink();
    final review = reviews[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primary.withOpacity(0.2),
                child: Text(
                  (review['name'] as String)[0],
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review['name'] as String,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    Row(
                      children: List.generate(
                        review['rating'] as int,
                        (_) => const Icon(Icons.star,
                            color: AppColors.warning, size: 12),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                review['ago'] as String,
                style: const TextStyle(
                  color: AppColors.textHint,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            review['comment'] as String,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
