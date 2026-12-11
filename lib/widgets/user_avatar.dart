import 'package:material_ui/material_ui.dart';

/// Displays a user's profile image via [Image.network] with an automatic
/// styled initials [CircleAvatar] fallback whenever [photoUrl] is empty,
/// invalid, or fails to load (including offline mode).
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.photoUrl,
    required this.initials,
    this.radius = 36,
  });

  final String photoUrl;
  final String initials;
  final double radius;

  bool get _hasValidUrl {
    final trimmed = photoUrl.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final diameter = radius * 2;

    Widget buildFallback() {
      return CircleAvatar(
        radius: radius,
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
        child: Text(
          initials,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.onPrimaryContainer,
          ),
        ),
      );
    }

    if (!_hasValidUrl) {
      return buildFallback();
    }

    return SizedBox(
      width: diameter,
      height: diameter,
      child: ClipOval(
        child: Image.network(
          photoUrl.trim(),
          width: diameter,
          height: diameter,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return CircleAvatar(
              radius: radius,
              backgroundColor: colorScheme.surfaceContainerHighest,
              child: const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) => buildFallback(),
        ),
      ),
    );
  }
}
