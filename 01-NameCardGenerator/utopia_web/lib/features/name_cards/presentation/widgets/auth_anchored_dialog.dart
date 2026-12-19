// Shared modal shell for confirmation and form flows, with responsive sizing, compact layouts, and entrance transitions.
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
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String description;
  final Widget child;
  final List<Widget>? actions;
  final Widget? extra;
  final bool compact;

  Widget _icon(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(UdsRadius.md),
      ),
      child: Icon(icon, color: theme.colorScheme.primary),
    );
  }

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
              padding: const EdgeInsets.all(UdsSpacing.lg),
              child: compact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _icon(context),
                        const SizedBox(height: UdsSpacing.md),
                        Text(
                          title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: UdsSpacing.xs),
                        Text(
                          description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.45,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.topRight,
                          child: _icon(context),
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
            if (!compact) ...[
              Divider(height: 1, color: theme.dividerColor),
              Padding(
                padding: const EdgeInsets.all(UdsSpacing.lg),
                child: child,
              ),
              if (extra != null) extra!,
            ],
            if (actions != null && actions!.isNotEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  UdsSpacing.lg,
                  compact ? 0 : UdsSpacing.sm,
                  UdsSpacing.lg,
                  UdsSpacing.lg,
                ),
                child: Row(
                  children: actions!,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

Future<T?> showAuthAnchoredDialog<T>({
  required BuildContext context,
  required Widget child,
  double maxWidth = 600,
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
            final width = constraints.maxWidth - 32 < maxWidth
                ? constraints.maxWidth - 32
                : maxWidth;
            final height = constraints.maxHeight - 40;
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: width,
                  maxHeight: height,
                ),
                child: SingleChildScrollView(
                  child: SizedBox(
                    width: width,
                    child: child,
                  ),
                ),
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
