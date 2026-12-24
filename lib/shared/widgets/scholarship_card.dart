import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../features/scholarships/models/scholarship_model.dart';
import '../../features/scholarships/bloc/scholarship_bloc.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/display_formatters.dart';

class ScholarshipCard extends StatelessWidget {
  final Scholarship scholarship;
  const ScholarshipCard({super.key, required this.scholarship});

  String _date(DateTime? value) =>
      value == null ? 'Date non communiquée' : formatDateFr(value);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: () => context.push('/scholarships/${scholarship.id}', extra: scholarship),
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppTheme.border),
            boxShadow: const [
              BoxShadow(color: Color(0x09172B4D), blurRadius: 18, offset: Offset(0, 7)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7EBFA),
                      borderRadius: BorderRadius.circular(15),
                      image: scholarship.providerLogo != null
                          ? DecorationImage(
                              image: NetworkImage(scholarship.providerLogo!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: scholarship.providerLogo == null
                        ? const Icon(Icons.account_balance_rounded,
                            color: AppTheme.primary, size: 25)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            scholarship.provider,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.secondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            scholarship.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 15,
                              height: 1.25,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  _BookmarkButton(scholarship: scholarship),
                ],
              ),
              const SizedBox(height: 15),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  _InfoPill(
                    label: scholarship.typeLabel,
                    background: const Color(0xFFE7EBFA),
                    foreground: AppTheme.primary,
                  ),
                  ...scholarship.level.take(2).map((level) => _InfoPill(
                        label: formatLevelLabel(level),
                        background: const Color(0xFFEEF1FB),
                        foreground: AppTheme.secondary,
                      )),
                  if (scholarship.level.length > 2)
                    _InfoPill(
                      label: '+${scholarship.level.length - 2}',
                      background: const Color(0xFFF0F3F8),
                      foreground: AppTheme.secondary,
                    ),
                ],
              ),
              const SizedBox(height: 15),
              Container(height: 1, color: const Color(0xFFF0F2F6)),
              const SizedBox(height: 13),
              Row(
                children: [
                  const Icon(Icons.event_outlined, size: 16, color: AppTheme.secondary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _date(scholarship.deadline),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: scholarship.isExpiringSoon ? AppTheme.accent : AppTheme.secondary,
                        fontSize: 11,
                        fontWeight: scholarship.isExpiringSoon ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ),
                  if (scholarship.amount != null) ...[
                    const SizedBox(width: 8),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          scholarship.amountFormatted,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (scholarship.isExpiringSoon) ...[
                const SizedBox(height: 11),
                Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 14, color: AppTheme.accent),
                    const SizedBox(width: 5),
                    Text(
                      'Expire dans ${scholarship.daysLeft} jour(s)',
                      style: const TextStyle(
                        color: AppTheme.accent,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 13),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Voir les détails',
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Icon(Icons.arrow_forward_rounded,
                      color: AppTheme.primary, size: 16),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;
  const _InfoPill({
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label,
            style: TextStyle(
              color: foreground,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            )),
      );
}

class _BookmarkButton extends StatefulWidget {
  final Scholarship scholarship;
  const _BookmarkButton({required this.scholarship});

  @override
  State<_BookmarkButton> createState() => _BookmarkButtonState();
}

class _BookmarkButtonState extends State<_BookmarkButton>
    with SingleTickerProviderStateMixin {
  late bool _isSaved;
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _isSaved = widget.scholarship.isSaved;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _scale = Tween<double>(begin: 1, end: 1.25).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
  }

  @override
  void didUpdateWidget(covariant _BookmarkButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scholarship.isSaved != widget.scholarship.isSaved) {
      _isSaved = widget.scholarship.isSaved;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    HapticFeedback.lightImpact();
    final next = !_isSaved;
    setState(() => _isSaved = next);
    _controller.forward(from: 0);
    context.read<ScholarshipBloc>().add(
      ToggleSaveEvent(id: widget.scholarship.id, isSaved: next),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ScholarshipBloc, ScholarshipState>(
      listenWhen: (_, current) =>
          current is ScholarshipSavedToggledState &&
          current.scholarshipId == widget.scholarship.id,
      listener: (context, state) {
        if (state is ScholarshipSavedToggledState) {
          setState(() => _isSaved = state.isSaved);
        }
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggle,
        child: ScaleTransition(
          scale: _scale,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: _isSaved ? const Color(0xFFE7EBFA) : const Color(0xFFEEF1FB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: _isSaved ? AppTheme.primary : AppTheme.secondary,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}
