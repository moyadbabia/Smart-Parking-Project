import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_parking/core/theme/app_theme.dart';
import 'package:smart_parking/core/providers/language_provider.dart';
import 'package:smart_parking/l10n/app_localizations.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            _buildProfileHeader(),
            const SizedBox(height: 32),
            _buildStatsCards(l10n),
            const SizedBox(height: 24),
            _buildMenuSection(context, l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [AppTheme.primaryBlue, AppTheme.primaryDark],
            ),
          ),
          child: const Icon(
            Icons.person,
            size: 50,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'محمد أحمد',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'mohammed.ahmed@email.com',
          style: TextStyle(
            fontSize: 16,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '٩٦٦ ٥٠ ١٢٣ ٤٥٦٧+',
          style: TextStyle(
            fontSize: 14,
            color: AppTheme.textSecondary,
          ),
          textDirection: TextDirection.ltr,
        ),
      ],
    );
  }

  Widget _buildStatsCards(AppLocalizations l10n) {
    return Row(
      children: [
        Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Icon(
                    Icons.local_parking,
                    color: AppTheme.primaryBlue,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '٢٤',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    l10n.totalSessions,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Icon(
                    Icons.attach_money,
                    color: AppTheme.spotVacant,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '٤٥٠ ر.س',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    l10n.totalSpent,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuSection(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Text(
            l10n.accountSettings,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Card(
          child: Column(
            children: [
              _buildMenuItem(
                icon: Icons.person_outline,
                title: l10n.editProfile,
                onTap: () {},
              ),
              const Divider(height: 1),
              _buildMenuItem(
                icon: Icons.directions_car_outlined,
                title: l10n.myVehicles,
                onTap: () {},
              ),
              const Divider(height: 1),
              _buildMenuItem(
                icon: Icons.credit_card,
                title: l10n.paymentMethods,
                onTap: () {},
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Text(
            l10n.preferences,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Card(
          child: Column(
            children: [
              _buildMenuItem(
                icon: Icons.notifications_outlined,
                title: l10n.notifications,
                trailing: Switch(
                  value: true,
                  onChanged: (value) {},
                  activeTrackColor: AppTheme.primaryBlue.withValues(alpha: 0.5),
                  activeThumbColor: AppTheme.primaryBlue,
                ),
                onTap: null,
              ),
              const Divider(height: 1),
              _buildMenuItem(
                icon: Icons.language,
                title: l10n.language,
                subtitle: Provider.of<LanguageProvider>(context).isArabic ? 'العربية' : 'English',
                onTap: () => _showLanguageDialog(context),
              ),
              const Divider(height: 1),
              _buildMenuItem(
                icon: Icons.dark_mode_outlined,
                title: l10n.darkMode,
                trailing: Switch(
                  value: false,
                  onChanged: (value) {},
                  activeTrackColor: AppTheme.primaryBlue.withValues(alpha: 0.5),
                  activeThumbColor: AppTheme.primaryBlue,
                ),
                onTap: null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Text(
            l10n.support,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Card(
          child: Column(
            children: [
              _buildMenuItem(
                icon: Icons.help_outline,
                title: l10n.helpSupport,
                onTap: () {},
              ),
              const Divider(height: 1),
              _buildMenuItem(
                icon: Icons.info_outline,
                title: l10n.about,
                onTap: () {},
              ),
              const Divider(height: 1),
              _buildMenuItem(
                icon: Icons.policy_outlined,
                title: l10n.privacyPolicy,
                onTap: () {},
              ),
              const Divider(height: 1),
              _buildMenuItem(
                icon: Icons.description_outlined,
                title: l10n.termsOfService,
                onTap: () {},
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Card(
          color: AppTheme.spotOccupied.withValues(alpha: 0.05),
          child: _buildMenuItem(
            icon: Icons.logout,
            title: l10n.logout,
            titleColor: AppTheme.spotOccupied,
            iconColor: AppTheme.spotOccupied,
            onTap: () {},
          ),
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            'مواقف ذكية v1.0.0',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    Color? titleColor,
    Color? iconColor,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: iconColor ?? AppTheme.primaryBlue,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: titleColor,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            )
          : null,
      trailing: trailing ??
          (onTap != null
              ? const Icon(Icons.chevron_right, color: AppTheme.textSecondary)
              : null),
      onTap: onTap,
    );
  }

  void _showLanguageDialog(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('اختر اللغة / Choose Language'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.language),
                title: const Text('العربية'),
                subtitle: const Text('Arabic'),
                trailing: languageProvider.isArabic
                    ? const Icon(Icons.check, color: AppTheme.primaryBlue)
                    : null,
                onTap: () {
                  languageProvider.setArabic();
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.language),
                title: const Text('English'),
                subtitle: const Text('الإنجليزية'),
                trailing: languageProvider.isEnglish
                    ? const Icon(Icons.check, color: AppTheme.primaryBlue)
                    : null,
                onTap: () {
                  languageProvider.setEnglish();
                  Navigator.pop(context);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء / Cancel'),
            ),
          ],
        );
      },
    );
  }
}
