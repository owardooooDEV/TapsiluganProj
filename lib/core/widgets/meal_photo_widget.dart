import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Displays a meal photo from an asset path, network/blob URL (web),
/// or local file path (Android gallery/camera).
class MealPhotoWidget extends StatelessWidget {
  final String path;
  final BoxFit fit;
  final Widget fallback;

  const MealPhotoWidget({
    super.key,
    required this.path,
    required this.fallback,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: fit,
        cacheWidth: 400,
        errorBuilder: (_, _, _) => fallback,
      );
    }

    if (kIsWeb ||
        path.startsWith('http://') ||
        path.startsWith('https://') ||
        path.startsWith('blob:') ||
        path.startsWith('data:')) {
      return Image.network(
        path,
        fit: fit,
        errorBuilder: (_, _, _) => fallback,
      );
    }

    return Image.file(
      File(path),
      fit: fit,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
