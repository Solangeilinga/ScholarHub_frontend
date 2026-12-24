import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/scholarships/models/scholarship_model.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/display_formatters.dart';

class FeaturedCard extends StatelessWidget {
  final Scholarship scholarship;
  const FeaturedCard({super.key, required this.scholarship});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 286,
      child: Material(
        color: const Color(0xFF172554),
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: () => context.push('/scholarships/${scholarship.id}'),
          borderRadius: BorderRadius.circular(22),
          child: Container(
            padding: const EdgeInsets.all(18),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF172554), Color(0xFF245B79)],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -48,
                  top: -55,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: .08), width: 24),
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF79E0D1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            scholarship.typeLabel.toUpperCase(),
                            style: const TextStyle(
                              color: Color(0xFF10234D),
                              fontSize: 9,
                              letterSpacing: .6,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const Spacer(),
                        const Icon(Icons.auto_awesome_rounded,
                            color: Color(0xFF9AE9DE), size: 19),
                      ],
                    ),
                    const SizedBox(height: 17),
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .15),
                            borderRadius: BorderRadius.circular(10),
                            image: scholarship.providerLogo != null
                                ? DecorationImage(
                                    image: NetworkImage(scholarship.providerLogo!),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: scholarship.providerLogo == null
                              ? const Icon(Icons.account_balance_rounded,
                                  color: Colors.white, size: 18)
                              : null,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            scholarship.provider,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFD7E7F3),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 11),
                    Text(
                      scholarship.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        height: 1.2,
                        letterSpacing: -.3,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Container(height: 1, color: Colors.white.withValues(alpha: .16)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.event_outlined,
                            color: Color(0xFF9AE9DE), size: 15),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            scholarship.deadline != null
                                ? formatDateFr(scholarship.deadline!)
                                : 'Date non communiquée',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFD7E7F3),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (scholarship.amount != null)
                          Text(
                            scholarship.amountFormatted,
                            style: const TextStyle(
                              color: Color(0xFF9AE9DE),
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
