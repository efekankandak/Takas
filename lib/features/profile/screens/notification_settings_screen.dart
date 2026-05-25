import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';

import 'package:provider/provider.dart';
import '../../../providers/notification_provider.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Bildirim Ayarları'),
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, provider, child) {
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            children: [
              _buildSectionHeader('Genel Bildirimler'),
              _buildSwitchTile(
                title: 'Anlık Bildirimler',
                subtitle: 'Telefonuna anlık bildirimler gönderilir',
                value: provider.pushNotifications,
                onChanged: (val) => provider.updateSettings(push: val),
              ),
              _buildSwitchTile(
                title: 'E-posta Bildirimleri',
                subtitle: 'Önemli güncellemeler mail olarak gelir',
                value: provider.emailNotifications,
                onChanged: (val) => provider.updateSettings(email: val),
              ),
              
              const Divider(height: 32, color: AppColors.divider),
              
              _buildSectionHeader('Kategori Tercihleri'),
              _buildSwitchTile(
                title: 'Yeni Mesajlar',
                subtitle: 'İlanlarınla ilgili yeni bir mesaj aldığında',
                value: provider.newMessages,
                onChanged: provider.pushNotifications 
                    ? (val) => provider.updateSettings(messages: val) 
                    : null,
              ),
              _buildSwitchTile(
                title: 'Fiyat Düşüşleri',
                subtitle: 'Favoriye aldığın ürünlerin fiyatı düştüğünde',
                value: provider.priceDrops,
                onChanged: provider.pushNotifications 
                    ? (val) => provider.updateSettings(prices: val) 
                    : null,
              ),
              _buildSwitchTile(
                title: 'Sipariş Durumu',
                subtitle: 'Satın aldığın/Sattığın ürünlerin durumu güncellendiğinde',
                value: provider.orderUpdates,
                onChanged: provider.pushNotifications 
                    ? (val) => provider.updateSettings(orders: val) 
                    : null,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool)? onChanged,
  }) {
    return SwitchListTile(
      title: Text(
        title,
        style: TextStyle(
          color: onChanged != null ? AppColors.textPrimary : AppColors.textHint,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: AppColors.textSecondary.withOpacity(onChanged != null ? 1.0 : 0.5),
          fontSize: 13,
        ),
      ),
      value: value,
      activeColor: AppColors.primary,
      onChanged: onChanged,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    );
  }
}
