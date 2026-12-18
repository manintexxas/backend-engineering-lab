import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

class NameCardPreview extends StatefulWidget {
  const NameCardPreview({
    super.key,
    required this.name,
    required this.programId,
    required this.dateOfBirth,
    required this.age,
    required this.gender,
    required this.race,
    required this.address,
    required this.quote,
    this.isDraft = false,
  });

  final String name;
  final String programId;
  final String dateOfBirth;
  final int? age;
  final String gender;
  final String race;
  final String? address;
  final String quote;
  final bool isDraft;

  @override
  State<NameCardPreview> createState() => _NameCardPreviewState();
}

class _NameCardPreviewState extends State<NameCardPreview> {
  bool _showBack = false;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = dark ? UdsColors.darkSurface : UdsColors.lightSurface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 1.62,
          child: GestureDetector(
            onTap: () => setState(() => _showBack = !_showBack),
            child: AnimatedSwitcher(
              duration: UdsMotion.normal,
              switchInCurve: UdsMotion.normalCurve,
              switchOutCurve: UdsMotion.normalCurve,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.98, end: 1).animate(animation),
                    child: child,
                  ),
                );
              },
              child: _showBack
                  ? _buildBack(context, base, dark)
                  : _buildFront(context, base, dark),
            ),
          ),
        ),
        const SizedBox(height: UdsSpacing.sm),
        Center(
          child: Text(
            'Tap card to ${_showBack ? 'view front' : 'flip'}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildFront(BuildContext context, Color base, bool dark) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final subtle = dark ? UdsColors.darkElevated : UdsColors.lightElevated;

    return Container(
      key: const ValueKey('name-card-front'),
      padding: const EdgeInsets.all(UdsSpacing.lg),
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(UdsRadius.lg),
        border: Border.all(color: theme.dividerColor),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [subtle, base],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_mosaic_outlined, color: primary),
              const SizedBox(width: UdsSpacing.sm),
              Text(
                'UTOPIA',
                style: theme.textTheme.titleMedium?.copyWith(
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                widget.isDraft ? 'PREVIEW' : 'NAME CARD',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            widget.name.isEmpty ? 'Your name' : widget.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: UdsSpacing.sm),
          Wrap(
            spacing: UdsSpacing.sm,
            runSpacing: UdsSpacing.xs,
            children: [
              _DetailTag(label: widget.gender),
              _DetailTag(label: widget.race),
              if (widget.age != null) _DetailTag(label: 'Age ${widget.age}'),
            ],
          ),
          const Spacer(),
          Divider(color: theme.dividerColor),
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.programId,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(width: UdsSpacing.sm),
              Text(
                widget.dateOfBirth,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBack(BuildContext context, Color base, bool dark) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final muted = theme.colorScheme.onSurfaceVariant;

    return Container(
      key: const ValueKey('name-card-back'),
      width: double.infinity,
      padding: const EdgeInsets.all(UdsSpacing.xl),
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(UdsRadius.lg),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'A PERSONAL NOTE',
            style: theme.textTheme.labelSmall?.copyWith(
              color: primary,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          Expanded(
            flex: 3,
            child: Center(
              child: Text(
                widget.quote.isEmpty ? 'Your quote will appear here.' : widget.quote,
                textAlign: TextAlign.center,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              ),
            ),
          ),
          const Spacer(),
          Text(
            widget.address?.isNotEmpty == true
                ? widget.address!
                : 'UTOPIA MEMBER',
            style: theme.textTheme.bodySmall?.copyWith(
              color: muted,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailTag extends StatelessWidget {
  const _DetailTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: UdsSpacing.sm,
        vertical: UdsSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(UdsRadius.sm),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
