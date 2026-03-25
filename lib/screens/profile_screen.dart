import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import '../constants/app_strings.dart';
import '../constants/legal_texts.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../widgets/bottom_navigation_bar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _appVersion = '1.0.0+1';
  bool _expandedAccountSection = false;

  @override
  void initState() {
    super.initState();
    _loadAppVersion();
  }

  Future<void> _loadAppVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      setState(() {
        _appVersion = '${packageInfo.version}+${packageInfo.buildNumber}';
      });
    } catch (_) {
      // keep default version if unable to load
    }
  }

  @override
  Widget build(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F8),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildHeader(localeProvider, authProvider),
            const SizedBox(height: 12),
            _buildSectionCard(
              AppStrings.getTranslation(localeProvider.localeCode, 'general_settings'),
              [
                _buildAccountSection(localeProvider),
                Divider(height: _expandedAccountSection ? 8 : 0),
                _buildMenuTile(
                  icon: Icons.credit_card,
                  title: AppStrings.getTranslation(localeProvider.localeCode, 'billing'),
                  onTap: () => _showSnackBar(context, AppStrings.getTranslation(localeProvider.localeCode, 'billing')),
                ),
                _buildMenuTile(
                  icon: Icons.notifications_none,
                  title: AppStrings.getTranslation(localeProvider.localeCode, 'notifications'),
                  onTap: () => _showSnackBar(context, AppStrings.getTranslation(localeProvider.localeCode, 'notifications')),
                ),
                _buildMenuTile(
                  icon: Icons.language,
                  title: AppStrings.getTranslation(localeProvider.localeCode, 'language'),
                  trailing: Text(
                    localeProvider.localeCode.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.black54,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => _showLanguageSelector(context, localeProvider),
                ),
                _buildMenuTile(
                  icon: Icons.flag_outlined,
                  title: AppStrings.getTranslation(localeProvider.localeCode, 'edit_goals'),
                  onTap: () => GoRouter.of(context).go('/onboarding'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildSectionCard(
              AppStrings.getTranslation(localeProvider.localeCode, 'get_help'),
              [
                _buildMenuTile(
                  icon: Icons.support_agent_outlined,
                  title: AppStrings.getTranslation(localeProvider.localeCode, 'support'),
                  onTap: () => _showTextDialog(
                    context,
                    AppStrings.getTranslation(localeProvider.localeCode, 'support'),
                    AppStrings.getTranslation(localeProvider.localeCode, 'contact_support'),
                  ),
                ),
                _buildMenuTile(
                  icon: Icons.info_outline,
                  title: AppStrings.getTranslation(localeProvider.localeCode, 'about'),
                  onTap: () => _showTextDialog(
                    context,
                    AppStrings.getTranslation(localeProvider.localeCode, 'about'),
                    '${AppStrings.getTranslation(localeProvider.localeCode, 'version')}: $_appVersion\n${AppStrings.getTranslation(localeProvider.localeCode, 'editor')}: Omniweb',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildSectionCard(
              AppStrings.getTranslation(localeProvider.localeCode, 'legal'),
              [
                _buildMenuTile(
                  icon: Icons.description_outlined,
                  title: AppStrings.getTranslation(localeProvider.localeCode, 'terms_of_use'),
                  onTap: () => _showTextDialog(
                    context,
                    AppStrings.getTranslation(localeProvider.localeCode, 'terms_of_use'),
                    termsOfUse,
                  ),
                ),
                _buildMenuTile(
                  icon: Icons.privacy_tip_outlined,
                  title: AppStrings.getTranslation(localeProvider.localeCode, 'privacy_policy'),
                  onTap: () => _showTextDialog(
                    context,
                    AppStrings.getTranslation(localeProvider.localeCode, 'privacy_policy'),
                    privacyPolicy,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                onPressed: () async {
                  await authProvider.signOut();
                  if (mounted) {
                    GoRouter.of(context).go('/auth');
                  }
                },
                child: Text(
                  AppStrings.getTranslation(localeProvider.localeCode, 'log_out'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      bottomNavigationBar: const CustomBottomNavigationBar(currentIndex: 4),
    );
  }

  void _showLanguageSelector(BuildContext context, LocaleProvider localeProvider) {
    const languageOptions = {
      'fr': 'Français',
      'en': 'English',
      'ar': 'العربية',
    };

    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: languageOptions.entries.map((entry) {
              return ListTile(
                leading: Text(
                  {'fr': '🇫🇷', 'en': '🇺🇸', 'ar': '🇸🇦'}[entry.key] ?? '🌍',
                  style: const TextStyle(fontSize: 24),
                ),
                title: Text(entry.value),
                trailing: localeProvider.localeCode == entry.key
                    ? const Icon(Icons.check)
                    : null,
                onTap: () {
                  localeProvider.setLocale(entry.key);
                  Navigator.of(context).pop();
                  setState(() {}); // Rebuild to apply language changes
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _showTextDialog(BuildContext context, String title, String content) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(child: Text(content)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppStrings.getTranslation(localeProvider.localeCode, 'close')),
            ),
          ],
        );
      },
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(milliseconds: 700),
      ),
    );
  }

  Widget _buildHeader(LocaleProvider localeProvider, AuthProvider authProvider) {
    final userName = authProvider.currentUser?.name ?? AppStrings.getTranslation(localeProvider.localeCode, 'user');
    final email = authProvider.currentUser?.email ?? AppStrings.getTranslation(localeProvider.localeCode, 'user_email');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: Colors.blue.shade100,
            child: const Icon(Icons.person, color: Colors.white, size: 36),
          ),
          const SizedBox(height: 12),
          Text(
            userName,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 4),
          Text(email, style: TextStyle(color: Colors.black54, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildSectionCard(String title, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: 16,
              top: 16,
              right: 16,
              bottom: 8,
            ),
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
          ),
          const Divider(height: 0),
          ...children.map(
            (child) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [child, const Divider(height: 0)],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSection(LocaleProvider localeProvider) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          leading: const Icon(Icons.person_outline, color: Colors.black87),
          title: Text(
            AppStrings.getTranslation(localeProvider.localeCode, 'account'),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          trailing: Icon(
            _expandedAccountSection
                ? Icons.keyboard_arrow_up
                : Icons.keyboard_arrow_down,
            color: Colors.black54,
          ),
          onTap: () => setState(() {
            _expandedAccountSection = !_expandedAccountSection;
          }),
        ),
        if (_expandedAccountSection) ...[
          Container(
            color: Colors.grey.shade100,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildAccountSubTile(
                  icon: Icons.edit_outlined,
                  title: AppStrings.getTranslation(localeProvider.localeCode, 'modify_profile'),
                  onTap: () => _showSnackBar(context, AppStrings.getTranslation(localeProvider.localeCode, 'modify_profile')),
                ),
                _buildAccountSubTile(
                  icon: Icons.lock_outline,
                  title: AppStrings.getTranslation(localeProvider.localeCode, 'change_password'),
                  onTap: () => _showSnackBar(context, AppStrings.getTranslation(localeProvider.localeCode, 'change_password')),
                ),
                _buildAccountSubTile(
                  icon: Icons.badge_outlined,
                  title: AppStrings.getTranslation(localeProvider.localeCode, 'name'),
                  onTap: () => _showSnackBar(context, AppStrings.getTranslation(localeProvider.localeCode, 'name')),
                ),
                _buildAccountSubTile(
                  icon: Icons.phone_outlined,
                  title: AppStrings.getTranslation(localeProvider.localeCode, 'phone_number'),
                  onTap: () => _showSnackBar(context, AppStrings.getTranslation(localeProvider.localeCode, 'phone_number')),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAccountSubTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 32, right: 16),
      leading: Icon(icon, color: Colors.black54, size: 20),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
      ),
      onTap: onTap,
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: Icon(icon, color: Colors.black87),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing:
          trailing ??
          const Icon(Icons.keyboard_arrow_right, color: Colors.black54),
      onTap: onTap,
    );
  }
}
