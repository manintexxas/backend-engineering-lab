import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

import '../../data/models/name_card.dart';
import '../../data/repositories/name_card_repository.dart';
import '../widgets/auth_anchored_dialog.dart';
import '../widgets/edit_name_card_dialog.dart';
import '../widgets/name_card_photo.dart';
import '../widgets/workspace_section.dart';

class ListCardPage extends StatefulWidget {
  const ListCardPage({
    super.key,
    required this.repository,
    required this.onOpenCard,
    required this.onCreate,
  });

  final NameCardRepository repository;
  final ValueChanged<String> onOpenCard;
  final VoidCallback onCreate;

  @override
  State<ListCardPage> createState() => _ListCardPageState();
}

class _ListCardData {
  const _ListCardData(this.active, this.archive);

  final List<NameCard> active;
  final List<NameCard> archive;

  List<NameCard> get all => [...active, ...archive];
}

class _ListCardPageState extends State<ListCardPage> {
  final _search = TextEditingController();
  final Set<NameCardState> _selectedStates = <NameCardState>{};
  late Future<_ListCardData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<_ListCardData> _load() async {
    final values = await Future.wait([
      widget.repository.list(),
      widget.repository.listArchive(),
    ]);
    return _ListCardData(values[0], values[1]);
  }

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _edit(NameCard card) async {
    final value = await showAuthAnchoredDialog<NameCard>(
      context: context,
      maxWidth: 760,
      child: EditNameCardDialog(
        card: card,
        repository: widget.repository,
      ),
    );

    if (value != null && mounted) {
      _reload();
      _message('Name card updated.');
    }
  }

  Future<void> _runAction(
    Future<NameCard> Function() callback,
    String success,
  ) async {
    try {
      await callback();
      if (!mounted) return;
      _reload();
      _message(success);
    } catch (error) {
      if (mounted) _message(readableError(error), isError: true);
    }
  }

  Future<void> _moveToArchive(NameCard card) async {
    final confirmed = await showAuthAnchoredDialog<bool>(
      context: context,
      maxWidth: 390,
      child: AuthAnchoredDialog(
        compact: true,
        icon: Icons.archive_outlined,
        title: 'Move to archive?',
        description:
            '${card.name} will be recoverable for 7 days, subject to its expiry window.',
        child: const SizedBox.shrink(),
        actions: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
          ),
          const SizedBox(width: UdsSpacing.sm),
          Expanded(
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Confirm'),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _runAction(
        () => widget.repository.archive(card.programId),
        'Name card moved to archive.',
      );
    }
  }

  void _message(String message, {bool isError = false}) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = isError ? colors.error : colors.primary;
    final messenger = ScaffoldMessenger.of(context);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: colors.surfaceContainerHigh,
          elevation: 8,
          margin: const EdgeInsets.all(UdsSpacing.md),
          padding: const EdgeInsets.symmetric(
            horizontal: UdsSpacing.md,
            vertical: UdsSpacing.sm,
          ),
          duration: const Duration(seconds: 3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(UdsRadius.md),
            side: BorderSide(color: theme.dividerColor),
          ),
          content: Row(
            children: [
              Icon(
                isError
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_outline_rounded,
                color: accent,
                size: 20,
              ),
              const SizedBox(width: UdsSpacing.sm),
              Expanded(
                child: Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();

    return FutureBuilder<_ListCardData>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _ListLoadError(
            error: snapshot.error!,
            onRetry: _reload,
          );
        }

        final data = snapshot.data!;
        final filtered = data.all.where((card) {
          final matchesQuery = query.isEmpty ||
              card.name.toLowerCase().contains(query) ||
              card.programId.toLowerCase().contains(query);
          final matchesState = _selectedStates.isEmpty ||
              _selectedStates.contains(card.stateAt());
          return matchesQuery && matchesState;
        }).toList()
          ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

        return SingleChildScrollView(
          padding: const EdgeInsets.all(UdsSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ListHeading(onCreate: widget.onCreate),
              const SizedBox(height: UdsSpacing.lg),
              WorkspaceSection(
                title: 'All cards',
                subtitle: '${filtered.length} of ${data.all.length} cards',
                padding: EdgeInsets.zero,
                trailing: IconButton(
                  tooltip: 'Refresh list',
                  onPressed: _reload,
                  icon: const Icon(Icons.refresh),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(UdsSpacing.md),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final search = TextField(
                            controller: _search,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              hintText: 'Search name or program ID',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: _search.text.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: 'Clear search',
                                      onPressed: () {
                                        _search.clear();
                                        setState(() {});
                                      },
                                      icon: const Icon(Icons.close),
                                    ),
                            ),
                          );

                          final filters = Wrap(
                            spacing: UdsSpacing.sm,
                            runSpacing: UdsSpacing.sm,
                            children: [
                              for (final state in NameCardState.values)
                                _StateFilterButton(
                                  state: state,
                                  selected: _selectedStates.contains(state),
                                  onTap: () {
                                    setState(() {
                                      if (!_selectedStates.add(state)) {
                                        _selectedStates.remove(state);
                                      }
                                    });
                                  },
                                ),
                            ],
                          );

                          if (constraints.maxWidth < 860) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                search,
                                const SizedBox(height: UdsSpacing.sm),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: filters,
                                ),
                              ],
                            );
                          }

                          return Row(
                            children: [
                              Expanded(child: search),
                              const SizedBox(width: UdsSpacing.md),
                              filters,
                            ],
                          );
                        },
                      ),
                    ),
                    Divider(
                      height: 1,
                      color: Theme.of(context).dividerColor,
                    ),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final compact = constraints.maxWidth < 680;
                        final rowHeight = compact ? 116.0 : 72.0;
                        final listHeight = rowHeight * 4 + 4;

                        if (filtered.isEmpty) {
                          return SizedBox(
                            height: listHeight,
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    data.all.isEmpty
                                        ? Icons.badge_outlined
                                        : Icons.search_off_rounded,
                                    size: 32,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                  const SizedBox(height: UdsSpacing.sm),
                                  Text(
                                    data.all.isEmpty
                                        ? 'No name cards yet.'
                                        : 'No cards match this search or filter.',
                                    textAlign: TextAlign.center,
                                  ),
                                  if (data.all.isEmpty)
                                    TextButton.icon(
                                      onPressed: widget.onCreate,
                                      icon: const Icon(Icons.add),
                                      label: const Text('Create the first card'),
                                    ),
                                ],
                              ),
                            ),
                          );
                        }

                        return SizedBox(
                          height: listHeight,
                          child: ListView.separated(
                            primary: false,
                            physics: const ClampingScrollPhysics(),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) => Divider(
                              height: 1,
                              color: Theme.of(context).dividerColor,
                            ),
                            itemBuilder: (context, index) {
                              final card = filtered[index];
                              return SizedBox(
                                height: rowHeight,
                                child: _CardRow(
                                  card: card,
                                  photoUrl: widget.repository.photoUrl(card),
                                  compact: compact,
                                  onSelect: () =>
                                      widget.onOpenCard(card.programId),
                                  onChange: () => _edit(card),
                                  onRenew: () => _runAction(
                                    () => widget.repository.renew(card.programId),
                                    'Name card renewed for another 7 days.',
                                  ),
                                  onRecover: () => _runAction(
                                    () => widget.repository.recover(card.programId),
                                    'Name card recovered.',
                                  ),
                                  onArchive: () => _moveToArchive(card),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ListHeading extends StatelessWidget {
  const _ListHeading({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final text = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your cards, in one place.',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: UdsSpacing.xs),
            Text(
              'Search, filter, and manage every name card.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        );

        final action = FilledButton.icon(
          onPressed: onCreate,
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Create name card'),
        );

        if (constraints.maxWidth < 560) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              text,
              const SizedBox(height: UdsSpacing.md),
              action,
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: text),
            action,
          ],
        );
      },
    );
  }
}

class _CardRow extends StatelessWidget {
  const _CardRow({
    required this.card,
    required this.photoUrl,
    required this.compact,
    required this.onSelect,
    required this.onChange,
    required this.onRenew,
    required this.onRecover,
    required this.onArchive,
  });

  final NameCard card;
  final String? photoUrl;
  final bool compact;
  final VoidCallback onSelect;
  final VoidCallback onChange;
  final VoidCallback onRenew;
  final VoidCallback onRecover;
  final VoidCallback onArchive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = card.stateAt();
    final color = _stateColor(context, state);
    final deleted = state == NameCardState.deleted;

    final identity = InkWell(
      onTap: onSelect,
      borderRadius: BorderRadius.circular(UdsRadius.sm),
      child: Row(
        children: [
          NameCardPhotoView(
            width: 48,
            height: 48,
            photoUrl: photoUrl,
          ),
          const SizedBox(width: UdsSpacing.md),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  card.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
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
        ],
      ),
    );

    final status = AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeInOutCubic,
      padding: const EdgeInsets.symmetric(
        horizontal: UdsSpacing.sm,
        vertical: UdsSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(UdsRadius.sm),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1).animate(animation),
            child: child,
          ),
        ),
        child: Text(
          state.label,
          key: ValueKey(state),
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );

    final actions = Wrap(
      spacing: 0,
      children: [
        _ActionButton(
          tooltip: 'Change',
          icon: Icons.edit_outlined,
          enabled: !deleted && card.canChange,
          onPressed: onChange,
        ),
        _ActionButton(
          tooltip: 'Renew',
          icon: Icons.autorenew_rounded,
          enabled: !deleted && card.canRenewAt(),
          onPressed: onRenew,
        ),
        _ActionButton(
          tooltip: 'Recover',
          icon: Icons.settings_backup_restore_rounded,
          enabled: !deleted && card.canRecoverAt(),
          onPressed: onRecover,
        ),
        _ActionButton(
          tooltip: 'Archive',
          icon: Icons.archive_outlined,
          enabled: !deleted && card.canArchive,
          onPressed: onArchive,
        ),
      ],
    );

    if (compact) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: UdsSpacing.md,
          vertical: UdsSpacing.sm,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: identity),
                const SizedBox(width: UdsSpacing.sm),
                SizedBox(width: 100, child: Center(child: status)),
              ],
            ),
            const SizedBox(height: UdsSpacing.xs),
            Align(
              alignment: Alignment.centerRight,
              child: actions,
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: UdsSpacing.md,
        vertical: UdsSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(child: identity),
          const SizedBox(width: UdsSpacing.md),
          SizedBox(width: 100, child: Center(child: status)),
          const SizedBox(width: UdsSpacing.sm),
          actions,
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.tooltip,
    required this.icon,
    required this.enabled,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      onPressed: enabled ? onPressed : null,
      icon: Icon(icon, size: 19),
    );
  }
}

class _StateFilterButton extends StatelessWidget {
  const _StateFilterButton({
    required this.state,
    required this.selected,
    required this.onTap,
  });

  final NameCardState state;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _stateColor(context, state);

    return Tooltip(
      message: state.label,
      child: Semantics(
        button: true,
        selected: selected,
        label: state.label,
        child: Material(
          color: selected
              ? color.withValues(alpha: 0.12)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(UdsRadius.sm),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(UdsRadius.sm),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                border: Border.all(
                  color: selected
                      ? color.withValues(alpha: 0.75)
                      : theme.dividerColor,
                ),
                borderRadius: BorderRadius.circular(UdsRadius.sm),
              ),
              child: Icon(
                _stateIcon(state),
                size: 20,
                color: selected ? color : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Color _stateColor(BuildContext context, NameCardState state) {
  final theme = Theme.of(context);
  return switch (state) {
    NameCardState.newCard => theme.colorScheme.primary,
    NameCardState.renewed => const Color(0xFF4B9777),
    NameCardState.expired => const Color(0xFFC18A45),
    NameCardState.recovery => const Color(0xFF9877B6),
    NameCardState.deleted => theme.colorScheme.error,
  };
}

IconData _stateIcon(NameCardState state) => switch (state) {
  NameCardState.newCard => Icons.fiber_new_outlined,
  NameCardState.renewed => Icons.autorenew_rounded,
  NameCardState.expired => Icons.schedule_rounded,
  NameCardState.recovery => Icons.settings_backup_restore_rounded,
  NameCardState.deleted => Icons.delete_outline_rounded,
};

class _ListLoadError extends StatelessWidget {
  const _ListLoadError({
    required this.error,
    required this.onRetry,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(UdsSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 38),
            const SizedBox(height: UdsSpacing.md),
            Text(
              'Could not load the name cards',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: UdsSpacing.sm),
            Text(readableError(error), textAlign: TextAlign.center),
            const SizedBox(height: UdsSpacing.md),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
