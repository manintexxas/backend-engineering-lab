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
  });

  final IconData icon;
  final String title;
  final String description;
  final Widget child;
  final List<Widget>? actions;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      elevation: 24,
      borderRadius: BorderRadius.circular(UdsRadius.xl),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: theme.dividerColor),
          borderRadius: BorderRadius.circular(UdsRadius.xl),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                UdsSpacing.lg,
                UdsSpacing.md,
                UdsSpacing.lg,
                UdsSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(UdsRadius.md),
                      ),
                      child: Icon(icon, color: theme.colorScheme.primary),
                    ),
                  ),
                  const SizedBox(height: UdsSpacing.xs),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: UdsSpacing.xs),
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.4,
                    ),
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
  bool barrierDismissible = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'Dismiss dialog',
    barrierColor: Colors.black.withValues(alpha: 0.44),
    transitionDuration: UdsMotion.slow,
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxHeight = constraints.maxHeight - 40;
            final width = constraints.maxWidth < 940
                ? constraints.maxWidth - 32
                : 900.0;
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: width,
                  maxHeight: maxHeight,
                ),
                child: SingleChildScrollView(child: child),
              ),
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
