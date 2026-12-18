import 'dart:async';

import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

import '../../data/models/name_card.dart';
import '../../data/repositories/name_card_repository.dart';
import '../widgets/workspace_section.dart';

class OverviewPage extends StatefulWidget {
  const OverviewPage({
    super.key,
    required this.repository,
    required this.onCreate,
  });

  final NameCardRepository repository;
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
  DateTime _now = DateTime.now();
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _future = _load();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  Future<_OverviewData> _load() async {
    final values = await Future.wait([
      widget.repository.list(),
      widget.repository.listArchive(),
    ]);
    return _OverviewData(values[0], values[1]);
  }

  void _reload() => setState(() => _future = _load());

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
        final total = data.all.length;
        final recovery = data.count(NameCardState.recovery);
        final deleted = data.count(NameCardState.deleted);
        final distribution = <(NameCardState, int)>[
          (NameCardState.newCard, data.count(NameCardState.newCard)),
          (NameCardState.renewed, data.count(NameCardState.renewed)),
          (NameCardState.expired, data.count(NameCardState.expired)),
          (NameCardState.recovery, recovery),
          (NameCardState.deleted, deleted),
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
                  final columns = constraints.maxWidth >= 620
                      ? 3
                      : constraints.maxWidth >= 380
                          ? 2
                          : 1;
                  return GridView.count(
                    crossAxisCount: columns,
                    crossAxisSpacing: UdsSpacing.md,
                    mainAxisSpacing: UdsSpacing.md,
                    childAspectRatio: 1.85,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      for (final item in distribution)
                        _StatusMetric(
                          state: item.$1,
                          count: item.$2,
                          color: _stateColor(context, item.$1),
                          icon: _stateIcon(item.$1),
                        ),
                      _DateTimeMetric(now: _now),
                    ],
                  );
                },
              ),
              const SizedBox(height: UdsSpacing.lg),
              LayoutBuilder(
                builder: (context, constraints) {
                  final chart = _LifecycleChart(
                    distribution: distribution,
                    total: total,
                  );
                  final archive = _ArchiveSummary(
                    recovery: recovery,
                    deleted: deleted,
                  );

                  if (constraints.maxWidth < 900) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        chart,
                        const SizedBox(height: UdsSpacing.lg),
                        archive,
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: chart),
                      const SizedBox(width: UdsSpacing.lg),
                      SizedBox(width: 280, child: archive),
                    ],
                  );
                },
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

    return LayoutBuilder(
      builder: (context, constraints) {
        final text = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: UdsSpacing.xs),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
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

class _StatusMetric extends StatelessWidget {
  const _StatusMetric({
    required this.state,
    required this.count,
    required this.color,
    required this.icon,
  });

  final NameCardState state;
  final int count;
  final Color color;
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
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(UdsRadius.sm),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: UdsSpacing.md),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _RollingText(
                  value: count.toString(),
                  style: theme.textTheme.headlineSmall!.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  state.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class _DateTimeMetric extends StatelessWidget {
  const _DateTimeMetric({required this.now});

  final DateTime now;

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
    final date = '${_weekdays[now.weekday - 1]}, '
        '${now.day.toString().padLeft(2, '0')} '
        '${_months[now.month - 1]} ${now.year}';
    final time = '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}';

    return Container(
      padding: const EdgeInsets.all(UdsSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.dividerColor),
        borderRadius: BorderRadius.circular(UdsRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 17,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: UdsSpacing.sm),
              Expanded(
                child: _RollingText(
                  value: date,
                  style: theme.textTheme.labelMedium!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                  duration: const Duration(milliseconds: 1700),
                ),
              ),
            ],
          ),
          const SizedBox(height: UdsSpacing.md),
          _RollingText(
            value: time,
            style: theme.textTheme.headlineSmall!.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
            duration: const Duration(milliseconds: 650),
          ),
        ],
      ),
    );
  }
}

class _RollingText extends StatelessWidget {
  const _RollingText({
    required this.value,
    required this.style,
    this.duration = const Duration(milliseconds: 1800),
  });

  final String value;
  final TextStyle style;
  final Duration duration;

  Widget _character(String character, int index) {
    final digit = int.tryParse(character);
    if (digit == null) return Text(character, style: style);

    return _RollingDigit(
      key: ValueKey('rolling-digit-$index-${value.length}'),
      digit: digit,
      style: style,
      duration: duration,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (var index = 0; index < value.length; index++)
          _character(value[index], index),
      ],
    );
  }
}

class _RollingDigit extends StatelessWidget {
  const _RollingDigit({
    super.key,
    required this.digit,
    required this.style,
    required this.duration,
  });

  final int digit;
  final TextStyle style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final fontSize = style.fontSize ?? 18;
    final digitHeight = fontSize * 1.28;
    final digitWidth = fontSize * 0.68;

    return SizedBox(
      width: digitWidth,
      height: digitHeight,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: digit.toDouble()),
        duration: duration,
        curve: Curves.easeInOutCubic,
        builder: (context, position, child) {
          return ClipRect(
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: -position * digitHeight,
                  child: child!,
                ),
              ],
            ),
          );
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var value = 0; value <= 9; value++)
              SizedBox(
                width: digitWidth,
                height: digitHeight,
                child: Center(
                  child: Text(value.toString(), style: style),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LifecycleChart extends StatelessWidget {
  const _LifecycleChart({
    required this.distribution,
    required this.total,
  });

  final List<(NameCardState, int)> distribution;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return WorkspaceSection(
      title: 'Lifecycle distribution',
      subtitle: 'How every card is currently distributed across its lifecycle.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _RollingText(
                value: total.toString(),
                style: theme.textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: UdsSpacing.sm),
              Text(
                'total cards',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Text(
                'LIVE COUNTS',
                style: theme.textTheme.labelSmall?.copyWith(
                  letterSpacing: 1,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: UdsSpacing.lg),
          for (final item in distribution)
            Padding(
              padding: const EdgeInsets.only(bottom: UdsSpacing.md),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _stateColor(context, item.$1).withValues(alpha: 0.5),
                      ),
                      borderRadius: BorderRadius.circular(UdsRadius.sm),
                      color: _stateColor(context, item.$1).withValues(alpha: 0.08),
                    ),
                    child: Icon(
                      _stateIcon(item.$1),
                      size: 17,
                      color: _stateColor(context, item.$1),
                    ),
                  ),
                  const SizedBox(width: UdsSpacing.sm),
                  SizedBox(
                    width: 94,
                    child: Text(
                      item.$1.label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(UdsRadius.pill),
                      child: LinearProgressIndicator(
                        value: total == 0 ? 0 : item.$2 / total,
                        minHeight: 9,
                        backgroundColor: theme.colorScheme.surfaceContainerHighest,
                        color: _stateColor(context, item.$1),
                      ),
                    ),
                  ),
                  const SizedBox(width: UdsSpacing.md),
                  SizedBox(
                    width: 26,
                    child: _RollingText(
                      value: item.$2.toString(),
                      style: theme.textTheme.bodySmall!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ArchiveSummary extends StatelessWidget {
  const _ArchiveSummary({
    required this.recovery,
    required this.deleted,
  });

  final int recovery;
  final int deleted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return WorkspaceSection(
      title: 'Archive summary',
      subtitle: 'Records kept outside the active member list.',
      child: Column(
        children: [
          _ArchiveCount(
            label: 'Recovery',
            count: recovery,
            icon: Icons.settings_backup_restore_rounded,
            color: const Color(0xFF9877B6),
          ),
          const SizedBox(height: UdsSpacing.md),
          Divider(height: 1, color: theme.dividerColor),
          const SizedBox(height: UdsSpacing.md),
          _ArchiveCount(
            label: 'Deleted',
            count: deleted,
            icon: Icons.delete_outline_rounded,
            color: theme.colorScheme.error,
          ),
        ],
      ),
    );
  }
}

class _ArchiveCount extends StatelessWidget {
  const _ArchiveCount({
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
  });

  final String label;
  final int count;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(UdsRadius.sm),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: UdsSpacing.md),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        _RollingText(
          value: count.toString(),
          style: theme.textTheme.titleMedium!.copyWith(
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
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
            Text(error.toString(), textAlign: TextAlign.center),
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
