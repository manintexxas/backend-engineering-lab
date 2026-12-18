import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

import '../../data/models/name_card.dart';

class NameCardListTile extends StatelessWidget {
  const NameCardListTile({
    super.key,
    required this.card,
    required this.onTap,
    this.selected = false,
    this.trailing,
    this.photoUrl,
  });

  final NameCard card;
  final VoidCallback onTap;
  final bool selected;
  final Widget? trailing;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = card.stateAt();
    final accent = switch (status) {
      NameCardState.newCard => theme.colorScheme.primary,
      NameCardState.renewed => const Color(0xFF3C8A68),
      NameCardState.expired => const Color(0xFFB77935),
      NameCardState.recovery => const Color(0xFFB77935),
      NameCardState.deleted => theme.colorScheme.error,
    };

    return Material(
      color: selected
          ? theme.colorScheme.primary.withValues(alpha: 0.07)
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: UdsSpacing.md,
            vertical: UdsSpacing.sm,
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(UdsRadius.sm),
                child: Container(
                  width: 44,
                  height: 44,
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: photoUrl == null
                      ? Icon(
                          Icons.person_outline_rounded,
                          color: theme.colorScheme.onSurfaceVariant,
                        )
                      : Image.network(
                          photoUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Icon(
                            Icons.broken_image_outlined,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: UdsSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: UdsSpacing.xs),
                    Text(
                      card.programId,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: UdsSpacing.sm),
              SizedBox(
                width: 96,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: UdsSpacing.sm,
                      vertical: UdsSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(UdsRadius.sm),
                    ),
                    child: Text(
                      status.label,
                      textAlign: TextAlign.left,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: UdsSpacing.sm),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 220),
                  child: trailing!,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
