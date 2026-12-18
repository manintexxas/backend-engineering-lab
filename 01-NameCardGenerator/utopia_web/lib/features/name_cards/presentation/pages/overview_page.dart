import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

import '../../data/models/name_card.dart';
import '../../data/repositories/name_card_repository.dart';
import '../widgets/auth_anchored_dialog.dart';
import '../widgets/edit_name_card_dialog.dart';
import '../widgets/name_card_list_tile.dart';
import '../widgets/name_card_photo.dart';
import '../widgets/workspace_section.dart';

class OverviewPage extends StatefulWidget {
  const OverviewPage({
    super.key,
    required this.repository,
    required this.onOpenCard,
    required this.onCreate,
  });
  final NameCardRepository repository;
  final ValueChanged<String> onOpenCard;
  final VoidCallback onCreate;

  @override
  State<OverviewPage> createState() => _OverviewPageState();
}

class _OverviewData {
  const _OverviewData(this.active, this.archive);
  final List<NameCard> active;
  final List<NameCard> archive;
  List<NameCard> get all => [...active, ...archive];
  int count(NameCardState state) =>
      all.where((card) => card.stateAt() == state).length;
}

class _OverviewPageState extends State<OverviewPage> {
  late Future<_OverviewData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_OverviewData> _load() async {
    final values = await Future.wait([
      widget.repository.list(),
      widget.repository.listArchive(),
    ]);
    return _OverviewData(values[0], values[1]);
  }

  void _reload() => setState(() => _future = _load());

  Future<void> _edit(NameCard card) async {
    final value = await showAuthAnchoredDialog<NameCard>(
      context: context,
      maxWidth: 560,
      child: EditNameCardDialog(card: card, repository: widget.repository),
    );
    if (value != null && mounted) {
      _reload();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name card updated.')),
      );
    }
  }

  Future<void> _action(
    Future<NameCard> Function() callback,
    String success,
  ) async {
    try {
      await callback();
      if (!mounted) return;
      _reload();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(success)),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Action failed: $error')),
        );
      }
    }
  }

  Future<void> _archive(NameCard card) async {
    final confirmed = await showAuthAnchoredDialog<bool>(
      context: context,
      maxWidth: 390,
      child: AuthAnchoredDialog(
        compact: true,
        icon: Icons.archive_outlined,
        title: 'Move to archive?',
        description: card.name +
            ' will be recoverable for 7 days, subject to its expiry window.',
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
      await _action(
        () => widget.repository.archive(card.programId),
        'Name card moved to archive.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_OverviewData>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _LoadError(error: snapshot.error!, onRetry: _reload);
        }

        final data = snapshot.data!;
        final all = data.all;
        final expired = data.count(NameCardState.expired);
        final recovery = data.count(NameCardState.recovery);
        final chart = <(NameCardState, int)>[
          (NameCardState.newCard, data.count(NameCardState.newCard)),
          (NameCardState.renewed, data.count(NameCardState.renewed)),
          (NameCardState.expired, expired),
          (NameCardState.recovery, recovery),
          (NameCardState.deleted, data.count(NameCardState.deleted)),
        ];

        return SingleChildScrollView(
          padding: const EdgeInsets.all(UdsSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Heading(
                title: 'Good to see you.',
                subtitle: 'A clear overview of your UTOPIA community.',
                action: FilledButton.icon(
                  onPressed: widget.onCreate,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Create name card'),
                ),
              ),
              const SizedBox(height: UdsSpacing.lg),
              LayoutBuilder(
                builder: (context, constraints) {
                  final narrow = constraints.maxWidth < 650;
                  return GridView.count(
                    crossAxisCount: narrow ? 1 : 3,
                    crossAxisSpacing: UdsSpacing.md,
                    mainAxisSpacing: UdsSpacing.md,
                    childAspectRatio: narrow ? 5.0 : 1.9,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      MetricCard(
                        label: 'Total records',
                        value: all.length.toString(),
                        icon: Icons.badge_outlined,
                        helper: 'All lifecycle states',
                      ),
                      MetricCard(
                        label: 'Current members',
                        value: data.active.length.toString(),
                        icon: Icons.groups_2_outlined,
                        helper: 'Available in member list',
                      ),
                      MetricCard(
                        label: 'Recoverable',
                        value: recovery.toString(),
                        icon: Icons.settings_backup_restore_rounded,
                        helper: expired == 0
                            ? 'Inside recovery window'
                            : '$expired expired, pending renewal',
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: UdsSpacing.lg),
              _LifecycleChart(distribution: chart, total: all.length),
              const SizedBox(height: UdsSpacing.lg),
              _MemberList(
                cards: data.active,
                repository: widget.repository,
                onSelect: widget.onOpenCard,
                onChange: _edit,
                onRenew: (card) => _action(
                  () => widget.repository.renew(card.programId),
                  'Name card renewed for another 7 days.',
                ),
                onRecover: (card) => _action(
                  () => widget.repository.recover(card.programId),
                  'Name card recovered.',
                ),
                onArchive: _archive,
                onRefresh: _reload,
                onCreate: widget.onCreate,
              ),
              const SizedBox(height: UdsSpacing.lg),
              _ArchiveList(
                cards: data.archive,
                repository: widget.repository,
                onSelect: widget.onOpenCard,
                onRecover: (card) => _action(
                  () => widget.repository.recover(card.programId),
                  'Name card recovered.',
                ),
                onRefresh: _reload,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({
    required this.title,
    required this.subtitle,
    required this.action,
  });
  final String title;
  final String subtitle;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(builder: (context, constraints) {
      final text = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          )),
          const SizedBox(height: UdsSpacing.xs),
          Text(subtitle, style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          )),
        ],
      );
      if (constraints.maxWidth < 560) {
        return Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [text, const SizedBox(height: UdsSpacing.md), action]);
      }
      return Row(children: [Expanded(child: text), action]);
    });
  }
}

class _LifecycleChart extends StatelessWidget {
  const _LifecycleChart({required this.distribution, required this.total});
  final List<(NameCardState, int)> distribution;
  final int total;

  Color _color(BuildContext context, NameCardState state) {
    final primary = Theme.of(context).colorScheme.primary;
    return switch (state) {
      NameCardState.newCard => primary,
      NameCardState.renewed => const Color(0xFF4B9777),
      NameCardState.expired => const Color(0xFFC18A45),
      NameCardState.recovery => const Color(0xFF9877B6),
      NameCardState.deleted => Theme.of(context).colorScheme.error,
    };
  }

  IconData _icon(NameCardState state) => switch (state) {
    NameCardState.newCard => Icons.fiber_new_outlined,
    NameCardState.renewed => Icons.autorenew_rounded,
    NameCardState.expired => Icons.schedule_rounded,
    NameCardState.recovery => Icons.settings_backup_restore_rounded,
    NameCardState.deleted => Icons.delete_outline_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxCount = distribution.fold<int>(
      0, (maximum, item) => item.$2 > maximum ? item.$2 : maximum,
    );
    return WorkspaceSection(
      title: 'Lifecycle distribution',
      subtitle: 'Live counts by the current seven-day lifecycle state.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Text(total.toString(), style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            )),
            const SizedBox(width: UdsSpacing.sm),
            Text('total records', style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            )),
            const Spacer(),
            Text('LIVE COUNTS', style: theme.textTheme.labelSmall?.copyWith(
              letterSpacing: 1, color: theme.colorScheme.onSurfaceVariant,
            )),
          ]),
          const SizedBox(height: UdsSpacing.lg),
          ...distribution.map((item) {
            final color = _color(context, item.$1);
            final ratio = maxCount == 0 ? 0.0 : item.$2 / maxCount;
            return Padding(
              padding: const EdgeInsets.only(bottom: UdsSpacing.md),
              child: Row(children: [
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    border: Border.all(color: color.withValues(alpha: 0.5)),
                    borderRadius: BorderRadius.circular(UdsRadius.sm),
                    color: color.withValues(alpha: 0.08),
                  ),
                  child: Icon(_icon(item.$1), size: 17, color: color),
                ),
                const SizedBox(width: UdsSpacing.sm),
                SizedBox(width: 94, child: Text(item.$1.label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ))),
                Expanded(child: ClipRRect(
                  borderRadius: BorderRadius.circular(UdsRadius.pill),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 9,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    color: color,
                  ),
                )),
                const SizedBox(width: UdsSpacing.md),
                SizedBox(width: 26, child: Text(
                  item.$2.toString(),
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                )),
              ]),
            );
          }),
        ],
      ),
    );
  }
}

class _MemberList extends StatefulWidget {
  const _MemberList({
    required this.cards,
    required this.repository,
    required this.onSelect,
    required this.onChange,
    required this.onRenew,
    required this.onRecover,
    required this.onArchive,
    required this.onRefresh,
    required this.onCreate,
  });
  final List<NameCard> cards;
  final NameCardRepository repository;
  final ValueChanged<String> onSelect;
  final ValueChanged<NameCard> onChange;
  final ValueChanged<NameCard> onRenew;
  final ValueChanged<NameCard> onRecover;
  final ValueChanged<NameCard> onArchive;
  final VoidCallback onRefresh;
  final VoidCallback onCreate;

  @override
  State<_MemberList> createState() => _MemberListState();
}

class _MemberListState extends State<_MemberList> {
  final _search = TextEditingController();
  final Set<NameCardState> _selectedStates = <NameCardState>{};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final filtered = widget.cards.where((card) {
      final matchesQuery = query.isEmpty ||
          card.name.toLowerCase().contains(query) ||
          card.programId.toLowerCase().contains(query);
      final matchesState = _selectedStates.isEmpty ||
          _selectedStates.contains(card.stateAt());
      return matchesQuery && matchesState;
    }).toList();

    return WorkspaceSection(
      title: 'Member list',
      subtitle: filtered.length.toString() + ' of ' +
          widget.cards.length.toString() + ' current members',
      trailing: IconButton(
        tooltip: 'Refresh list',
        onPressed: widget.onRefresh,
        icon: const Icon(Icons.refresh),
      ),
      padding: EdgeInsets.zero,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.all(UdsSpacing.md),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final search = TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search members',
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
                children: [
                  for (final state in const [
                    NameCardState.newCard,
                    NameCardState.renewed,
                    NameCardState.expired,
                  ])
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

              if (constraints.maxWidth < 560) {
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
        Divider(height: 1, color: Theme.of(context).dividerColor),
        if (filtered.isEmpty)
          SizedBox(
            height: 180,
            child: Column(mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.person_search_outlined, size: 34),
                const SizedBox(height: UdsSpacing.sm),
                Text(widget.cards.isEmpty
                    ? 'No members yet.'
                    : 'No members match these filters.'),
                if (widget.cards.isEmpty)
                  TextButton.icon(
                    onPressed: widget.onCreate,
                    icon: const Icon(Icons.add),
                    label: const Text('Create the first card'),
                  ),
              ],
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 680;
              final rowHeight = compact ? 104.0 : 64.0;
              final visibleRows = filtered.length < 5 ? filtered.length : 5;
              final listHeight = visibleRows == 0
                  ? 0.0
                  : rowHeight * visibleRows + visibleRows - 1;

              return SizedBox(
                height: listHeight,
                child: ListView.separated(
                  primary: false,
                  shrinkWrap: false,
                  physics: const ClampingScrollPhysics(),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) =>
                      Divider(height: 1, color: Theme.of(context).dividerColor),
                  itemBuilder: (context, index) {
                    final card = filtered[index];
                    return _MemberRow(
                      card: card,
                      photoUrl: widget.repository.photoUrl(card),
                      onSelect: () => widget.onSelect(card.programId),
                      onChange: () => widget.onChange(card),
                      onRenew: () => widget.onRenew(card),
                      onRecover: () => widget.onRecover(card),
                      onArchive: () => widget.onArchive(card),
                    );
                  },
                ),
              );
            },
          ),
      ]),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.card,
    required this.photoUrl,
    required this.onSelect,
    required this.onChange,
    required this.onRenew,
    required this.onRecover,
    required this.onArchive,
  });
  final NameCard card;
  final String? photoUrl;
  final VoidCallback onSelect;
  final VoidCallback onChange;
  final VoidCallback onRenew;
  final VoidCallback onRecover;
  final VoidCallback onArchive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = card.stateAt();
    final color = switch (state) {
      NameCardState.newCard => theme.colorScheme.primary,
      NameCardState.renewed => const Color(0xFF4B9777),
      NameCardState.expired => const Color(0xFFC18A45),
      NameCardState.recovery => const Color(0xFF9877B6),
      NameCardState.deleted => theme.colorScheme.error,
    };
    final identity = InkWell(
      onTap: onSelect,
      borderRadius: BorderRadius.circular(UdsRadius.sm),
      child: Row(children: [
        NameCardPhotoView(
          width: 48,
          height: 48,
          photoUrl: photoUrl,
        ),
        const SizedBox(width: UdsSpacing.md),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(card.name, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              )),
            const SizedBox(height: UdsSpacing.xs),
            Text(card.programId, style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            )),
          ],
        )),
        Container(
          width: 34, height: 34,
          decoration: BoxDecoration(
            border: Border.all(color: color.withValues(alpha: 0.65)),
            borderRadius: BorderRadius.circular(UdsRadius.sm),
            color: color.withValues(alpha: 0.08),
          ),
          child: Icon(_stateIcon(state), size: 18, color: color),
        ),
      ]),
    );

    final actions = Wrap(spacing: 0, children: [
      _ActionButton(
        tooltip: 'Change', icon: Icons.edit_outlined,
        enabled: card.canChange, onPressed: onChange,
      ),
      _ActionButton(
        tooltip: 'Renew', icon: Icons.autorenew_rounded,
        enabled: card.canRenewAt(), onPressed: onRenew,
      ),
      _ActionButton(
        tooltip: 'Recover', icon: Icons.settings_backup_restore_rounded,
        enabled: card.canRecoverAt(), onPressed: onRecover,
      ),
      _ActionButton(
        tooltip: 'Archive', icon: Icons.archive_outlined,
        enabled: card.canArchive, onPressed: onArchive,
      ),
    ]);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: UdsSpacing.md, vertical: UdsSpacing.sm,
      ),
      child: LayoutBuilder(builder: (context, constraints) {
        if (constraints.maxWidth < 680) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                Expanded(child: identity),
                const SizedBox(width: UdsSpacing.sm),
                SizedBox(
                  width: 96,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      state.label,
                      textAlign: TextAlign.left,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ]),
              Align(alignment: Alignment.centerRight, child: actions),
            ],
          );
        }
        return Row(children: [
          Expanded(child: identity),
          const SizedBox(width: UdsSpacing.sm),
          SizedBox(
            width: 96,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                state.label,
                textAlign: TextAlign.left,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: UdsSpacing.sm),
          actions,
        ]);
      }),
    );
  }
}

IconData _stateIcon(NameCardState state) => switch (state) {
  NameCardState.newCard => Icons.fiber_new_outlined,
  NameCardState.renewed => Icons.autorenew_rounded,
  NameCardState.expired => Icons.schedule_rounded,
  NameCardState.recovery => Icons.settings_backup_restore_rounded,
  NameCardState.deleted => Icons.delete_outline_rounded,
};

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
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    visualDensity: VisualDensity.compact,
    onPressed: enabled ? onPressed : null,
    icon: Icon(icon, size: 19),
  );
}

class _ArchiveList extends StatefulWidget {
  const _ArchiveList({
    required this.cards,
    required this.repository,
    required this.onSelect,
    required this.onRecover,
    required this.onRefresh,
  });

  final List<NameCard> cards;
  final NameCardRepository repository;
  final ValueChanged<String> onSelect;
  final ValueChanged<NameCard> onRecover;
  final VoidCallback onRefresh;

  @override
  State<_ArchiveList> createState() => _ArchiveListState();
}

class _ArchiveListState extends State<_ArchiveList> {
  final _search = TextEditingController();
  final Set<NameCardState> _selectedStates = <NameCardState>{};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final filtered = widget.cards.where((card) {
      final matchesQuery = query.isEmpty ||
          card.name.toLowerCase().contains(query) ||
          card.programId.toLowerCase().contains(query);
      final matchesState = _selectedStates.isEmpty ||
          _selectedStates.contains(card.stateAt());
      return matchesQuery && matchesState;
    }).toList();

    return WorkspaceSection(
      title: 'Archive',
      subtitle: filtered.length.toString() +
          ' of ' +
          widget.cards.length.toString() +
          ' archived or terminal records',
      trailing: IconButton(
        tooltip: 'Refresh archive',
        onPressed: widget.onRefresh,
        icon: const Icon(Icons.refresh),
      ),
      padding: EdgeInsets.zero,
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
                    hintText: 'Search archived members',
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

                final filters = Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _StateFilterButton(
                      state: NameCardState.recovery,
                      selected: _selectedStates.contains(NameCardState.recovery),
                      onTap: () {
                        setState(() {
                          if (!_selectedStates.add(NameCardState.recovery)) {
                            _selectedStates.remove(NameCardState.recovery);
                          }
                        });
                      },
                    ),
                    const SizedBox(width: UdsSpacing.sm),
                    _StateFilterButton(
                      state: NameCardState.deleted,
                      selected: _selectedStates.contains(NameCardState.deleted),
                      onTap: () {
                        setState(() {
                          if (!_selectedStates.add(NameCardState.deleted)) {
                            _selectedStates.remove(NameCardState.deleted);
                          }
                        });
                      },
                    ),
                  ],
                );

                if (constraints.maxWidth < 520) {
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
          Divider(height: 1, color: Theme.of(context).dividerColor),
          if (filtered.isEmpty)
            SizedBox(
              height: 150,
              child: Center(
                child: Text(
                  widget.cards.isEmpty
                      ? 'The archive is empty.'
                      : 'No archived members match this search or filter.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, color: Theme.of(context).dividerColor),
              itemBuilder: (context, index) {
                final card = filtered[index];
                return NameCardListTile(
                  card: card,
                  photoUrl: widget.repository.photoUrl(card),
                  onTap: () => widget.onSelect(card.programId),
                  trailing: SizedBox(
                    width: 120,
                    child: TextButton.icon(
                      onPressed: card.canRecoverAt()
                          ? () => widget.onRecover(card)
                          : null,
                      icon: const Icon(
                        Icons.settings_backup_restore,
                        size: 17,
                      ),
                      label: const Text('Recover'),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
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

class _LoadError extends StatelessWidget {
  const _LoadError({required this.error, required this.onRetry});
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(child: Padding(
      padding: const EdgeInsets.all(UdsSpacing.xl),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off_outlined, size: 38),
        const SizedBox(height: UdsSpacing.md),
        Text('Could not load the overview',
          style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: UdsSpacing.sm),
        Text(error.toString(), textAlign: TextAlign.center),
        const SizedBox(height: UdsSpacing.md),
        FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Try again'),
        ),
      ]),
    ));
  }
}
