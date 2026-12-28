import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../legal/screens/privacy_policy_screen.dart';
import '../../legal/screens/terms_of_service_screen.dart';
import '../../../core/api/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/display_formatters.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool? _notificationsOverride;
  bool _updatingNotifications = false;

  Future<void> _updateNotifications(bool value) async {
    if (_updatingNotifications) return;
    setState(() {
      _updatingNotifications = true;
      _notificationsOverride = value;
    });
    try {
      await context.read<ApiClient>().updateProfile({'notificationsEnabled': value});
      if (!mounted) return;
    } catch (_) {
      if (!mounted) return;
      setState(() => _notificationsOverride = !value);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de mettre à jour les notifications'),
          backgroundColor: AppTheme.accent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _updatingNotifications = false);
      }
    }
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.school_rounded,
                  color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            const Text('ScholarHub',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version 1.0.0',
                style: TextStyle(
                    color: AppTheme.textSecondary, fontSize: AppTheme.fsBodySm)),
            SizedBox(height: 12),
            Text(
              'ScholarHub centralise les bourses d\'études pour les étudiants africains. Notre mission est de rendre l\'accès aux opportunités académiques plus simple et accessible.',
              style: TextStyle(fontSize: AppTheme.fsBodyMd, height: 1.5),
            ),
            SizedBox(height: 12),
            Text('© 2026 ScholarHub. Tous droits réservés.',
                style: TextStyle(
                    color: AppTheme.textSecondary, fontSize: AppTheme.fsLabelSm)),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is! AuthAuthenticatedState) return const SizedBox.shrink();
          final user = state.user;
          final name = user['name'] ?? '';
          final email = user['email'] ?? '';
          final country = user['country'] ?? '';
          final level = user['level'] ?? '';
          final notificationsEnabled =
              _notificationsOverride ?? (user['notificationsEnabled'] ?? true);

          return CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppTheme.primary, AppTheme.primaryLight, AppTheme.primary],
                    ),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(34)),
                  ),
                  padding: const EdgeInsets.fromLTRB(24, 60, 24, 30),
                  child: Column(
                    children: [
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withValues(alpha: 0.55), width: 2),
                          boxShadow: const [
                            BoxShadow(color: Color(0x331B2FBE), blurRadius: 20, offset: Offset(0, 8)),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            name.isNotEmpty ? name[0].toUpperCase() : 'S',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 36,
                                fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(name,
                          style: const TextStyle(
                              fontSize: AppTheme.fsHeadlineMd,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(email,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: AppTheme.fsBodyMd,
                              fontWeight: FontWeight.w500)),
                      const SizedBox(height: 12),
                      if (country.isNotEmpty || level.isNotEmpty)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (country.isNotEmpty)
                              _Tag('🌍 ${formatCountryLabel(country)}'),
                            if (country.isNotEmpty && level.isNotEmpty)
                              const SizedBox(width: 8),
                            if (level.isNotEmpty)
                              _Tag('🎓 ${formatLevelLabel(level)}'),
                          ],
                        ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: 180,
                        height: 42,
                        child: OutlinedButton.icon(
                          onPressed: () => context.push('/profile/edit'),
                          icon: const Icon(Icons.edit_rounded, size: 16),
                          label: const Text('Modifier le profil'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.white.withValues(alpha: .14),
                            side: BorderSide(
                                color: Colors.white.withValues(alpha: .85), width: 1.3),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Menu
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      _MenuSection(
                        title: 'MON COMPTE',
                        items: [
                          _MenuItem(
                              Icons.support_agent_rounded,
                              'Assistance candidature',
                              () => context.push('/support')),
                          _MenuItem(Icons.person_outlined, 'Modifier le profil',
                              () => context.push('/profile/edit')),
                          _NotificationPreferenceTile(
                            value: notificationsEnabled,
                            loading: _updatingNotifications,
                            onChanged: _updateNotifications,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _MenuSection(
                        title: 'APPLICATION',
                        items: [
                          _MenuItem(Icons.info_outlined, 'À propos',
                              () => _showAboutDialog(context)),
                          _MenuItem(Icons.help_outlined, 'Aide & Support',
                              () => context.push('/support')),
                          _MenuItem(
                            Icons.star_outline_rounded,
                            'Noter l\'app',
                            () async {
                              final url = Uri.parse(
                                  'https://play.google.com/store/apps/details?id=com.scholarhub.scholarhub');
                              if (await canLaunchUrl(url))
                                launchUrl(url,
                                    mode: LaunchMode.externalApplication);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // ← SECTION LÉGAL
                      _MenuSection(
                        title: 'LÉGAL',
                        items: [
                          _MenuItem(
                            Icons.privacy_tip_outlined,
                            'Politique de confidentialité',
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const PrivacyPolicyScreen()),
                            ),
                          ),
                          _MenuItem(
                            Icons.description_outlined,
                            'Conditions d\'utilisation',
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const TermsOfServiceScreen()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Logout
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(14),
                          border:
                              Border.all(color: AppTheme.border, width: 1.5),
                        ),
                        child: ListTile(
                          leading: const Icon(Icons.logout_rounded,
                              color: AppTheme.accent, size: 22),
                          title: const Text('Se déconnecter',
                              style: TextStyle(
                                  color: AppTheme.accent,
                                  fontWeight: FontWeight.w600)),
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (dialogContext) => AlertDialog(
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16)),
                                title: const Text('Déconnexion',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w700)),
                                content: const Text(
                                    'Voulez-vous vous déconnecter ?'),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(dialogContext).pop(),
                                    child: const Text('Annuler',
                                        style: TextStyle(
                                            color: AppTheme.textSecondary)),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.of(dialogContext).pop();
                                      context
                                          .read<AuthBloc>()
                                          .add(AuthLogoutEvent());
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.accent,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10)),
                                    ),
                                    child: const Text('Déconnexion'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  const _Tag(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Text(label,
          style: const TextStyle(
              color: Colors.white,
              fontSize: AppTheme.fsLabelSm,
              fontWeight: FontWeight.w500)),
    );
  }
}

class _MenuSection extends StatelessWidget {
  final String title;
  final List<Widget> items;
  const _MenuSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Text(title,
                style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: AppTheme.fsBodySm,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8)),
          ),
          ...items.map((item) => Column(
                children: [
                  if (items.indexOf(item) > 0)
                    const Divider(
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                        color: AppTheme.border),
                  item,
                ],
              )),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;
  const _MenuItem(this.icon, this.label, this.onTap, {this.trailing});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.textPrimary, size: 20),
      title: Text(label,
          style: const TextStyle(
              color: AppTheme.textPrimary, fontSize: AppTheme.fsBodyMd)),
      trailing: trailing ??
          const Icon(Icons.chevron_right_rounded,
              color: AppTheme.textSecondary, size: 20),
      onTap: onTap,
    );
  }
}

class _NotificationPreferenceTile extends StatelessWidget {
  final bool value;
  final bool loading;
  final ValueChanged<bool> onChanged;

  const _NotificationPreferenceTile({
    required this.value,
    required this.loading,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.notifications_outlined,
          color: AppTheme.textPrimary, size: 20),
      title: const Text(
        'Notifications',
        style: TextStyle(
            color: AppTheme.textPrimary, fontSize: AppTheme.fsBodyMd),
      ),
      trailing: SizedBox(
        width: 96,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (loading)
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            if (loading) const SizedBox(width: 8),
            Switch(
              value: value,
              activeThumbColor: AppTheme.primary,
              onChanged: loading ? null : onChanged,
            ),
          ],
        ),
      ),
      onTap: loading ? null : () => onChanged(!value),
    );
  }
}
