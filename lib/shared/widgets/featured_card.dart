import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../features/scholarships/models/scholarship_model.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/display_formatters.dart';

class FeaturedCard extends StatefulWidget {
  final Scholarship scholarship;
  const FeaturedCard({super.key, required this.scholarship});
  @override
  State<FeaturedCard> createState() => _FeaturedCardState();
}

class _FeaturedCardState extends State<FeaturedCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final scholarship = widget.scholarship;
    return SizedBox(
      width: 292,
      child: AnimatedScale(
        scale: _pressed ? .975 : 1,
        duration: const Duration(milliseconds: 160),
        child: Material(
          color: AppTheme.primary,
          borderRadius: BorderRadius.circular(25),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              context.push('/scholarships/${scholarship.id}');
            },
            onHighlightChanged: (value) => setState(() => _pressed = value),
            borderRadius: BorderRadius.circular(25),
            child: Container(
              padding: const EdgeInsets.all(19),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [AppTheme.primary, AppTheme.primaryLight],
                ),
                boxShadow: const [BoxShadow(color: Color(0x331B2FBE), blurRadius: 22, offset: Offset(0, 10))],
              ),
              child: Stack(
                children: [
                  Positioned(right: -46, top: -58,
                    child: Container(width: 170, height: 170,
                      decoration: BoxDecoration(shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: .035),
                        border: Border.all(color: Colors.white.withValues(alpha: .12), width: 1.2)))),
                  Positioned(right: 13, top: 58,
                    child: Transform.rotate(angle: -.28,
                      child: Container(width: 58, height: 82,
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(18),
                          color: AppTheme.accent.withValues(alpha: .12),
                          border: Border.all(color: Colors.white.withValues(alpha: .13)))))),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                          decoration: BoxDecoration(color: AppTheme.gold, borderRadius: BorderRadius.circular(30),
                            boxShadow: const [BoxShadow(color: Color(0x33FFD700), blurRadius: 10, offset: Offset(0, 4))]),
                          child: Text(scholarship.typeLabel.toUpperCase(),
                            style: const TextStyle(color: AppTheme.primary, fontSize: 9,
                              letterSpacing: .65, fontWeight: FontWeight.w900)),
                        ),
                        const Spacer(),
                        const Icon(Icons.auto_awesome_rounded, color: AppTheme.gold, size: 20),
                      ]),
                      const SizedBox(height: 18),
                      Row(children: [
                        Container(
                          width: 38, height: 38,
                          decoration: BoxDecoration(color: Colors.white.withValues(alpha: .15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white.withValues(alpha: .16)),
                            image: scholarship.providerLogo != null
                              ? DecorationImage(image: NetworkImage(scholarship.providerLogo!), fit: BoxFit.cover) : null),
                          child: scholarship.providerLogo == null
                            ? const Icon(Icons.account_balance_rounded, color: Colors.white, size: 19) : null,
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(scholarship.provider, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppTheme.surfaceVariant, fontSize: 11, fontWeight: FontWeight.w700))),
                      ]),
                      const SizedBox(height: 12),
                      Text(scholarship.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 17, height: 1.23,
                          letterSpacing: -.3, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      Container(height: 1, color: Colors.white.withValues(alpha: .16)),
                      const SizedBox(height: 12),
                      Row(children: [
                        const Icon(Icons.event_rounded, color: AppTheme.gold, size: 15),
                        const SizedBox(width: 7),
                        Expanded(child: Text(
                          scholarship.deadline != null ? formatDateFr(scholarship.deadline!) : 'Date non communiquée',
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppTheme.surfaceVariant, fontSize: 10, fontWeight: FontWeight.w700))),
                        if (scholarship.amount != null)
                          Text(scholarship.amountFormatted, style: const TextStyle(color: AppTheme.gold,
                            fontSize: 12, fontWeight: FontWeight.w900)),
                      ]),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
