// Implements the app's single overlay toast for success, error, and informational feedback, including automatic dismissal.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

enum UtopiaNotificationTone { success, error, info }

class UtopiaNotification {
  UtopiaNotification._();

  static OverlayEntry? _activeEntry;

  static void show(
    BuildContext context,
    String message, {
    UtopiaNotificationTone tone = UtopiaNotificationTone.success,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    _activeEntry?.remove();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _UtopiaNotificationToast(
        message: message,
        tone: tone,
        onDismiss: () {
          if (identical(_activeEntry, entry)) {
            _activeEntry = null;
            entry.remove();
          }
        },
      ),
    );

    _activeEntry = entry;
    overlay.insert(entry);
  }
}

class _UtopiaNotificationToast extends StatefulWidget {
  const _UtopiaNotificationToast({
    required this.message,
    required this.tone,
    required this.onDismiss,
  });

  final String message;
  final UtopiaNotificationTone tone;
  final VoidCallback onDismiss;

  @override
  State<_UtopiaNotificationToast> createState() =>
      _UtopiaNotificationToastState();
}

class _UtopiaNotificationToastState extends State<_UtopiaNotificationToast> {
  Timer? _timer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 3000), _hide);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _visible = true);
    });
  }

  void _hide() {
    if (!mounted) return;
    setState(() => _visible = false);
    Future<void>.delayed(const Duration(milliseconds: 220), () {
      if (mounted) widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (icon, accent) = switch (widget.tone) {
      UtopiaNotificationTone.success =>
        (Icons.check_circle_outline_rounded, colors.primary),
      UtopiaNotificationTone.error =>
        (Icons.error_outline_rounded, colors.error),
      UtopiaNotificationTone.info =>
        (Icons.info_outline_rounded, colors.secondary),
    };

    return Positioned.fill(
      child: IgnorePointer(
        child: SafeArea(
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(UdsSpacing.md),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: AnimatedSlide(
                  offset: _visible ? Offset.zero : const Offset(0, -0.12),
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  child: AnimatedOpacity(
                    opacity: _visible ? 1 : 0,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    child: Semantics(
                      liveRegion: true,
                      child: Material(
                        color: Colors.transparent,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: UdsSpacing.md,
                            vertical: UdsSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(UdsRadius.md),
                            border: Border.all(color: theme.dividerColor),
                            boxShadow: [
                              BoxShadow(
                                color: colors.shadow.withValues(alpha: 0.12),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(icon, color: accent, size: 21),
                              const SizedBox(width: UdsSpacing.sm),
                              Expanded(
                                child: Text(
                                  widget.message,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colors.onSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
