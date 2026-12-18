import 'dart:math' as math;
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

import '../../data/models/name_card.dart';
import '../../data/repositories/name_card_repository.dart';
import '../widgets/create_name_card_form.dart';
import '../widgets/workspace_section.dart';

class OverviewPage extends StatefulWidget {
  const OverviewPage({
    super.key,
    required this.repository,
    required this.onDataChanged,
    required this.isDesktopLayout,
  });

  final NameCardRepository repository;
  final VoidCallback onDataChanged;
  final bool isDesktopLayout;

  @override
  State<OverviewPage> createState() => _OverviewPageState();
}

class _OverviewData {
  const _OverviewData(this.active, this.archive);

  final List<NameCard> active;
  final List<NameCard> archive;

  List<NameCard> get all => [...active, ...archive];

  int count(NameCardState state, DateTime now) =>
      all.where((card) => card.stateAt(now) == state).length;
}

class _OverviewPageState extends State<OverviewPage> {
  late Future<_OverviewData> _future;
  NameCardState? _focusedState;
  final Set<String> _restoringIds = <String>{};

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

  void _toggleFocus(NameCardState state) {
    setState(() {
      _focusedState = _focusedState == state ? null : state;
    });
  }

  void _showBanner(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentMaterialBanner()
      ..showMaterialBanner(
        MaterialBanner(
          content: Text(message),
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
          actions: [
            TextButton(
              onPressed: messenger.hideCurrentMaterialBanner,
              child: const Text('Dismiss'),
            ),
          ],
        ),
      );
  }

  void _showError(Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(readableError(error))),
    );
  }

  Future<void> _quickCreate() async {
    final created = await showDialog<NameCard>(
      context: context,
      builder: (dialogContext) {
        final height = MediaQuery.sizeOf(dialogContext).height * 0.9;
        return Dialog(
          insetPadding: const EdgeInsets.all(UdsSpacing.md),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 820, maxHeight: height),
            child: SizedBox(
              width: double.infinity,
              height: height,
              child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    UdsSpacing.lg,
                    UdsSpacing.md,
                    UdsSpacing.md,
                    UdsSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Quick Create',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: UdsSpacing.xs),
                            Text(
                              'Add a new card to the community.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: Theme.of(context).dividerColor),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(UdsSpacing.md),
                    child: CreateNameCardForm(
                      repository: widget.repository,
                      onCreated: (card) =>
                          Navigator.of(dialogContext).pop(card),
                    ),
                  ),
                ),
              ],
            ),
            ),
          ),
        );
      },
    );

    if (created == null || !mounted) return;
    _showBanner('Name card created and added to New Card.');
    widget.onDataChanged();
  }

  Future<void> _restore(NameCard card) async {
    if (!_restoringIds.add(card.uuid)) return;
    setState(() {});

    try {
      await widget.repository.recover(card.programId);
      if (!mounted) return;
      setState(() => _restoringIds.remove(card.uuid));
      _showBanner('${card.name} restored to Active as Renewed.');
      widget.onDataChanged();
    } catch (error) {
      if (mounted) {
        setState(() => _restoringIds.remove(card.uuid));
        _showError(error);
      }
    }
  }

  Future<void> _inspect(NameCard card, {required bool canRestore}) async {
    final restored = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => _RecordDetailDialog(
        card: card,
        canRestore: canRestore,
        onRestore: () async {
          await widget.repository.recover(card.programId);
          if (dialogContext.mounted) {
            Navigator.of(dialogContext).pop(true);
          }
        },
      ),
    );

    if (restored == true && mounted) {
      _showBanner('${card.name} restored to Active as Renewed.');
      widget.onDataChanged();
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
        final now = DateTime.now();
        final total = data.all.length;
        final counts = <NameCardState, int>{
          for (final state in NameCardState.values) state: data.count(state, now),
        };
        final distribution = <(NameCardState, int)>[
          for (final state in NameCardState.values) (state, counts[state]!),
        ];
        final active = counts[NameCardState.newCard]! +
            counts[NameCardState.renewed]!;
        final nonActive = total - active;
        final expired = counts[NameCardState.expired]!;
        final recovery = counts[NameCardState.recovery]!;
        final deleted = counts[NameCardState.deleted]!;
        final openExceptions = expired + recovery;
        final weekAgo = now.subtract(const Duration(days: 7));
        final createdThisWeek = data.all.where(
          (card) => card.createdAt != null && card.createdAt!.isAfter(weekAgo),
        ).length;
        final renewedThisWeek = data.all.where(
          (card) =>
              card.lastRenewedAt != null &&
              card.lastRenewedAt!.isAfter(weekAgo),
        ).length;

        final recoveryCards = data.all
            .where((card) => card.stateAt(now) == NameCardState.recovery)
            .toList()
          ..sort((a, b) =>
              (b.deletedAt ?? DateTime(0)).compareTo(a.deletedAt ?? DateTime(0)));
        final deletedCards = data.all
            .where((card) => card.stateAt(now) == NameCardState.deleted)
            .toList()
          ..sort((a, b) =>
              (_auditEventDate(b) ?? DateTime(0))
                  .compareTo(_auditEventDate(a) ?? DateTime(0)));

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: MediaQuery.sizeOf(context).width < 620 ? 16 : 24,
            vertical: 16,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1152),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _OverviewHeading(
                    onCreate: _quickCreate,
                    onRefresh: _reload,
                  ),
                  const SizedBox(height: UdsSpacing.lg),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = widget.isDesktopLayout
                          ? 6
                          : constraints.maxWidth >= 620
                              ? 3
                              : 2;
                      final cellWidth =
                          (constraints.maxWidth - UdsSpacing.md * (columns - 1)) /
                              columns;
                      final cellHeight = widget.isDesktopLayout
                          ? 104.0
                          : constraints.maxWidth >= 620
                              ? 112.0
                              : 108.0;
                      return GridView.count(
                        crossAxisCount: columns,
                        crossAxisSpacing: UdsSpacing.md,
                        mainAxisSpacing: UdsSpacing.md,
                        childAspectRatio: cellWidth / cellHeight,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          for (final item in distribution)
                            _MetricCard(
                              label: item.$1.label,
                              value: item.$2,
                              helper: _cohortLabel(item.$1),
                              icon: _stateIcon(item.$1),
                              color: _stateColor(context, item.$1),
                              selected: _focusedState == item.$1,
                              onTap: () => _toggleFocus(item.$1),
                            ),
                          _MetricCard(
                            label: 'TOTAL',
                            value: total,
                            helper: 'Across all statuses',
                            icon: Icons.layers_outlined,
                            color: _primaryColor(context),
                            selected: _focusedState == null,
                            onTap: () => setState(() => _focusedState = null),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: UdsSpacing.lg),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final composition = _CompositionPanel(
                        distribution: distribution,
                        total: total,
                        focusedState: _focusedState,
                        onFocus: _toggleFocus,
                        active: active,
                        nonActive: nonActive,
                        openExceptions: openExceptions,
                        deleted: deleted,
                        createdThisWeek: createdThisWeek,
                        renewedThisWeek: renewedThisWeek,
                      );
                      final queues = Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _RecoveryQueue(
                            cards: recoveryCards,
                            onInspect: (card) =>
                                _inspect(card, canRestore: true),
                            restoringIds: _restoringIds,
                            onRestore: _restore,
                          ),
                          const SizedBox(height: UdsSpacing.md),
                          _DeletedRecords(
                            cards: deletedCards,
                            onInspect: (card) =>
                                _inspect(card, canRestore: false),
                          ),
                        ],
                      );

                      if (!widget.isDesktopLayout) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            composition,
                            const SizedBox(height: UdsSpacing.md),
                            queues,
                          ],
                        );
                      }

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 7, child: composition),
                          const SizedBox(width: UdsSpacing.md),
                          Expanded(flex: 5, child: queues),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OverviewHeading extends StatelessWidget {
  const _OverviewHeading({
    required this.onCreate,
    required this.onRefresh,
  });

  final VoidCallback onCreate;
  final VoidCallback onRefresh;

  static const _weekdays = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
  ];
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final date = '${_weekdays[now.weekday - 1]}, '
        '${now.day.toString().padLeft(2, '0')} '
        '${_months[now.month - 1]} ${now.year}';

    return LayoutBuilder(
      builder: (context, constraints) {
        final intro = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Good to see you.',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: UdsSpacing.xs),
            Text(
              'A clear operational view of your UTOPIA community.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: UdsSpacing.sm),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: UdsSpacing.xs),
                Text(
                  date,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ],
        );

        final actions = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Refresh overview',
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh),
            ),
            const SizedBox(width: UdsSpacing.xs),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Create name card'),
            ),
          ],
        );

        if (constraints.maxWidth < 650) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              intro,
              const SizedBox(height: UdsSpacing.md),
              actions,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: intro),
            actions,
          ],
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.helper,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int value;
  final String helper;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(UdsRadius.md),
        child: Ink(
          padding: const EdgeInsets.all(UdsSpacing.sm),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border.all(
              color: selected ? color : theme.dividerColor,
              width: selected ? 1.7 : 1,
            ),
            borderRadius: BorderRadius.circular(UdsRadius.md),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(UdsRadius.sm),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: UdsSpacing.sm),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value.toString(),
                      maxLines: 1,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: 24,
                        height: 1.05,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        letterSpacing: 0.55,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      helper,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 9,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompositionPanel extends StatelessWidget {
  const _CompositionPanel({
    required this.distribution,
    required this.total,
    required this.focusedState,
    required this.onFocus,
    required this.active,
    required this.nonActive,
    required this.openExceptions,
    required this.deleted,
    required this.createdThisWeek,
    required this.renewedThisWeek,
  });

  final List<(NameCardState, int)> distribution;
  final int total;
  final NameCardState? focusedState;
  final ValueChanged<NameCardState> onFocus;
  final int active;
  final int nonActive;
  final int openExceptions;
  final int deleted;
  final int createdThisWeek;
  final int renewedThisWeek;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeShare = total == 0 ? 0.0 : active / total * 100;
    final nonActiveShare = total == 0 ? 0.0 : nonActive / total * 100;

    return WorkspaceSection(
      title: 'Composition & Velocity',
      subtitle: 'Proportion, operational health, and activity over the last 7 days.',
      trailing: focusedState == null
          ? null
          : TextButton(
              onPressed: () => onFocus(focusedState!),
              child: const Text('Reset focus'),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Status share',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                'SHARE OF TOTAL',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: UdsSpacing.md),
          _StackedProportionBar(
            distribution: distribution,
            total: total,
            focusedState: focusedState,
            onFocus: onFocus,
          ),
          const SizedBox(height: UdsSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = (constraints.maxWidth - UdsSpacing.sm) / 2;
              return Wrap(
                spacing: UdsSpacing.sm,
                runSpacing: UdsSpacing.sm,
                children: [
                  for (final item in distribution)
                    SizedBox(
                      width: itemWidth,
                      child: _ProportionLegendItem(
                        state: item.$1,
                        count: item.$2,
                        total: total,
                        selected: focusedState == item.$1,
                        onTap: () => onFocus(item.$1),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: UdsSpacing.lg),
          Divider(height: 1, color: theme.dividerColor),
          const SizedBox(height: UdsSpacing.md),
          Text(
            'Operational health',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: UdsSpacing.sm),
          LayoutBuilder(
            builder: (context, constraints) {
              final stacked = constraints.maxWidth < 480;
              final activeTile = _AnalysisTile(
                title: 'Active vs. Non-active',
                primaryValue: '$active : $nonActive',
                primaryLabel: 'Active : Non-active',
                detail: '${activeShare.toStringAsFixed(1)}% active · '
                    '${nonActiveShare.toStringAsFixed(1)}% non-active',
                color: _primaryColor(context),
              );
              final pressureTile = _AnalysisTile(
                title: 'Exception & Exit Pressure',
                primaryValue: '$openExceptions / $deleted',
                primaryLabel: 'Open exceptions / terminal exits',
                detail: 'Expired + Recovery / Deleted records',
                color: _stateColor(context, NameCardState.expired),
              );

              if (stacked) {
                return Column(
                  children: [
                    activeTile,
                    const SizedBox(height: UdsSpacing.sm),
                    pressureTile,
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: activeTile),
                  const SizedBox(width: UdsSpacing.sm),
                  Expanded(child: pressureTile),
                ],
              );
            },
          ),
          const SizedBox(height: UdsSpacing.md),
          Row(
            children: [
              Expanded(
                child: _VelocityTile(
                  label: 'Created',
                  value: createdThisWeek,
                  helper: 'Last 7 days',
                  icon: Icons.add_circle_outline,
                ),
              ),
              const SizedBox(width: UdsSpacing.sm),
              Expanded(
                child: _VelocityTile(
                  label: 'Renewed',
                  value: renewedThisWeek,
                  helper: 'Last 7 days',
                  icon: Icons.autorenew_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: UdsSpacing.md),
          Container(
            padding: const EdgeInsets.all(UdsSpacing.md),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.45,
              ),
              borderRadius: BorderRadius.circular(UdsRadius.sm),
            ),
            child: Text(
              'Expired cards remain eligible for renewal during their 7-day grace '
              'window. Recovery closes at the earlier of its archive or expiry deadline.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StackedProportionBar extends StatelessWidget {
  const _StackedProportionBar({
    required this.distribution,
    required this.total,
    required this.focusedState,
    required this.onFocus,
  });

  final List<(NameCardState, int)> distribution;
  final int total;
  final NameCardState? focusedState;
  final ValueChanged<NameCardState> onFocus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visible = distribution.where((item) => item.$2 > 0).toList();

    if (total == 0) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(UdsRadius.pill),
        child: Container(
          height: 16,
          color: theme.colorScheme.surfaceContainerHighest,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(UdsRadius.pill),
      child: SizedBox(
        height: 16,
        child: Row(
          children: [
            for (final item in visible)
              Expanded(
                flex: item.$2,
                child: Material(
                  color: _stateColor(context, item.$1).withValues(
                    alpha: focusedState == null || focusedState == item.$1
                        ? 1
                        : 0.28,
                  ),
                  child: InkWell(
                    onTap: () => onFocus(item.$1),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProportionLegendItem extends StatelessWidget {
  const _ProportionLegendItem({
    required this.state,
    required this.count,
    required this.total,
    required this.selected,
    required this.onTap,
  });

  final NameCardState state;
  final int count;
  final int total;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _stateColor(context, state);
    final share = total == 0 ? 0.0 : count / total * 100;

    return Material(
      color: selected
          ? color.withValues(alpha: 0.08)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(UdsRadius.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(UdsRadius.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: UdsSpacing.xs,
            vertical: UdsSpacing.xs,
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: UdsSpacing.xs),
              Expanded(
                child: Text(
                  state.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${share.toStringAsFixed(1)}%',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnalysisTile extends StatelessWidget {
  const _AnalysisTile({
    required this.title,
    required this.primaryValue,
    required this.primaryLabel,
    required this.detail,
    required this.color,
  });

  final String title;
  final String primaryValue;
  final String primaryLabel;
  final String detail;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(UdsSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.dividerColor),
        borderRadius: BorderRadius.circular(UdsRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: UdsSpacing.sm),
          Text(
            primaryValue,
            style: theme.textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            primaryLabel,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: UdsSpacing.xs),
          Text(
            detail,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _VelocityTile extends StatelessWidget {
  const _VelocityTile({
    required this.label,
    required this.value,
    required this.helper,
    required this.icon,
  });

  final String label;
  final int value;
  final String helper;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(UdsSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.dividerColor),
        borderRadius: BorderRadius.circular(UdsRadius.md),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: UdsSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  helper,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            value.toString(),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecoveryQueue extends StatelessWidget {
  const _RecoveryQueue({
    required this.cards,
    required this.onInspect,
    required this.onRestore,
    required this.restoringIds,
  });

  final List<NameCard> cards;
  final ValueChanged<NameCard> onInspect;
  final ValueChanged<NameCard> onRestore;
  final Set<String> restoringIds;

  @override
  Widget build(BuildContext context) {
    return WorkspaceSection(
      title: 'Recovery Queue',
      subtitle: '${cards.length} records eligible for restoration.',
      trailing: _CountPill(
        label: cards.length.toString(),
        color: _stateColor(context, NameCardState.recovery),
      ),
      child: cards.isEmpty
          ? const _EmptyQueue(
              icon: Icons.check_circle_outline,
              message: 'No records are waiting for recovery.',
            )
          : SizedBox(
              height: math.min(260.0, cards.length * 86.0 + 4).toDouble(),
              child: ListView.separated(
                primary: false,
                physics: const ClampingScrollPhysics(),
                itemCount: cards.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1),
                itemBuilder: (context, index) {
                  final card = cards[index];
                  return _RecoveryQueueItem(
                    card: card,
                    restoring: restoringIds.contains(card.uuid),
                    onInspect: () => onInspect(card),
                    onRestore: () => onRestore(card),
                  );
                },
              ),
            ),
    );
  }
}

class _RecoveryQueueItem extends StatelessWidget {
  const _RecoveryQueueItem({
    required this.card,
    required this.restoring,
    required this.onInspect,
    required this.onRestore,
  });

  final NameCard card;
  final bool restoring;
  final VoidCallback onInspect;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final deadline = _recoveryDeadline(card);
    final remaining = deadline == null
        ? 'Deadline unavailable'
        : '${_daysRemaining(deadline)}d left';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: UdsSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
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
                    const SizedBox(height: 2),
                    Text(
                      card.programId,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: UdsSpacing.sm),
              Text(
                remaining,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: _stateColor(context, NameCardState.recovery),
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: UdsSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: onInspect,
                child: const Text('Inspect'),
              ),
              const SizedBox(width: UdsSpacing.xs),
              FilledButton.tonal(
                onPressed: restoring ? null : onRestore,
                child: Text(restoring ? 'Restoring...' : 'Restore'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DeletedRecords extends StatelessWidget {
  const _DeletedRecords({
    required this.cards,
    required this.onInspect,
  });

  final List<NameCard> cards;
  final ValueChanged<NameCard> onInspect;

  @override
  Widget build(BuildContext context) {
    final rose = _stateColor(context, NameCardState.deleted);

    return WorkspaceSection(
      title: 'Deleted Records',
      subtitle: 'Read-only audit · retained records.',
      trailing: _CountPill(
        label: 'READ-ONLY',
        color: rose,
      ),
      child: cards.isEmpty
          ? const _EmptyQueue(
              icon: Icons.inventory_2_outlined,
              message: 'No terminal records to review.',
            )
          : SizedBox(
              height: math.min(230.0, cards.length * 68.0 + 4).toDouble(),
              child: ListView.separated(
                primary: false,
                physics: const ClampingScrollPhysics(),
                itemCount: cards.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1),
                itemBuilder: (context, index) {
                  final card = cards[index];
                  return _DeletedAuditItem(
                    card: card,
                    onInspect: () => onInspect(card),
                  );
                },
              ),
            ),
    );
  }
}

class _DeletedAuditItem extends StatelessWidget {
  const _DeletedAuditItem({
    required this.card,
    required this.onInspect,
  });

  final NameCard card;
  final VoidCallback onInspect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final eventDate = _auditEventDate(card);
    final eventLabel = card.deletedAt == null ? 'Terminal since' : 'Archived';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: UdsSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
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
                const SizedBox(height: 2),
                Text(
                  '$eventLabel · ${_formatDate(eventDate)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  'Retained in audit',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: _stateColor(context, NameCardState.deleted),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onInspect,
            child: const Text('Inspect'),
          ),
        ],
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: UdsSpacing.sm,
        vertical: UdsSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(UdsRadius.pill),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.35,
        ),
      ),
    );
  }
}

class _EmptyQueue extends StatelessWidget {
  const _EmptyQueue({
    required this.icon,
    required this.message,
  });

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: UdsSpacing.lg),
      child: Row(
        children: [
          Icon(
            icon,
            size: 22,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: UdsSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordDetailDialog extends StatefulWidget {
  const _RecordDetailDialog({
    required this.card,
    required this.canRestore,
    required this.onRestore,
  });

  final NameCard card;
  final bool canRestore;
  final Future<void> Function() onRestore;

  @override
  State<_RecordDetailDialog> createState() => _RecordDetailDialogState();
}

class _RecordDetailDialogState extends State<_RecordDetailDialog> {
  bool _restoring = false;

  Future<void> _restore() async {
    setState(() => _restoring = true);
    try {
      await widget.onRestore();
    } catch (error) {
      if (!mounted) return;
      setState(() => _restoring = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(readableError(error))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = widget.card;
    final status = card.stateAt();
    final statusColor = _stateColor(context, status);
    final eventLabel = card.deletedAt == null ? 'Terminal since' : 'Archived';

    return Dialog(
      insetPadding: const EdgeInsets.all(UdsSpacing.md),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 760),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                UdsSpacing.lg,
                UdsSpacing.md,
                UdsSpacing.md,
                UdsSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          card.name,
                          style: theme.textTheme.titleLarge?.copyWith(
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
                  _CountPill(label: status.label, color: statusColor),
                  const SizedBox(width: UdsSpacing.xs),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(false),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: theme.dividerColor),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(UdsSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _DetailRow(label: 'Created', value: _formatDate(card.createdAt)),
                    _DetailRow(label: eventLabel, value: _formatDate(_auditEventDate(card))),
                    _DetailRow(label: 'Expires', value: _formatDate(card.expiresAt)),
                    _DetailRow(
                      label: 'Last renewed',
                      value: _formatDate(card.lastRenewedAt),
                    ),
                    _DetailRow(
                      label: 'Renewal count',
                      value: card.renewalCount.toString(),
                    ),
                    _DetailRow(
                      label: 'Retention',
                      value: widget.canRestore
                          ? 'Recovery window active'
                          : 'Retained in read-only audit',
                    ),
                    const SizedBox(height: UdsSpacing.md),
                    Divider(height: 1, color: theme.dividerColor),
                    const SizedBox(height: UdsSpacing.md),
                    Text(
                      'Member details',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    _DetailRow(label: 'Address', value: card.address ?? 'Not provided'),
                    _DetailRow(label: 'Date of birth', value: _formatDate(card.dateOfBirth)),
                    _DetailRow(label: 'Gender', value: card.gender),
                    _DetailRow(
                      label: 'Height',
                      value: card.heightCm == null ? 'Not provided' : '${card.heightCm} cm',
                    ),
                    _DetailRow(
                      label: 'Weight',
                      value: card.weightKg == null
                          ? 'Not provided'
                          : '${card.weightKg!.toStringAsFixed(1)} kg',
                    ),
                    _DetailRow(label: 'Race', value: card.race),
                    _DetailRow(label: 'Quote', value: card.quote),
                  ],
                ),
              ),
            ),
            Divider(height: 1, color: theme.dividerColor),
            Padding(
              padding: const EdgeInsets.all(UdsSpacing.md),
              child: Row(
                children: [
                  if (widget.canRestore)
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _restoring ? null : _restore,
                        icon: _restoring
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.restore_rounded),
                        label: Text(
                          _restoring ? 'Restoring...' : 'Restore to Active',
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: Text(
                        'Read-only audit record',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  const SizedBox(width: UdsSpacing.sm),
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: UdsSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'Not provided' : value,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({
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
              'Could not load the overview',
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

String _cohortLabel(NameCardState state) => switch (state) {
  NameCardState.newCard => 'New members',
  NameCardState.renewed => 'Renewed members',
  NameCardState.expired => 'Renewal window',
  NameCardState.recovery => 'Awaiting restore',
  NameCardState.deleted => 'Audit records',
};

Color _primaryColor(BuildContext context) =>
    Theme.of(context).colorScheme.primary;

Color _stateColor(BuildContext context, NameCardState state) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return switch (state) {
    NameCardState.newCard =>
      dark ? const Color(0xFF2DD4BF) : const Color(0xFF0F5C5E),
    NameCardState.renewed =>
      dark ? const Color(0xFF34D399) : const Color(0xFF059669),
    NameCardState.expired =>
      dark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
    NameCardState.recovery =>
      dark ? const Color(0xFFA78BFA) : const Color(0xFF7C3AED),
    NameCardState.deleted =>
      dark ? const Color(0xFFFB7185) : const Color(0xFFE11D48),
  };
}

IconData _stateIcon(NameCardState state) => switch (state) {
  NameCardState.newCard => Icons.fiber_new_outlined,
  NameCardState.renewed => Icons.autorenew_rounded,
  NameCardState.expired => Icons.schedule_rounded,
  NameCardState.recovery => Icons.settings_backup_restore_rounded,
  NameCardState.deleted => Icons.delete_outline_rounded,
};

DateTime? _recoveryDeadline(NameCard card) {
  final deadlines = <DateTime>[];
  if (card.deletedAt != null) {
    deadlines.add(card.deletedAt!.add(const Duration(days: 7)));
  }
  if (card.expiresAt != null) {
    deadlines.add(card.expiresAt!.add(const Duration(days: 7)));
  }
  if (deadlines.isEmpty) return null;
  deadlines.sort();
  return deadlines.first;
}

int _daysRemaining(DateTime deadline) {
  final remaining = deadline.difference(DateTime.now());
  if (remaining.isNegative) return 0;
  return math.max(1, (remaining.inHours + 23) ~/ 24).toInt();
}

DateTime? _auditEventDate(NameCard card) {
  if (card.deletedAt != null) return card.deletedAt;
  return card.expiresAt?.add(const Duration(days: 7));
}

String _formatDate(DateTime? value) {
  if (value == null) return 'Not available';
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final date = value.toLocal();
  return '${weekdays[date.weekday - 1]}, '
      '${date.day.toString().padLeft(2, '0')} '
      '${months[date.month - 1]} ${date.year}';
}
