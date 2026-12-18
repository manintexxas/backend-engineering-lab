import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

class NameCardPreview extends StatelessWidget {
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
    this.heightCm,
    this.weightKg,
    this.photoUrl,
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
  final int? heightCm;
  final double? weightKg;
  final String? photoUrl;
  final bool isDraft;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(UdsSpacing.lg),
      decoration: BoxDecoration(
        color: dark ? UdsColors.darkSurface : UdsColors.lightSurface,
        borderRadius: BorderRadius.circular(UdsRadius.lg),
        border: Border.all(color: theme.dividerColor),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xFF263438), Color(0xFF192427)]
              : const [Color(0xFFF6F7F8), Color(0xFFFFFFFF)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_awesome_mosaic_outlined,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: UdsSpacing.sm),
              Text(
                'UTOPIA',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
              const Spacer(),
              Text(
                isDraft ? 'PREVIEW' : 'NAME CARD',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: UdsSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SquarePhoto(photoUrl: photoUrl),
              const SizedBox(width: UdsSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? 'Your name' : name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: UdsSpacing.xs),
                    Text(
                      programId,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: UdsSpacing.sm),
                    _InlineTag(label: gender),
                    const SizedBox(height: UdsSpacing.xs),
                    _InlineTag(label: race),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: UdsSpacing.lg),
          Divider(color: theme.dividerColor),
          const SizedBox(height: UdsSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth < 390 ? 1 : 2;
              return GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: UdsSpacing.md,
                  mainAxisSpacing: UdsSpacing.md,
                  mainAxisExtent: 54,
                ),
                children: [
                  _CardDatum(label: 'Date of birth', value: dateOfBirth),
                  _CardDatum(
                    label: 'Age',
                    value: age == null ? 'Not set' : '$age years',
                  ),
                  _CardDatum(
                    label: 'Height',
                    value: heightCm == null ? 'Not set' : '$heightCm cm',
                  ),
                  _CardDatum(
                    label: 'Weight',
                    value: weightKg == null
                        ? 'Not set'
                        : '${weightKg!.toStringAsFixed(1)} kg',
                  ),
                  _CardDatum(label: 'Address', value: address ?? 'Not set'),
                ],
              );
            },
          ),
          const SizedBox(height: UdsSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(UdsSpacing.md),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(UdsRadius.md),
              border: Border.all(color: theme.dividerColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PERSONAL QUOTE',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: UdsSpacing.sm),
                Text(
                  quote.isEmpty ? 'Your quote will appear here.' : quote,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SquarePhoto extends StatelessWidget {
  const _SquarePhoto({this.photoUrl});

  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(UdsRadius.sm),
      child: Container(
        width: 104,
        height: 104,
        color: theme.colorScheme.surfaceContainerHighest,
        child: photoUrl == null
            ? Icon(
                Icons.person_outline_rounded,
                size: 42,
                color: theme.colorScheme.onSurfaceVariant,
              )
            : Image.network(
                photoUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.broken_image_outlined,
                  size: 34,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
      ),
    );
  }
}

class _InlineTag extends StatelessWidget {
  const _InlineTag({required this.label});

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

class _CardDatum extends StatelessWidget {
  const _CardDatum({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
