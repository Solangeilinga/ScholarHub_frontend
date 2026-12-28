import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Logo institution avec monogramme de secours lorsque l'image est absente
/// ou que son URL ne répond pas.
class ProviderLogoMark extends StatelessWidget {
  final String provider;
  final String? imageUrl;
  final double size;
  final bool darkBackground;

  const ProviderLogoMark({
    super.key,
    required this.provider,
    this.imageUrl,
    this.size = 54,
    this.darkBackground = false,
  });

  String get _initials {
    final words = provider.trim().split(RegExp(r'\\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return 'SH';
    if (words.length == 1) {
      final word = words.first;
      return word.substring(0, word.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${words[0][0]}${words[1][0]}'.toUpperCase();
  }

  Widget _fallback() {
    final foreground = darkBackground ? Colors.white : AppTheme.primary;
    final background = darkBackground
        ? Colors.white.withValues(alpha: .16)
        : AppTheme.surfaceVariant;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * .30),
        border: Border.all(
          color: darkBackground
              ? Colors.white.withValues(alpha: .28)
              : AppTheme.border,
        ),
      ),
      child: Center(
        child: Text(
          _initials,
          maxLines: 1,
          style: TextStyle(
            color: foreground,
            fontSize: size * .30,
            fontWeight: FontWeight.w900,
            letterSpacing: .6,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();
    final uri = url == null ? null : Uri.tryParse(url);
    final hasValidImage = uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;

    if (!hasValidImage) return _fallback();

    return ClipRRect(
      borderRadius: BorderRadius.circular(size * .30),
      child: SizedBox(
        width: size,
        height: size,
        child: Image.network(
          url!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallback(),
          loadingBuilder: (context, child, progress) =>
              progress == null ? child : _fallback(),
        ),
      ),
    );
  }
}
