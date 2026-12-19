// Builds workspace summaries from active and archived cards, including status distribution, activity metrics, and expiry or recovery reminders.
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

import '../../data/models/name_card.dart';
import '../../data/repositories/name_card_repository.dart';
import '../widgets/create_name_card_form.dart';
import '../widgets/workspace_section.dart';
import '../../../../shared/widgets/utopia_notification.dart';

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

  int count(NameCardState state) =>
      all.where((card) => card.stateAt() == state).length;
}

class _OverviewPageState extends State<OverviewPage> {
  late Future<_OverviewData> _future;
  NameCardState? _focusedState;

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

  Future<bool> _refreshData() async {
    try {
      final data = await _load();
      if (!mounted) return false;
      setState(() {
        _future = Future<_OverviewData>.value(data);
      });
      return true;
    } catch (error) {
      if (mounted) {
        UtopiaNotification.show(
          context,
          'Could not refresh overview: ${readableError(error)}',
          tone: UtopiaNotificationTone.error,
        );
      }
      return false;
    }
  }

  void _reload() {
    unawaited(_refreshData());
  }

  void _toggleFocus(NameCardState state) {
    setState(() {
      _focusedState = _focusedState == state ? null : state;
    });
  }

  void _showBanner(String message) {
    UtopiaNotification.show(context, message);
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

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_OverviewData>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError && !snapshot.hasData) {
          return _LoadError(error: snapshot.error!, onRetry: _reload);
        }

        final data = snapshot.data!;
        final now = DateTime.now();
        final total = data.all.length;
        final counts = <NameCardState, int>{
          for (final state in NameCardState.values) state: data.count(state),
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

        final reminderCards = data.all
            .where((card) {
              final state = card.stateAt();
              return state == NameCardState.expired ||
                  state == NameCardState.recovery ||
                  state == NameCardState.deleted;
            })
            .toList()
          ..sort((a, b) {
            int priority(NameCard card) => switch (card.stateAt()) {
              NameCardState.expired => 0,
              NameCardState.recovery => 1,
              NameCardState.deleted => 2,
              _ => 3,
            };

            final stateOrder = priority(a).compareTo(priority(b));
            if (stateOrder != 0) return stateOrder;
            return _reminderSortDate(a).compareTo(_reminderSortDate(b));
          });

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
                      final columns = constraints.maxWidth >= 620
                          ? 3
                          : constraints.maxWidth >= 380
                              ? 2
                              : 1;
                      final cellWidth =
                          (constraints.maxWidth - UdsSpacing.md * (columns - 1)) /
                              columns;
                      final cellHeight = constraints.maxWidth >= 620
                          ? 112.0
                          : constraints.maxWidth >= 380
                              ? 108.0
                              : 116.0;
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
                      final reminders = _ArchiveReminders(
                        cards: reminderCards,
                      );

                      if (!widget.isDesktopLayout) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            composition,
                            const SizedBox(height: UdsSpacing.md),
                            reminders,
                          ],
                        );
                      }

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 7, child: composition),
                          const SizedBox(width: UdsSpacing.md),
                          Expanded(flex: 5, child: reminders),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      textAlign: TextAlign.left,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        letterSpacing: 0.55,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: UdsSpacing.xs),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.11),
                      borderRadius: BorderRadius.circular(UdsRadius.sm),
                    ),
                    child: Icon(icon, size: 15, color: color),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    value.toString(),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontSize: 24,
                      height: 1,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    helper,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      height: 1.1,
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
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
          : IconButton(
              tooltip: 'Reset focus',
              onPressed: () => onFocus(focusedState!),
              icon: const Icon(Icons.filter_alt_off_outlined),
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

class _ArchiveReminders extends StatelessWidget {
  const _ArchiveReminders({required this.cards});

  final List<NameCard> cards;

  @override
  Widget build(BuildContext context) {
    return WorkspaceSection(
      title: 'Archive Reminders',
      subtitle: '${cards.length} cards with expiry or archive activity.',
      child: cards.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: UdsSpacing.lg),
              child: Row(
                children: [
                  Icon(
                    Icons.notifications_none_outlined,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: UdsSpacing.sm),
                  Expanded(
                    child: Text(
                      'No expiry or archive reminders.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ),
                ],
              ),
            )
          : SizedBox(
              height: math.min(360.0, cards.length * 76.0 + 4).toDouble(),
              child: ListView.separated(
                primary: false,
                physics: const ClampingScrollPhysics(),
                itemCount: cards.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) =>
                    _ArchiveReminderItem(card: cards[index]),
              ),
            ),
    );
  }
}

class _ArchiveReminderItem extends StatelessWidget {
  const _ArchiveReminderItem({required this.card});

  final NameCard card;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = card.stateAt();
    final color = _stateColor(context, state);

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
                  card.programId,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: UdsSpacing.xs),
                Text(
                  _archiveReminderText(card, state),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: UdsSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: UdsSpacing.sm,
              vertical: UdsSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(UdsRadius.sm),
            ),
            child: Text(
              state.label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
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
  NameCardState.newCard => 'Active Roster',
  NameCardState.renewed => 'Renewed Roster',
  NameCardState.expired => 'Renewal Window',
  NameCardState.recovery => 'Recovery Window',
  NameCardState.deleted => 'Archived Records',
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

DateTime _reminderSortDate(NameCard card) {
  final state = card.stateAt();
  if (state == NameCardState.expired && card.expiresAt != null) {
    return card.expiresAt!.add(const Duration(days: 7));
  }
  if (state == NameCardState.recovery) {
    return _recoveryDeadline(card) ?? DateTime(9999);
  }
  return _auditEventDate(card) ?? DateTime(0);
}

String _archiveReminderText(NameCard card, NameCardState state) {
  if (state == NameCardState.expired && card.expiresAt != null) {
    final deadline = card.expiresAt!.add(const Duration(days: 7));
    return 'Renewal window closes ${_formatDate(deadline)} · '
        '${_daysRemaining(deadline)}d left';
  }

  if (state == NameCardState.recovery) {
    final deadline = _recoveryDeadline(card);
    if (deadline == null) return 'Recovery deadline unavailable';
    return 'Recovery window closes ${_formatDate(deadline)} · '
        '${_daysRemaining(deadline)}d left';
  }

  final label = card.deletedAt == null ? 'Terminal since' : 'Archived';
  return '$label ${_formatDate(_auditEventDate(card))}';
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
