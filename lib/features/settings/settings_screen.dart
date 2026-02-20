import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/theme/app_theme.dart';
import '../settings/settings_provider.dart';
import '../settings/translations.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
      appBar: AppBar(
        title: Text(AppTranslations.translate(context, 'settings')),
        backgroundColor: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Language Section
          _buildSectionHeader(context, AppTranslations.translate(context, 'language')),
          const SizedBox(height: 8),
          _buildSettingsCard(
            context,
            isDark: isDark,
            child: Column(
              children: [
                _buildLanguageOption(
                  context,
                  settings: settings,
                  isDark: isDark,
                  languageCode: 'en',
                  label: 'English',
                  isSelected: settings.locale.languageCode == 'en',
                ),
                Divider(color: isDark ? AppTheme.secondaryDark : AppTheme.secondaryLight),
                _buildLanguageOption(
                  context,
                  settings: settings,
                  isDark: isDark,
                  languageCode: 'zh',
                  label: '中文',
                  isSelected: settings.locale.languageCode == 'zh',
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Theme Section
          _buildSectionHeader(context, AppTranslations.translate(context, 'theme')),
          const SizedBox(height: 8),
          _buildSettingsCard(
            context,
            isDark: isDark,
            child: Column(
              children: [
                _buildThemeOption(
                  context,
                  settings: settings,
                  isDark: isDark,
                  themeMode: ThemeMode.dark,
                  label: AppTranslations.translate(context, 'dark_mode'),
                  icon: Icons.dark_mode,
                  isSelected: settings.themeMode == ThemeMode.dark,
                ),
                Divider(color: isDark ? AppTheme.secondaryDark : AppTheme.secondaryLight),
                _buildThemeOption(
                  context,
                  settings: settings,
                  isDark: isDark,
                  themeMode: ThemeMode.light,
                  label: AppTranslations.translate(context, 'light_mode'),
                  icon: Icons.light_mode,
                  isSelected: settings.themeMode == ThemeMode.light,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // About Section
          _buildSectionHeader(context, AppTranslations.translate(context, 'about')),
          const SizedBox(height: 8),
          _buildSettingsCard(
            context,
            isDark: isDark,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppTranslations.translate(context, 'version'),
                    style: TextStyle(
                      color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '1.0.0',
                    style: TextStyle(
                      color: isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      title,
      style: TextStyle(
        color: isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildSettingsCard(BuildContext context, {required Widget child, required bool isDark}) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : AppTheme.cardLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }

  Widget _buildLanguageOption(
    BuildContext context, {
    required SettingsProvider settings,
    required bool isDark,
    required String languageCode,
    required String label,
    required bool isSelected,
  }) {
    return InkWell(
      onTap: () => settings.setLocale(Locale(languageCode)),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight,
                fontSize: 16,
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check,
                color: AppTheme.accent,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeOption(
    BuildContext context, {
    required SettingsProvider settings,
    required bool isDark,
    required ThemeMode themeMode,
    required String label,
    required IconData icon,
    required bool isSelected,
  }) {
    return InkWell(
      onTap: () => settings.setThemeMode(themeMode),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight,
              size: 24,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight,
                fontSize: 16,
              ),
            ),
            const Spacer(),
            if (isSelected)
              Icon(
                Icons.check,
                color: AppTheme.accent,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
