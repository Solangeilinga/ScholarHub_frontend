import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../scholarships/bloc/scholarship_bloc.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../notifications/bloc/notification_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/scholarship_card.dart';
import '../../../shared/widgets/featured_card.dart';
import '../../../shared/widgets/shimmer_loading.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Bonjour';
    if (hour < 18) return 'Bon après-midi';
    return 'Bonsoir';
  }

  @override
  void initState() {
    super.initState();
    final bloc = context.read<ScholarshipBloc>();
    if (bloc.state is! ScholarshipsLoadedState) {
      bloc
        ..add(const LoadFeaturedEvent())
        ..add(const LoadRecommendedEvent())
        ..add(const LoadScholarshipsEvent());
    }
    context.read<NotificationBloc>().add(LoadNotificationsEvent());
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final userName = authState is AuthAuthenticatedState
        ? (authState.user['name']?.toString().split(' ').first ?? '')
        : '';

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: RefreshIndicator(
        color: AppTheme.primary,
        onRefresh: () async {
          context.read<ScholarshipBloc>()
            ..add(const LoadFeaturedEvent())
            ..add(const LoadRecommendedEvent())
            ..add(const LoadScholarshipsEvent(refresh: true));
          context.read<NotificationBloc>().add(LoadNotificationsEvent());
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_greeting(),
                                style: const TextStyle(
                                  color: AppTheme.secondary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                )),
                            const SizedBox(height: 3),
                            Text(
                              userName.isEmpty ? 'Bienvenue sur ScholarHub' : userName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 23,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                      BlocBuilder<NotificationBloc, NotificationState>(
                        buildWhen: (previous, current) =>
                            current is NotificationsLoadedState,
                        builder: (context, state) {
                          final count = state is NotificationsLoadedState
                              ? state.unreadCount
                              : 0;
                          return _RoundAction(
                            onTap: () => context.push('/notifications'),
                            child: _NotificationIcon(count: count),
                          );
                        },
                      ),
                      const SizedBox(width: 10),
                      _RoundAction(
                        onTap: () => context.go('/profile'),
                        child: CircleAvatar(
                          radius: 17,
                          backgroundColor: const AppTheme.surfaceVariant,
                          child: Text(
                            userName.isEmpty ? 'S' : userName[0].toUpperCase(),
                            style: const TextStyle(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                child: _SearchEntry(onTap: () => context.go('/explore')),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _DiscoveryHero(userName: userName),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 30, 22, 14),
                child: _SectionHeading(
                  eyebrow: 'SÉLECTION',
                  title: 'Les opportunités à la une',
                  action: 'Tout voir',
                  onTap: () => context.go('/explore'),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: BlocBuilder<ScholarshipBloc, ScholarshipState>(
                buildWhen: (previous, current) =>
                    current is ScholarshipsLoadedState ||
                    current is ScholarshipLoadingState,
                builder: (context, state) {
                  if (state is ScholarshipLoadingState) {
                    return const ShimmerHorizontalList();
                  }
                  if (state is ScholarshipsLoadedState &&
                      state.featured.isNotEmpty) {
                    return SizedBox(
                      height: 244,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        scrollDirection: Axis.horizontal,
                        itemCount: state.featured.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 14),
                        itemBuilder: (_, index) => FeaturedCard(
                          scholarship: state.featured[index],
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 32, 22, 14),
                child: _SectionHeading(
                  eyebrow: 'POUR VOUS',
                  title: 'Des bourses à découvrir',
                  action: 'Explorer',
                  onTap: () => context.go('/explore'),
                ),
              ),
            ),
            BlocBuilder<ScholarshipBloc, ScholarshipState>(
              buildWhen: (previous, current) =>
                  current is ScholarshipsLoadedState ||
                  current is ScholarshipLoadingState,
              builder: (context, state) {
                if (state is ScholarshipsLoadedState) {
                  final items = state.recommended.isEmpty
                      ? state.scholarships.take(6).toList()
                      : state.recommended;
                  if (items.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(28),
                        child: Text('Aucune bourse disponible pour le moment.'),
                      ),
                    );
                  }
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (_, index) => Padding(
                          padding: const EdgeInsets.only(bottom: 13),
                          child: ScholarshipCard(
                            key: ValueKey(items[index].id),
                            scholarship: items[index],
                          ),
                        ),
                        childCount: items.length,
                      ),
                    ),
                  );
                }
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: ShimmerList(),
                  ),
                );
              },
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 112)),
          ],
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  const _RoundAction({required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(child: child),
          ),
        ),
      );
}

class _NotificationIcon extends StatelessWidget {
  final int count;
  const _NotificationIcon({required this.count});

  @override
  Widget build(BuildContext context) => Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.notifications_none_rounded,
              color: AppTheme.textPrimary, size: 23),
          if (count > 0)
            Positioned(
              right: -5,
              top: -5,
              child: Container(
                padding: const EdgeInsets.all(3),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                decoration: const BoxDecoration(
                  color: AppTheme.accent,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  count > 9 ? '9+' : '$count',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      );
}

class _SearchEntry extends StatelessWidget {
  final VoidCallback onTap;
  const _SearchEntry({required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: const Row(
              children: [
                Icon(Icons.search_rounded, color: AppTheme.secondary, size: 22),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Quel est votre prochain objectif ?',
                    style: TextStyle(color: AppTheme.secondary, fontSize: 14),
                  ),
                ),
                Icon(Icons.tune_rounded, color: AppTheme.primary, size: 20),
              ],
            ),
          ),
        ),
      );
}

class _DiscoveryHero extends StatelessWidget {
  final String userName;
  const _DiscoveryHero({required this.userName});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 246,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primary, AppTheme.primaryLight, AppTheme.primaryLight],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x261B2FBE),
            blurRadius: 26,
            offset: Offset(0, 13),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -48,
            top: -70,
            child: Container(
              width: 230,
              height: 230,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: .09), width: 34),
              ),
            ),
          ),
          Positioned(
            right: 18,
            bottom: -70,
            child: Icon(Icons.auto_awesome_rounded,
                size: 190, color: AppTheme.gold.withValues(alpha: .10)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(23, 24, 22, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .13),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white.withValues(alpha: .18)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.explore_rounded, color: AppTheme.gold, size: 14),
                      SizedBox(width: 6),
                      Text('VOTRE AVENIR, SANS FRONTIÈRES',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            letterSpacing: 1.05,
                            fontWeight: FontWeight.w800,
                          )),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  userName.isEmpty ? 'Votre prochaine opportunité commence ici.' : 'De nouveaux horizons vous attendent, $userName.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    height: 1.12,
                    letterSpacing: -.6,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'Trouvez des bourses qui correspondent à vos ambitions et à votre parcours.',
                  maxLines: 2,
                  style: TextStyle(color: AppTheme.surfaceVariant, fontSize: 12, height: 1.45),
                ),
                const Spacer(),
                SizedBox(
                  height: 42,
                  child: ElevatedButton(
                    onPressed: () => context.go('/explore'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const AppTheme.primaryLight,
                      foregroundColor: AppTheme.primary,
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Découvrir les bourses',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded, size: 16),
                      ],
                    ),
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

class _SectionHeading extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String action;
  final VoidCallback onTap;
  const _SectionHeading({
    required this.eyebrow,
    required this.title,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(eyebrow,
                    style: const TextStyle(
                      color: AppTheme.primaryLight,
                      fontSize: 9,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w800,
                    )),
                const SizedBox(height: 5),
                Text(title,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 19,
                      letterSpacing: -.4,
                      fontWeight: FontWeight.w800,
                    )),
              ],
            ),
          ),
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.only(left: 8, bottom: 1),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(action,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
          ),
        ],
      );
}
