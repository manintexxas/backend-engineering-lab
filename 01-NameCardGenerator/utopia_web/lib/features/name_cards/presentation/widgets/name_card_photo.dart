// Renders card photos from in-memory upload bytes or a network URL, with a consistent placeholder when neither image can be displayed.
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

class NameCardPhotoView extends StatelessWidget {
  const NameCardPhotoView({
    super.key,
    required this.width,
    required this.height,
    this.photoUrl,
    this.photoBytes,
    this.bordered = false,
    this.radius = UdsRadius.sm,
  });

  final double width;
  final double height;
  final String? photoUrl;
  final Uint8List? photoBytes;
  final bool bordered;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasBytes = photoBytes != null;
    final hasUrl = photoUrl != null && photoUrl!.isNotEmpty;

    Widget image;
    if (hasBytes) {
      image = Image.memory(
        photoBytes!,
        width: width,
        height: height,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, __, ___) => _fallback(theme),
      );
    } else if (hasUrl) {
      image = Image.network(
        photoUrl!,
        key: ValueKey(photoUrl),
        width: width,
        height: height,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, __, ___) => _fallback(theme),
      );
    } else {
      image = _fallback(theme);
    }

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(radius),
      ),
      foregroundDecoration: bordered
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: theme.dividerColor),
            )
          : null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox.expand(
          child: hasBytes || hasUrl ? image : Center(child: image),
        ),
      ),
    );
  }

  Widget _fallback(ThemeData theme) => Center(
        child: Icon(
          Icons.person_outline_rounded,
          size: width < 64 ? 26 : 38,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
}
