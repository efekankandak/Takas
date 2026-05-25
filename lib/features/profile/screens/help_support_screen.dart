import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  // ─── URL / Mail / Phone helpers ──────────────────────────────────────────────

  Future<void> _launchUrl(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bağlantı açılamadı')),
        );
      }
    }
  }

  Future<void> _launchMail(BuildContext context) async {
    const email = 'destek@takas.com';
    const subject = 'Takaş Uygulama Destek Talebi';
    final uri = Uri(
      scheme: 'mailto',
      path: email,
      query: 'subject=${Uri.encodeComponent(subject)}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      // Kopyala fallback
      await Clipboard.setData(const ClipboardData(text: email));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('E-posta adresi kopyalandı: $email'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }

  // ─── FAQ Sheet ───────────────────────────────────────────────────────────────

  void _showFAQ(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (ctx, controller) => Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Sıkça Sorulan Sorular',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: const [
                  _FAQItem(
                    question: 'Takaş nasıl çalışır?',
                    answer:
                        'Takaş, ikinci el ürünlerinizi kolayca satmanızı ve başkalarının ilanlarına göz atmanızı sağlayan bir pazaryeridir. İlan verin, satıcıyla mesajlaşın ve anlaşın.',
                  ),
                  _FAQItem(
                    question: 'İlan vermek ücretsiz mi?',
                    answer:
                        'Evet! Takaş\'ta ilan vermek tamamen ücretsizdir. İstediğiniz kadar ilan yayınlayabilirsiniz.',
                  ),
                  _FAQItem(
                    question: 'Güvenli alışveriş nasıl yapabilirim?',
                    answer:
                        'Satıcı profilini inceleyin, değerlendirmelerine bakın. Yüksek değerlendirmeli ve onaylı satıcıları tercih edin. Mümkünse teslimi güvenli bir yerde yapın.',
                  ),
                  _FAQItem(
                    question: 'Hesabımı nasıl silebilirim?',
                    answer:
                        'Profil → Güvenlik → Hesabı Sil adımlarını takip edebilir veya destek@takas.com adresine mail atabilirsiniz.',
                  ),
                  _FAQItem(
                    question: 'İlan fotoğrafı yükleyemiyorum, ne yapmalıyım?',
                    answer:
                        'Uygulama ayarlarından fotoğraf galerisine erişim iznini kontrol edin. Sorun devam ederse destek ekibimizle iletişime geçin.',
                  ),
                  _FAQItem(
                    question: 'Dolandırıcılık şüphesi varsa ne yapmalıyım?',
                    answer:
                        'İlanı veya kullanıcıyı hemen "Şikayet Et" butonu ile bildirin. Ekibimiz 24 saat içinde inceleyecektir.',
                  ),
                  SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Live Support Sheet ──────────────────────────────────────────────────────

  void _showLiveSupport(BuildContext context) {
    final now = DateTime.now();
    final isOpen = now.weekday <= 5 && now.hour >= 9 && now.hour < 18;

    // WhatsApp ile canlı destek — kapalıyken mail'e düşer
    Future<void> startChat() async {
      const waNumber = '905000000000';
      final waMsg = Uri.encodeQueryComponent('Merhaba, Takaş desteğine ihtiyacım var.');
      final waUri = Uri.parse('https://wa.me/$waNumber?text=$waMsg');

      if (await canLaunchUrl(waUri)) {
        await launchUrl(waUri, mode: LaunchMode.externalApplication);
      } else {
        // WhatsApp yoksa telefon ara
        final phoneUri = Uri.parse('tel:+905000000000');
        if (await canLaunchUrl(phoneUri)) {
          await launchUrl(phoneUri);
        } else {
          // Son çare: mail
          if (context.mounted) _launchMail(context);
        }
      }
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          top: 24,
          left: 24,
          right: 24,
          bottom: MediaQuery.of(context).padding.bottom + 24,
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
            const SizedBox(height: 24),
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color:
                    isOpen ? AppColors.success.withOpacity(0.15) : AppColors.surfaceVariant,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.support_agent_rounded,
                size: 36,
                color: isOpen ? AppColors.success : AppColors.textHint,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isOpen ? 'Şu an açığız!' : 'Şu an kapalıyız',
              style: TextStyle(
                color: isOpen ? AppColors.success : AppColors.textSecondary,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Çalışma saatleri: Hafta içi 09:00 – 18:00',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 24),
            if (isOpen) ...[
              // WhatsApp / Telefon butonu
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    startChat();
                  },
                  icon: const Icon(Icons.chat_rounded, size: 18),
                  label: const Text('Canlı Destek Başlat'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Mail alternatifi
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _launchMail(context);
                  },
                  icon: const Icon(Icons.mail_outline, size: 18),
                  label: const Text('Mail ile Yaz'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    side: const BorderSide(color: AppColors.divider),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ] else
              Column(
                children: [
                  const Text(
                    'Çalışma saatlerimiz dışındasınız.\nBize mail bırakın, ilk fırsatta dönelim.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _launchMail(context);
                      },
                      icon: const Icon(Icons.mail_outline, size: 18),
                      label: const Text('Mail Gönder'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  // ─── Legal Sheet ─────────────────────────────────────────────────────────────

  void _showLegal(BuildContext context, String title, String content) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        maxChildSize: 0.97,
        minChildSize: 0.5,
        expand: false,
        builder: (ctx, controller) => Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(height: 24, color: AppColors.divider),
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                children: [
                  Text(
                    content,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.7,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.pop(),
        ),
        title: const Text('Yardım & Destek'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          // Section: Destek
          const _SectionHeader(title: 'Destek'),

          _HelpTile(
            icon: Icons.quiz_outlined,
            title: 'Sıkça Sorulan Sorular',
            subtitle: 'Merak ettiğiniz konular hakkında bilgi alın',
            onTap: () => _showFAQ(context),
          ),
          _HelpTile(
            icon: Icons.support_agent_outlined,
            title: 'Canlı Destek',
            subtitle: 'Müşteri temsilcimizle görüşün (09:00 – 18:00)',
            onTap: () => _showLiveSupport(context),
            trailing: _OnlineBadge(),
          ),
          _HelpTile(
            icon: Icons.mail_outline_rounded,
            title: 'Bize Ulaşın',
            subtitle: 'destek@takas.com adresine mail gönderin',
            onTap: () => _launchMail(context),
          ),

          const Divider(height: 32, color: AppColors.divider),

          // Section: Yasal
          const _SectionHeader(title: 'Yasal'),

          _HelpTile(
            icon: Icons.description_outlined,
            title: 'Kullanım Koşulları',
            subtitle: 'Uygulama kullanım şartnamemiz',
            onTap: () => _showLegal(
              context,
              'Kullanım Koşulları',
              _termsText,
            ),
          ),
          _HelpTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Gizlilik Politikası',
            subtitle: 'Verileriniz nasıl korunuyor?',
            onTap: () => _showLegal(
              context,
              'Gizlilik Politikası',
              _privacyText,
            ),
          ),

          const Divider(height: 32, color: AppColors.divider),

          // App version
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Uygulama Versiyonu',
                    style:
                        TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                Text('1.0.0 (beta)',
                    style:
                        TextStyle(color: AppColors.textHint, fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

// ─── Legal Texts ──────────────────────────────────────────────────────────────

const _termsText = '''
Son güncelleme: Mayıs 2025

Takaş uygulamasını kullanarak aşağıdaki koşulları kabul etmiş sayılırsınız.

1. Hizmet Tanımı
Takaş, kullanıcıların ikinci el ürünlerini listeleyip satmasına veya başkalarının ürünleriyle takas etmesine olanak tanıyan bir dijital pazaryeridir.

2. Kullanıcı Yükümlülükleri
• Yanıltıcı veya sahte ilan oluşturmamak
• Yasadışı ürünler listelemamek
• Başka kullanıcıları taciz etmemek
• Platformu spam veya kötü amaçlı yazılım dağıtmak için kullanmamak

3. İçerik Sorumluluğu
İlanlarınızda paylaştığınız içeriklerden tamamen siz sorumlusunuz. Takaş, kullanıcı içeriklerinden dolayı sorumluluk kabul etmez.

4. Ödeme ve İşlemler
Takaş şu aşamada yalnızca ilan platformu olarak hizmet vermekte olup ödeme aracılık hizmeti sunmamaktadır. Alışverişler kullanıcılar arasında doğrudan gerçekleşir.

5. Hesap Feshi
Koşulları ihlal eden hesaplar uyarı yapılmaksızın kapatılabilir.

Bu koşullar hakkında sorularınız için: destek@takas.com
''';

const _privacyText = '''
Son güncelleme: Mayıs 2025

Takaş olarak gizliliğinize önem veriyoruz.

1. Topladığımız Veriler
• Ad, e-posta adresi ve profil fotoğrafı
• Konum bilgisi (yalnızca rızanızla)
• Uygulama kullanım istatistikleri
• Mesaj geçmişi

2. Verilerin Kullanımı
Topladığımız veriler:
• Hizmetleri sunmak ve iyileştirmek
• Hesap güvenliğini sağlamak
• Yakındaki ilanları göstermek
• Bildirim göndermek için kullanılır.

3. Veri Paylaşımı
Kişisel verileriniz üçüncü taraflarla satılmaz. Yalnızca yasal zorunluluk durumunda yetkili kurumlara iletilir.

4. Güvenlik
Verileriniz endüstri standardı şifreleme (TLS/SSL) ile korunmaktadır. Firebase güvenli depolama altyapısı kullanılmaktadır.

5. Haklarınız
• Verilerinize erişim talep edebilirsiniz
• Verilerinizin silinmesini isteyebilirsiniz
• Pazarlama bildirimlerinden çıkabilirsiniz

İletişim: destek@takas.com
''';

// ─── Section Header ──────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 13,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

// ─── Help Tile ────────────────────────────────────────────────────────────────

class _HelpTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  const _HelpTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: const BoxDecoration(
          color: AppColors.surfaceVariant,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.textPrimary, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ),
      trailing:
          trailing ?? const Icon(Icons.chevron_right, color: AppColors.textHint),
      onTap: onTap,
    );
  }
}

// ─── Online Badge ─────────────────────────────────────────────────────────────

class _OnlineBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isOpen = now.weekday <= 5 && now.hour >= 9 && now.hour < 18;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: isOpen ? AppColors.success : AppColors.textHint,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Icon(Icons.chevron_right, color: AppColors.textHint),
      ],
    );
  }
}

// ─── FAQ Item ─────────────────────────────────────────────────────────────────

class _FAQItem extends StatefulWidget {
  final String question;
  final String answer;
  const _FAQItem({required this.question, required this.answer});

  @override
  State<_FAQItem> createState() => _FAQItemState();
}

class _FAQItemState extends State<_FAQItem> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _expanded
            ? AppColors.primary.withOpacity(0.08)
            : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _expanded
              ? AppColors.primary.withOpacity(0.3)
              : AppColors.divider,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.question,
                        style: TextStyle(
                          color: _expanded
                              ? AppColors.primary
                              : AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      _expanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color:
                          _expanded ? AppColors.primary : AppColors.textHint,
                    ),
                  ],
                ),
                if (_expanded) ...[
                  const SizedBox(height: 10),
                  Text(
                    widget.answer,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.6,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
