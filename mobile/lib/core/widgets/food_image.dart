import 'package:material_ui/material_ui.dart';

/// source: null أو 'asset:assets/images/...' أو رابط http
class FoodImage extends StatelessWidget {
  const FoodImage({
    super.key,
    required this.source,
    required this.fallback,
    this.fit = BoxFit.cover,
  });

  final String? source;
  final Widget fallback;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final s = source;
    if (s == null || s.isEmpty) return fallback;

    if (s.startsWith('asset:')) {
      return Image.asset(
        s.substring(6),
        fit: fit,
        errorBuilder: (context, error, stack) => fallback,
      );
    }

    return Image.network(
      s,
      fit: fit,
      errorBuilder: (context, error, stack) => fallback,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : fallback,
    );
  }
}
