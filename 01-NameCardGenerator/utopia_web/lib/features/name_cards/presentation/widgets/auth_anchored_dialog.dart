import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

class AuthAnchoredDialog extends StatelessWidget {
  const AuthAnchoredDialog({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.child,
    this.actions,
    this.extra,
    this.headerAction,
  });

  final IconData icon;
  final String title;
  final String description;
  final Widget child;
  final List<Widget>? actions;
  final Widget? extra;
  final Widget? headerAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      elevation: 18,
      borderRadius: BorderRadius.circular(UdsRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: theme.dividerColor),
          borderRadius: BorderRadius.circular(UdsRadius.lg),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                UdsSpacing.lg, UdsSpacing.lg, UdsSpacing.md, UdsSpacing.md,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(UdsRadius.md),
                    ),
                    child: Icon(icon, color: theme.colorScheme.primary),
                  ),
                  const SizedBox(width: UdsSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        )),
                        const SizedBox(height: UdsSpacing.xs),
                        Text(description, style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        )),
                      ],
                    ),
                  ),
                  if (headerAction != null) headerAction!,
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: theme.dividerColor),
            Padding(
              padding: const EdgeInsets.all(UdsSpacing.lg),
              child: child,
            ),
            if (extra != null) extra!,
            if (actions != null && actions!.isNotEmpty) ...[
              Divider(height: 1, color: theme.dividerColor),
              Padding(
                padding: const EdgeInsets.all(UdsSpacing.md),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: actions!,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Future<T?> showAuthAnchoredDialog<T>({
  required BuildContext context,
  required Widget child,
  GlobalKey? anchorKey,
  bool barrierDismissible = true,
}) {
  Rect? anchorRect;
  final renderObject = anchorKey?.currentContext?.findRenderObject();
  if (renderObject is RenderBox && renderObject.hasSize) {
    anchorRect = renderObject.localToGlobal(Offset.zero) & renderObject.size;
  }

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'Close dialog',
    barrierColor: Colors.black.withValues(alpha: 0.42),
    transitionDuration: UdsMotion.slow,
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = math.min(720.0, constraints.maxWidth - 32).toDouble();
            final maxHeight = constraints.maxHeight - 32;
            final left = anchorRect == null
                ? (constraints.maxWidth - width) / 2
                : anchorRect.left.clamp(16.0, constraints.maxWidth - width - 16).toDouble();
            final desiredTop = anchorRect == null
                ? (constraints.maxHeight - maxHeight) / 2
                : anchorRect.bottom + 12;
            final top = desiredTop.clamp(16.0, constraints.maxHeight - 180).toDouble();
            return Stack(
              children: [
                Positioned(
                  left: left,
                  top: top,
                  width: width,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: constraints.maxHeight - top - 16),
                    child: SingleChildScrollView(
                      child: child,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, dialogChild) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: UdsMotion.slowCurve,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
          child: dialogChild,
        ),
      );
    },
  );
}
