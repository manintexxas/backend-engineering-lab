import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

import '../../data/models/name_card.dart';
import '../../data/repositories/name_card_repository.dart';
import '../widgets/edit_name_card_dialog.dart';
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
  void didUpdateWidget(covariant NameCardPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialProgramId != widget.initialProgramId) {
      _selectedProgramId = widget.initialProgramId;
      _detailFuture = _selectedProgramId == null
          ? null
          : widget.repository.getByProgramId(_selectedProgramId!);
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

  Future<void> _edit(NameCard card) async {
    final updated = await showDialog<NameCard>(
      context: context,
      builder: (_) => EditNameCardDialog(
        card: card,
        repository: widget.repository,
      ),
    );
    if (updated != null && mounted) _reload();
  }

  Future<void> _mutate(
    Future<NameCard> Function() action,
    String message,
  ) async {
    try {
      await action();
      if (!mounted) return;
      _reload();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Action failed: $error')),
      );
    }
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

        final cards = snapshot.data ?? const <NameCard>[];
        final query = _searchController.text.trim().toLowerCase();
        final filtered = cards.where((card) {
          return query.isEmpty ||
              card.name.toLowerCase().contains(query) ||
              card.programId.toLowerCase().contains(query);
        }).toList(growable: false);

        final suggestions = cards
            .map((card) => card.name)
            .where((name) => query.isEmpty || name.toLowerCase().contains(query))
            .toSet()
            .take(5)
            .toList(growable: false);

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
                    padding: const EdgeInsets.fromLTRB(
                      UdsSpacing.md,
                      UdsSpacing.md,
                      UdsSpacing.md,
                      UdsSpacing.sm,
                    ),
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
                  if (suggestions.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        UdsSpacing.md,
                        0,
                        UdsSpacing.md,
                        UdsSpacing.md,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Wrap(
                          spacing: UdsSpacing.xs,
                          runSpacing: UdsSpacing.xs,
                          children: suggestions
                              .map(
                                (name) => ActionChip(
                                  label: Text(name),
                                  onPressed: () => _searchController.text = name,
                                ),
                              )
                              .toList(),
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
                            photoUrl: widget.repository.photoUrl(card),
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
              onEdit: _edit,
              onMutate: _mutate,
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
    required this.onEdit,
    required this.onMutate,
  });

  final NameCardRepository repository;
  final String? programId;
  final Future<NameCard>? future;
  final ValueChanged<NameCard> onEdit;
  final Future<void> Function(Future<NameCard> Function(), String) onMutate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (programId == null || future == null) {
      return Container(
        height: 420,
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(UdsRadius.md),
          border: Border.all(color: theme.dividerColor),
        ),
      );
    }

    return FutureBuilder<NameCard>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            height: 420,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(UdsRadius.md),
              border: Border.all(color: theme.dividerColor),
            ),
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return Container(
            height: 240,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(UdsRadius.md),
              border: Border.all(color: theme.dividerColor),
            ),
            child: const Text('Name card is no longer available.'),
          );
        }

        final card = snapshot.data!;
        final birth = card.dateOfBirth;
        final birthLabel = birth == null
            ? 'Date unavailable'
            : '${birth.day.toString().padLeft(2, '0')}/'
                '${birth.month.toString().padLeft(2, '0')}/'
                '${birth.year}';
        final state = card.stateAt();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NameCardPreview(
              name: card.name,
              programId: card.programId,
              dateOfBirth: birthLabel,
              age: card.age,
              gender: card.gender,
              race: card.race,
              address: card.address,
              quote: card.quote,
              heightCm: card.heightCm,
              weightKg: card.weightKg,
              photoUrl: repository.photoUrl(card),
            ),
            const SizedBox(height: UdsSpacing.md),
            Wrap(
              spacing: UdsSpacing.sm,
              runSpacing: UdsSpacing.sm,
              children: [
                _StateLabel(state: state),
                if (card.canChange)
                  OutlinedButton.icon(
                    onPressed: () => onEdit(card),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Change'),
                  ),
                if (card.canRenewAt())
                  FilledButton.icon(
                    onPressed: () => onMutate(
                      () => repository.renew(card.programId),
                      'Name card renewed for another 7 days.',
                    ),
                    icon: const Icon(Icons.autorenew_rounded),
                    label: const Text('Renew'),
                  ),
                if (card.canRecoverAt())
                  FilledButton.icon(
                    onPressed: () => onMutate(
                      () => repository.recover(card.programId),
                      'Name card recovered.',
                    ),
                    icon: const Icon(Icons.settings_backup_restore),
                    label: const Text('Recover'),
                  ),
                if (card.canArchive)
                  OutlinedButton.icon(
                    onPressed: () => onMutate(
                      () => repository.archive(card.programId),
                      'Name card moved to archive.',
                    ),
                    icon: const Icon(Icons.archive_outlined),
                    label: const Text('Archive'),
                  ),
              ],
            ),
          ],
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
      NameCardState.recovery => const Color(0xFFB77935),
      NameCardState.deleted => theme.colorScheme.error,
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
