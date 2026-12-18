import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

class NameCardDisplay extends StatefulWidget {
  const NameCardDisplay({
    super.key,
    required this.name,
    required this.programId,
    required this.dateOfBirth,
    required this.age,
    required this.gender,
    required this.race,
    required this.address,
    required this.quote,
    this.photoUrl,
    this.heightCm,
    this.weightKg,
  });

  final String name;
  final String programId;
  final String dateOfBirth;
  final int? age;
  final String gender;
  final String race;
  final String? address;
  final String quote;
  final String? photoUrl;
  final int? heightCm;
  final double? weightKg;

  @override
  State<NameCardDisplay> createState() => _NameCardDisplayState();
}

class _NameCardDisplayState extends State<NameCardDisplay> {
  bool _showBack = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final base = dark ? UdsColors.darkSurface : UdsColors.lightSurface;
    final subtle = dark ? UdsColors.darkElevated : UdsColors.lightElevated;

    return AspectRatio(
      aspectRatio: 1.62,
      child: GestureDetector(
        onTap: () => setState(() => _showBack = !_showBack),
        child: AnimatedSwitcher(
          duration: UdsMotion.normal,
          switchInCurve: UdsMotion.normalCurve,
          switchOutCurve: UdsMotion.normalCurve,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.985, end: 1).animate(animation),
              child: child,
            ),
          ),
          child: _showBack
              ? _buildBack(context, base, key: const ValueKey('card-back'))
              : _buildFront(
                  context,
                  base,
                  subtle,
                  key: const ValueKey('card-front'),
                ),
        ),
      ),
    );
  }

  Widget _surface({
    required Widget child,
    required Color base,
    Gradient? gradient,
    Key? key,
  }) {
    final theme = Theme.of(context);
    return Container(
      key: key,
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.all(UdsSpacing.lg),
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(UdsRadius.lg),
        border: Border.all(color: theme.dividerColor),
        gradient: gradient,
      ),
      child: child,
    );
  }

  Widget _buildFront(
    BuildContext context,
    Color base,
    Color subtle, {
    required Key key,
  }) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return _surface(
      base: base,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [subtle, base],
      ),
      key: key,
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
                'NAME CARD',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: UdsSpacing.sm),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _CardPhoto(photoUrl: widget.photoUrl),
                const SizedBox(width: UdsSpacing.md),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.name.trim().isEmpty ? 'Your name' : widget.name,
                        maxLines: 2,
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
                          if (widget.age != null)
                            _DetailTag(label: 'Age ${widget.age}'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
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

  Widget _buildBack(
    BuildContext context,
    Color base, {
    required Key key,
  }) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final muted = theme.colorScheme.onSurfaceVariant;
    return _surface(
      base: base,
      key: key,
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
          const SizedBox(height: UdsSpacing.xs),
          Text(
            widget.programId,
            style: theme.textTheme.labelSmall?.copyWith(
              color: muted,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: UdsSpacing.sm),
          Divider(color: theme.dividerColor),
          Row(
            children: [
              Expanded(
                child: _BackDatum(
                  label: 'DISTRICT',
                  value: widget.address?.isNotEmpty == true
                      ? widget.address!
                      : 'Not set',
                ),
              ),
              const SizedBox(width: UdsSpacing.md),
              Expanded(
                child: _BackDatum(
                  label: 'HEIGHT',
                  value: widget.heightCm == null
                      ? 'Not set'
                      : '${widget.heightCm} cm',
                ),
              ),
              const SizedBox(width: UdsSpacing.md),
              Expanded(
                child: _BackDatum(
                  label: 'WEIGHT',
                  value: widget.weightKg == null
                      ? 'Not set'
                      : '${widget.weightKg!.toStringAsFixed(1)} kg',
                ),
              ),
            ],
          ),
          const SizedBox(height: UdsSpacing.md),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(UdsSpacing.md),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(UdsRadius.md),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Center(
                child: Text(
                  widget.quote.trim().isEmpty
                      ? 'Your quote will appear here.'
                      : widget.quote,
                  textAlign: TextAlign.center,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: UdsSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'UTOPIA MEMBER',
              style: theme.textTheme.labelSmall?.copyWith(
                color: muted,
                letterSpacing: 0.7,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardPhoto extends StatelessWidget {
  const _CardPhoto({required this.photoUrl});

  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(UdsRadius.md),
      child: Container(
        width: 88,
        height: 112,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          border: Border.all(color: theme.dividerColor),
          borderRadius: BorderRadius.circular(UdsRadius.md),
        ),
        child: photoUrl == null || photoUrl!.isEmpty
            ? Icon(
                Icons.person_outline_rounded,
                size: 38,
                color: theme.colorScheme.onSurfaceVariant,
              )
            : Image.network(
                photoUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.person_outline_rounded,
                  size: 38,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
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
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _BackDatum extends StatelessWidget {
  const _BackDatum({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontSize: 9,
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
