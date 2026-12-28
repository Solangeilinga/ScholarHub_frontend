import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../features/scholarships/models/scholarship_model.dart';
import '../../features/scholarships/bloc/scholarship_bloc.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/display_formatters.dart';

class ScholarshipCard extends StatefulWidget {
  final Scholarship scholarship;
  const ScholarshipCard({super.key, required this.scholarship});

  @override
  State<ScholarshipCard> createState() => _ScholarshipCardState();
}

class _ScholarshipCardState extends State<ScholarshipCard> {
  bool _pressed = false;

  String _date(DateTime? value) =>
      value == null ? 'Date non communiquée' : formatDateFr(value);

  @override
  Widget build(BuildContext context) {
    final scholarship = widget.scholarship;
    return AnimatedScale(
      scale: _pressed ? .985 : 1,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      child: Material(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            context.push('/scholarships/${scholarship.id}', extra: scholarship);
          },
          onHighlightChanged: (value) => setState(() => _pressed = value),
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppTheme.border.withValues(alpha: .85)),
              boxShadow: const [
                BoxShadow(color: Color(0x0B172554), blurRadius: 22, offset: Offset(0, 9)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ProviderMark(scholarship: scholarship),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(scholarship.provider.toUpperCase(),
                              maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppTheme.secondary, fontSize: 10,
                                letterSpacing: .75, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 6),
                            Text(scholarship.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15,
                                height: 1.28, fontWeight: FontWeight.w800, letterSpacing: -.25)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    _BookmarkButton(scholarship: scholarship),
                  ],
                ),
                const SizedBox(height: 17),
                Wrap(
                  spacing: 7, runSpacing: 7,
                  children: [
                    _InfoPill(label: scholarship.typeLabel,
                      background: AppTheme.primary.withValues(alpha: .09), foreground: AppTheme.primary),
                    ...scholarship.level.take(2).map((level) => _InfoPill(
                      label: formatLevelLabel(level), background: AppTheme.surfaceVariant,
                      foreground: AppTheme.secondary)),
                    if (scholarship.level.length > 2)
                      _InfoPill(label: '+${scholarship.level.length - 2}',
                        background: AppTheme.surfaceVariant, foreground: AppTheme.secondary),
                  ],
                ),
                const SizedBox(height: 16),
                Container(height: 1, color: AppTheme.border.withValues(alpha: .75)),
                const SizedBox(height: 13),
                Row(
                  children: [
                    Icon(Icons.schedule_rounded, size: 16,
                      color: scholarship.isExpiringSoon ? AppTheme.accent : AppTheme.secondary),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(_date(scholarship.deadline), maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: scholarship.isExpiringSoon ? AppTheme.accent : AppTheme.secondary,
                          fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
                    if (scholarship.amount != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                        decoration: BoxDecoration(color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [BoxShadow(color: Color(0x22172554), blurRadius: 9, offset: Offset(0, 4))]),
                        child: Text(scholarship.amountFormatted, maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                      ),
                  ],
                ),
                if (scholarship.isExpiringSoon) ...[
                  const SizedBox(height: 12),
                  Row(children: [
                    const Icon(Icons.bolt_rounded, size: 15, color: AppTheme.accent),
                    const SizedBox(width: 5),
                    Text('Expire dans ${scholarship.daysLeft} jour(s)',
                      style: const TextStyle(color: AppTheme.accent, fontSize: 11, fontWeight: FontWeight.w800)),
                  ]),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProviderMark extends StatelessWidget {
  final Scholarship scholarship;
  const _ProviderMark({required this.scholarship});

  @override
  Widget build(BuildContext context) => Container(
    width: 54, height: 54,
    decoration: BoxDecoration(
      color: AppTheme.surfaceVariant,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: AppTheme.border.withValues(alpha: .7)),
      boxShadow: const [BoxShadow(color: Color(0x10172554), blurRadius: 10, offset: Offset(0, 4))],
      image: scholarship.providerLogo != null
        ? DecorationImage(image: NetworkImage(scholarship.providerLogo!), fit: BoxFit.cover) : null,
    ),
    child: scholarship.providerLogo == null
      ? const Icon(Icons.account_balance_rounded, color: AppTheme.primary, size: 25) : null,
  );
}

class _InfoPill extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;
  const _InfoPill({required this.label, required this.background, required this.foreground});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(9)),
    child: Text(label, style: TextStyle(color: foreground, fontSize: 10, fontWeight: FontWeight.w800)),
  );
}

class _BookmarkButton extends StatefulWidget {
  final Scholarship scholarship;
  const _BookmarkButton({required this.scholarship});
  @override
  State<_BookmarkButton> createState() => _BookmarkButtonState();
}

class _BookmarkButtonState extends State<_BookmarkButton> with SingleTickerProviderStateMixin {
  late bool _isSaved;
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _isSaved = widget.scholarship.isSaved;
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 280));
    _scale = Tween<double>(begin: 1, end: 1.22).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
  }

  @override
  void didUpdateWidget(covariant _BookmarkButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scholarship.isSaved != widget.scholarship.isSaved) {
      _isSaved = widget.scholarship.isSaved;
    }
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  void _toggle() {
    HapticFeedback.lightImpact();
    final next = !_isSaved;
    setState(() => _isSaved = next);
    _controller.forward(from: 0);
    context.read<ScholarshipBloc>().add(ToggleSaveEvent(id: widget.scholarship.id, isSaved: next));
  }

  @override
  Widget build(BuildContext context) => BlocListener<ScholarshipBloc, ScholarshipState>(
    listenWhen: (_, current) => current is ScholarshipSavedToggledState &&
      current.scholarshipId == widget.scholarship.id,
    listener: (context, state) {
      if (state is ScholarshipSavedToggledState) setState(() => _isSaved = state.isSaved);
    },
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggle,
      child: ScaleTransition(
        scale: _scale,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: _isSaved ? AppTheme.primary.withValues(alpha: .1) : AppTheme.background,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(_isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            color: _isSaved ? AppTheme.primary : AppTheme.secondary, size: 20),
        ),
      ),
    ),
  );
}
