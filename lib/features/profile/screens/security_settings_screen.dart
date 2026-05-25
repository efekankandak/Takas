import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../providers/auth_provider.dart';
import 'dart:io';

class SecuritySettingsScreen extends StatelessWidget {
  const SecuritySettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Güvenlik'),
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            children: [
              _buildActionTile(
                context: context,
                icon: Icons.password_outlined,
                title: 'Şifre Değiştir',
                subtitle: 'Hesabınızın şifresini güncelleyin',
                onTap: () async {
                  try {
                    await authProvider.sendPasswordResetEmail();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Şifre sıfırlama e-postası gönderildi. Lütfen gelen kutunuzu kontrol edin.'), backgroundColor: AppColors.success),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: AppColors.error),
                      );
                    }
                  }
                },
              ),
              _buildActionTile(
                context: context,
                icon: Icons.fingerprint_outlined,
                title: 'Biyometrik Giriş',
                subtitle: 'Parmak izi veya Face ID ile hızlı giriş yapın',
                trailing: Switch(
                  value: authProvider.isBiometricEnabled,
                  activeColor: AppColors.primary,
                  onChanged: (val) async {
                    try {
                      await authProvider.toggleBiometric(val);
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: AppColors.error),
                        );
                      }
                    }
                  },
                ),
                onTap: () {},
              ),
              _buildActionTile(
                context: context,
                icon: Icons.devices_outlined,
                title: 'Aktif Cihazlar',
                subtitle: 'Hesabınıza giriş yapılmış cihazları yönetin',
                onTap: () {
                   ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Sadece bu cihaz (${Platform.operatingSystem}) aktif')),
                  );
                },
              ),
              const Divider(height: 32, color: AppColors.divider),
              _buildActionTile(
                context: context,
                icon: Icons.delete_outline,
                title: 'Hesabı Sil',
                subtitle: 'Hesabınızı ve tüm verilerinizi kalıcı olarak siler',
                isDestructive: true,
                onTap: () {
                  _showDeleteAccountDialog(context, authProvider);
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildActionTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
    bool isDestructive = false,
  }) {
    final color = isDestructive ? AppColors.error : AppColors.textPrimary;
    
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDestructive ? AppColors.error.withOpacity(0.1) : AppColors.surfaceVariant,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 24),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: color,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
        ),
      ),
      trailing: trailing ?? Icon(Icons.chevron_right, color: AppColors.textHint),
      onTap: onTap,
    );
  }

  void _showDeleteAccountDialog(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Hesabı Sil', style: TextStyle(color: AppColors.error)),
        content: const Text(
          'Hesabınızı silmek istediğinize emin misiniz? Bu işlem geri alınamaz ve tüm verileriniz kalıcı olarak silinir.',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await authProvider.deleteAccount();
                if (context.mounted) {
                  context.go('/onboarding');
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: AppColors.error),
                  );
                }
              }
            },
            child: const Text('Sil', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
