import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

import '../../data/models/name_card.dart';
import '../../data/repositories/name_card_repository.dart';
import '../widgets/edit_name_card_dialog.dart';
import '../widgets/name_card_list_tile.dart';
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
  const _OverviewData({required this.active, required this.archive});

  final List<NameCard> active;
  final List<NameCard> archive;
}

class _OverviewPageState extends State<OverviewPage> {
  late Future<_OverviewData> _overviewFuture;

  @override
  void initState() {
    super.initState();
    _overviewFuture = _load();
  }

  Future<_OverviewData> _load() async {
    final results = await Future.wait([
      widget.repository.list(),
      widget.repository.listArchive(),
    ]);
    return _OverviewData(active: results[0], archive: results[1]);
  }

  void _reload() {
    setState(() => _overviewFuture = _load());
  }

  Future<void> _editCard(NameCard card) async {
    final updated = await showDialog<NameCard>(
      context: context,
      builder: (_) => EditNameCardDialog(
        card: card,
        repository: widget.repository,
      ),
    );

    if (updated != null && mounted) {
      _reload();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name card updated.')),
      );
    }
  }

  Future<void> _runAction(
    Future<NameCard> Function() action, {
    required String successMessage,
  }) async {
    try {
      await action();
      if (!mounted) return;
      _reload();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(successMessage)),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Action failed: $error')),
      );
    }
  }

  Future<void> _archiveCard(NameCard card) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Move to archive?'),
        content: Text(
          '${card.name} will be recoverable for 7 days after archiving.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Archive'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await _runAction(
      () => widget.repository.archive(card.programId),
      successMessage: 'Name card moved to archive.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_OverviewData>(
      future: _overviewFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return _OverviewError(error: snapshot.error!, onRetry: _reload);
        }

        final data = snapshot.data!;
        final active = data.active;
        final archive = data.archive;
        final expired = active
            .where((card) => card.stateAt() == NameCardState.expired)
            .length;
        final renewed = active
            .where((card) => card.renewalCount > 0)
            .length;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(UdsSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PageHeading(
                title: 'Good to see you.',
                subtitle:
                    'Here is what is happening with your UTOPIA community.',
                action: FilledButton.icon(
                  onPressed: widget.onCreate,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Create name card'),
                ),
              ),
              const SizedBox(height: UdsSpacing.lg),
              LayoutBuilder(
                builder: (context, constraints) {
                  final narrow = constraints.maxWidth < 600;
                  return GridView.count(
                    crossAxisCount: narrow ? 1 : 3,
                    crossAxisSpacing: UdsSpacing.md,
                    mainAxisSpacing: UdsSpacing.md,
                    childAspectRatio: narrow ? 5.0 : 1.9,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      MetricCard(
                        label: 'Active name cards',
                        value: active.length.toString(),
                        icon: Icons.badge_outlined,
                        helper: 'Current member list',
                      ),
                      MetricCard(
                        label: 'Renewed',
                        value: renewed.toString(),
                        icon: Icons.autorenew_rounded,
                        helper: 'Renewal history',
                      ),
                      MetricCard(
                        label: 'Expired',
                        value: expired.toString(),
                        icon: Icons.schedule_rounded,
                        helper: 'Renewal window is open',
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: UdsSpacing.lg),
              _MemberList(
                cards: active,
                repository: widget.repository,
                onSelect: widget.onOpenCard,
                onChange: _editCard,
                onRenew: (card) => _runAction(
                  () => widget.repository.renew(card.programId),
                  successMessage: 'Name card renewed for another 7 days.',
                ),
                onArchive: _archiveCard,
                onRefresh: _reload,
                onCreate: widget.onCreate,
              ),
              const SizedBox(height: UdsSpacing.lg),
              _ArchiveList(
                cards: archive,
                repository: widget.repository,
                onSelect: widget.onOpenCard,
                onRecover: (card) => _runAction(
                  () => widget.repository.recover(card.programId),
                  successMessage: 'Name card recovered.',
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

class _PageHeading extends StatelessWidget {
  const _PageHeading({
    required this.title,
    required this.subtitle,
    required this.action,
  });

  final String title;
  final String subtitle;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 560) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HeadingText(title: title, subtitle: subtitle),
              const SizedBox(height: UdsSpacing.md),
              action,
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: _HeadingText(title: title, subtitle: subtitle)),
            action,
          ],
        );
      },
    );
  }
}

class _HeadingText extends StatelessWidget {
  const _HeadingText({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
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
  }
}

class _MemberList extends StatelessWidget {
  const _MemberList({
    required this.cards,
    required this.repository,
    required this.onSelect,
    required this.onChange,
    required this.onRenew,
    required this.onArchive,
    required this.onRefresh,
    required this.onCreate,
  });

  final List<NameCard> cards;
  final NameCardRepository repository;
  final ValueChanged<String> onSelect;
  final ValueChanged<NameCard> onChange;
  final ValueChanged<NameCard> onRenew;
  final ValueChanged<NameCard> onArchive;
  final VoidCallback onRefresh;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return WorkspaceSection(
      title: 'Member list',
      subtitle: '${cards.length} active and expired cards',
      trailing: IconButton(
        tooltip: 'Refresh list',
        onPressed: onRefresh,
        icon: const Icon(Icons.refresh),
      ),
      padding: EdgeInsets.zero,
      child: cards.isEmpty
          ? SizedBox(
              height: 210,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.person_search_outlined, size: 32),
                  const SizedBox(height: UdsSpacing.sm),
                  const Text('No name cards yet.'),
                  const SizedBox(height: UdsSpacing.sm),
                  TextButton.icon(
                    onPressed: onCreate,
                    icon: const Icon(Icons.add),
                    label: const Text('Create the first card'),
                  ),
                ],
              ),
            )
          : ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cards.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, color: Theme.of(context).dividerColor),
              itemBuilder: (context, index) {
                final card = cards[index];
                return NameCardListTile(
                  card: card,
                  photoUrl: repository.photoUrl(card),
                  onTap: () => onSelect(card.programId),
                  trailing: _MemberActions(
                    card: card,
                    onChange: () => onChange(card),
                    onRenew: () => onRenew(card),
                    onArchive: () => onArchive(card),
                  ),
                );
              },
            ),
    );
  }
}

class _MemberActions extends StatelessWidget {
  const _MemberActions({
    required this.card,
    required this.onChange,
    required this.onRenew,
    required this.onArchive,
  });

  final NameCard card;
  final VoidCallback onChange;
  final VoidCallback onRenew;
  final VoidCallback onArchive;

  @override
  Widget build(BuildContext context) {
    final style = TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      minimumSize: const Size(0, 32),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );

    return Wrap(
      spacing: 2,
      runSpacing: 0,
      children: [
        if (card.canChange)
          TextButton.icon(
            style: style,
            onPressed: onChange,
            icon: const Icon(Icons.edit_outlined, size: 16),
            label: const Text('Change'),
          ),
        if (card.canRenewAt())
          TextButton.icon(
            style: style,
            onPressed: onRenew,
            icon: const Icon(Icons.autorenew_rounded, size: 16),
            label: const Text('Renew'),
          ),
        if (card.canArchive)
          TextButton.icon(
            style: style,
            onPressed: onArchive,
            icon: const Icon(Icons.archive_outlined, size: 16),
            label: const Text('Archive'),
          ),
      ],
    );
  }
}

class _ArchiveList extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return WorkspaceSection(
      title: 'Archive',
      subtitle: '${cards.length} archived or deleted cards',
      trailing: IconButton(
        tooltip: 'Refresh archive',
        onPressed: onRefresh,
        icon: const Icon(Icons.refresh),
      ),
      padding: EdgeInsets.zero,
      child: cards.isEmpty
          ? const SizedBox(
              height: 150,
              child: Center(child: Text('The archive is empty.')),
            )
          : ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cards.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, color: Theme.of(context).dividerColor),
              itemBuilder: (context, index) {
                final card = cards[index];
                return NameCardListTile(
                  card: card,
                  photoUrl: repository.photoUrl(card),
                  onTap: () => onSelect(card.programId),
                  trailing: card.canRecoverAt()
                      ? TextButton.icon(
                          onPressed: () => onRecover(card),
                          icon: const Icon(
                            Icons.settings_backup_restore,
                            size: 17,
                          ),
                          label: const Text('Recover'),
                        )
                      : const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: UdsSpacing.sm,
                          ),
                          child: Text('Unavailable'),
                        ),
                );
              },
            ),
    );
  }
}

class _OverviewError extends StatelessWidget {
  const _OverviewError({required this.error, required this.onRetry});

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
