import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

import '../../data/models/name_card.dart';
import '../../data/repositories/name_card_repository.dart';
import '../widgets/name_card_list_tile.dart';
import '../widgets/name_card_preview.dart';
import '../widgets/workspace_section.dart';

class NameCardPage extends StatefulWidget {
  const NameCardPage({
    super.key,
    required this.repository,
    this.initialProgramId,
  });

  final NameCardRepository repository;
  final String? initialProgramId;

  @override
  State<NameCardPage> createState() => _NameCardPageState();
}

class _NameCardPageState extends State<NameCardPage> {
  final TextEditingController _searchController = TextEditingController();
  late Future<List<NameCard>> _cardsFuture;
  String? _selectedProgramId;
  Future<NameCard>? _detailFuture;

  @override
  void initState() {
    super.initState();
    _selectedProgramId = widget.initialProgramId;
    _cardsFuture = widget.repository.list();
    _searchController.addListener(() => setState(() {}));
    if (_selectedProgramId != null) {
      _detailFuture = widget.repository.getByProgramId(_selectedProgramId!);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _select(NameCard card) {
    setState(() {
      _selectedProgramId = card.programId;
      _detailFuture = widget.repository.getByProgramId(card.programId);
    });
  }

  void _reload() {
    setState(() {
      _cardsFuture = widget.repository.list();
      if (_selectedProgramId != null) {
        _detailFuture =
            widget.repository.getByProgramId(_selectedProgramId!);
      }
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
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(UdsSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_outlined, size: 36),
                  const SizedBox(height: UdsSpacing.md),
                  const Text('Could not retrieve name cards.'),
                  const SizedBox(height: UdsSpacing.md),
                  FilledButton.icon(
                    onPressed: _reload,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final allCards = snapshot.data ?? const <NameCard>[];
        final query = _searchController.text.trim().toLowerCase();
        final filtered = allCards.where((card) {
          return query.isEmpty ||
              card.name.toLowerCase().contains(query) ||
              card.programId.toLowerCase().contains(query);
        }).toList(growable: false);

        return LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 880;

            final listPanel = WorkspaceSection(
              title: 'Find a name card',
              subtitle: '${filtered.length} matching records',
              trailing: IconButton(
                tooltip: 'Refresh',
                onPressed: _reload,
                icon: const Icon(Icons.refresh),
              ),
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(UdsSpacing.md),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search by name or program ID',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                onPressed: _searchController.clear,
                                icon: const Icon(Icons.close),
                              ),
                      ),
                    ),
                  ),
                  Divider(height: 1, color: Theme.of(context).dividerColor),
                  if (filtered.isEmpty)
                    const SizedBox(
                      height: 180,
                      child: Center(child: Text('No matching name cards.')),
                    )
                  else
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: compact ? 260 : 560,
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => Divider(
                          height: 1,
                          color: Theme.of(context).dividerColor,
                        ),
                        itemBuilder: (context, index) {
                          final card = filtered[index];
                          return NameCardListTile(
                            card: card,
                            selected: card.programId == _selectedProgramId,
                            onTap: () => _select(card),
                          );
                        },
                      ),
                    ),
                ],
              ),
            );

            final detailPanel = _NameCardDetail(
              repository: widget.repository,
              programId: _selectedProgramId,
              future: _detailFuture,
              onMutated: _reload,
            );

            return SingleChildScrollView(
              padding: const EdgeInsets.all(UdsSpacing.xl),
              child: compact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        listPanel,
                        const SizedBox(height: UdsSpacing.lg),
                        detailPanel,
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: listPanel),
                        const SizedBox(width: UdsSpacing.lg),
                        Expanded(flex: 3, child: detailPanel),
                      ],
                    ),
            );
          },
        );
      },
    );
  }
}

class _NameCardDetail extends StatelessWidget {
  const _NameCardDetail({
    required this.repository,
    required this.programId,
    required this.future,
    required this.onMutated,
  });

  final NameCardRepository repository;
  final String? programId;
  final Future<NameCard>? future;
  final VoidCallback onMutated;

  @override
  Widget build(BuildContext context) {
    if (programId == null || future == null) {
      return const WorkspaceSection(
        title: 'Card preview',
        child: SizedBox(
          height: 320,
          child: Center(
            child: Text('Select a member to preview their name card.'),
          ),
        ),
      );
    }

    return FutureBuilder<NameCard>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const WorkspaceSection(
            title: 'Card preview',
            child: SizedBox(
              height: 320,
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return WorkspaceSection(
            title: 'Card preview',
            child: SizedBox(
              height: 260,
              child: Center(
                child: Text(
                  snapshot.error?.toString() ?? 'Name card not found.',
                ),
              ),
            ),
          );
        }

        final card = snapshot.data!;
        final birth = card.dateOfBirth;
        final birthLabel = birth == null
            ? 'Date unavailable'
            : '${birth.day.toString().padLeft(2, '0')}/'
                '${birth.month.toString().padLeft(2, '0')}/'
                '${birth.year}';

        return WorkspaceSection(
          title: card.name,
          subtitle: card.programId,
          trailing: _StateLabel(state: card.stateAt()),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: NameCardPreview(
                    name: card.name,
                    programId: card.programId,
                    dateOfBirth: birthLabel,
                    age: card.age,
                    gender: card.gender,
                    race: card.race,
                    address: card.address,
                    quote: card.quote,
                  ),
                ),
              ),
              const SizedBox(height: UdsSpacing.lg),
              Wrap(
                spacing: UdsSpacing.sm,
                runSpacing: UdsSpacing.sm,
                children: [
                  _InfoChip(
                    icon: Icons.height,
                    label: card.heightCm == null
                        ? 'Height not set'
                        : '${card.heightCm} cm',
                  ),
                  _InfoChip(
                    icon: Icons.monitor_weight_outlined,
                    label: card.weightKg == null
                        ? 'Weight not set'
                        : '${card.weightKg} kg',
                  ),
                  _InfoChip(
                    icon: Icons.location_on_outlined,
                    label: card.address ?? 'Address not set',
                  ),
                ],
              ),
              const SizedBox(height: UdsSpacing.lg),
              if (card.canRenewAt())
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: () async {
                      try {
                        await repository.renew(card.programId);
                        onMutated();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Name card renewed successfully.'),
                            ),
                          );
                        }
                      } catch (error) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(error.toString())),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.autorenew),
                    label: const Text('Renew card'),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _StateLabel extends StatelessWidget {
  const _StateLabel({required this.state});

  final NameCardState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (state) {
      NameCardState.newCard => theme.colorScheme.primary,
      NameCardState.renewed => const Color(0xFF3C8A68),
      NameCardState.expired => const Color(0xFFB77935),
      NameCardState.recovery => theme.colorScheme.error,
    };

    return Container(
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
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: UdsSpacing.sm,
        vertical: UdsSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(UdsRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: UdsSpacing.xs),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
