import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

import '../../data/models/name_card.dart';
import '../../data/repositories/name_card_repository.dart';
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

class _OverviewPageState extends State<OverviewPage> {
  late Future<List<NameCard>> _cardsFuture;

  @override
  void initState() {
    super.initState();
    _cardsFuture = widget.repository.list();
  }

  void _reload() {
    setState(() {
      _cardsFuture = widget.repository.list();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<NameCard>>(
      future: _cardsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return _OverviewError(
            error: snapshot.error!,
            onRetry: _reload,
          );
        }

        final cards = snapshot.data ?? const <NameCard>[];
        final expired = cards
            .where((card) => card.stateAt() == NameCardState.expired)
            .toList(growable: false);
        final active = cards
            .where((card) => card.stateAt() != NameCardState.expired)
            .toList(growable: false);
        final renewed = cards.where((card) => card.renewalCount > 0).length;

        return LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 980;
            final narrow = constraints.maxWidth < 600;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(UdsSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                  GridView.count(
                    crossAxisCount: narrow ? 1 : 3,
                    crossAxisSpacing: UdsSpacing.md,
                    mainAxisSpacing: UdsSpacing.md,
                    childAspectRatio: narrow ? 4.2 : 1.9,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      MetricCard(
                        label: 'Total name cards',
                        value: cards.length.toString(),
                        icon: Icons.badge_outlined,
                        helper: 'Visible records',
                      ),
                      MetricCard(
                        label: 'Renewed',
                        value: renewed.toString(),
                        icon: Icons.autorenew_rounded,
                        helper: 'Renewal history',
                      ),
                      MetricCard(
                        label: 'Needs attention',
                        value: expired.length.toString(),
                        icon: Icons.schedule_rounded,
                        helper: 'Expired cards',
                      ),
                    ],
                  ),
                  const SizedBox(height: UdsSpacing.lg),
                  if (compact) ...[
                    _MemberList(
                      cards: active,
                      onSelect: widget.onOpenCard,
                      onRefresh: _reload,
                      onCreate: widget.onCreate,
                    ),
                    const SizedBox(height: UdsSpacing.lg),
                    _ExpiredList(
                      cards: expired,
                      onSelect: widget.onOpenCard,
                    ),
                  ] else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: _MemberList(
                            cards: active,
                            onSelect: widget.onOpenCard,
                            onRefresh: _reload,
                            onCreate: widget.onCreate,
                          ),
                        ),
                        const SizedBox(width: UdsSpacing.lg),
                        Expanded(
                          flex: 2,
                          child: _ExpiredList(
                            cards: expired,
                            onSelect: widget.onOpenCard,
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: UdsSpacing.md),
                  Text(
                    'Archived / soft-deleted cards are not returned by the current list API.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            );
          },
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
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 560;

        if (narrow) {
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
          crossAxisAlignment: CrossAxisAlignment.center,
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
    required this.onSelect,
    required this.onRefresh,
    required this.onCreate,
  });

  final List<NameCard> cards;
  final ValueChanged<String> onSelect;
  final VoidCallback onRefresh;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return WorkspaceSection(
      title: 'Member list',
      subtitle: '${cards.length} visible name cards',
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
          : ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 430),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: cards.length,
                separatorBuilder: (_, __) =>
                    Divider(height: 1, color: Theme.of(context).dividerColor),
                itemBuilder: (context, index) => NameCardListTile(
                  card: cards[index],
                  onTap: () => onSelect(cards[index].programId),
                ),
              ),
            ),
    );
  }
}

class _ExpiredList extends StatelessWidget {
  const _ExpiredList({
    required this.cards,
    required this.onSelect,
  });

  final List<NameCard> cards;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return WorkspaceSection(
      title: 'Expired cards',
      subtitle: 'Cards requiring renewal',
      padding: EdgeInsets.zero,
      child: cards.isEmpty
          ? const SizedBox(
              height: 170,
              child: Center(
                child: Text('No expired cards. You are all up to date.'),
              ),
            )
          : ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 430),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: cards.length,
                separatorBuilder: (_, __) =>
                    Divider(height: 1, color: Theme.of(context).dividerColor),
                itemBuilder: (context, index) {
                  final card = cards[index];
                  return ListTile(
                    onTap: () => onSelect(card.programId),
                    title: Text(card.name),
                    subtitle: Text(card.programId),
                    trailing: const Icon(Icons.chevron_right),
                  );
                },
              ),
            ),
    );
  }
}

class _OverviewError extends StatelessWidget {
  const _OverviewError({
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
            Text(
              error.toString(),
              textAlign: TextAlign.center,
            ),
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
