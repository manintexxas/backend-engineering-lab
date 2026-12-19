import 'dart:async';

import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

import '../../data/models/name_card.dart';
import '../../data/repositories/name_card_repository.dart';
import '../widgets/name_card_display.dart';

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
  final _searchController = TextEditingController();
  Timer? _debounce;
  int _searchVersion = 0;
  List<NameCard> _suggestions = const [];
  NameCard? _selectedCard;
  bool _searching = false;
  bool _showSuggestions = false;
  bool _searchExpanded = false;
  bool _loadingCard = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialProgramId != null) {
      _loadInitial(widget.initialProgramId!);
    }
  }

  @override
  void didUpdateWidget(covariant NameCardPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialProgramId != widget.initialProgramId &&
        widget.initialProgramId != null) {
      _loadInitial(widget.initialProgramId!);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitial(String programId) async {
    _searchVersion++;
    _debounce?.cancel();
    setState(() {
      _loadingCard = true;
      _selectedCard = null;
      _showSuggestions = false;
      _searchExpanded = false;
      _searching = false;
      _suggestions = const [];
    });
    try {
      final card = await widget.repository.getByProgramId(programId);
      if (mounted) {
        setState(() {
          _selectedCard = card;
          _searchController.text = card.name;
        });
      }
    } catch (_) {
      if (mounted) _message('The selected name card could not be loaded.');
    } finally {
      if (mounted) setState(() => _loadingCard = false);
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    final query = value.trim();
    final version = ++_searchVersion;

    if (query.isEmpty) {
      setState(() {
        _suggestions = const [];
        _searching = false;
        _showSuggestions = false;
      });
      return;
    }

    setState(() {
      _searching = true;
      _showSuggestions = true;
    });
    _debounce = Timer(const Duration(milliseconds: 280), () async {
      try {
        final results = await widget.repository.search(query);
        if (!mounted || version != _searchVersion) return;
        setState(() {
          _suggestions = results.take(8).toList(growable: false);
          _searching = false;
          _showSuggestions = true;
        });
      } catch (_) {
        if (!mounted || version != _searchVersion) return;
        setState(() {
          _suggestions = const [];
          _searching = false;
        });
        _message('Could not retrieve search suggestions.');
      }
    });
  }

  Future<void> _select(NameCard suggestion) async {
    _searchVersion++;
    _debounce?.cancel();
    setState(() {
      _loadingCard = true;
      _showSuggestions = false;
      _searchExpanded = false;
      _selectedCard = null;
      _searchController.text = suggestion.name;
    });
    try {
      final card = await widget.repository.getByProgramId(suggestion.programId);
      if (mounted) setState(() => _selectedCard = card);
    } catch (_) {
      if (mounted) _message('This name card is no longer available.');
    } finally {
      if (mounted) setState(() => _loadingCard = false);
    }
  }

  void _collapseSearch() {
    _searchVersion++;
    _debounce?.cancel();
    setState(() {
      _searchExpanded = false;
      _showSuggestions = false;
      _searching = false;
      _suggestions = const [];
    });
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _dateLabel(DateTime? value) {
    if (value == null) return 'Not set';
    return value.year.toString().padLeft(4, '0') + '-' +
        value.month.toString().padLeft(2, '0') + '-' +
        value.day.toString().padLeft(2, '0');
  }

  String _display(String value) {
    if (value == 'PREFER NOT TO SAY') return 'Not specified';
    return value
        .split(',')
        .map((segment) => segment
            .trim()
            .toLowerCase()
            .split(RegExp(r'\s+'))
            .where((part) => part.isNotEmpty)
            .map((part) => part[0].toUpperCase() + part.substring(1))
            .join(' '))
        .join(', ');
  }

  String? _addressLabel(String? value) {
    if (value == null || value.isEmpty) return null;
    return _display(value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = _selectedCard;

    return Padding(
      padding: const EdgeInsets.all(UdsSpacing.xl),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final searchWidth = (constraints.maxWidth - 32)
              .clamp(48.0, 560.0)
              .toDouble();

          return Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withValues(alpha: 0.48),
              borderRadius: BorderRadius.circular(UdsRadius.lg),
              border: Border.all(color: theme.dividerColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(UdsSpacing.md),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 340),
                          curve: Curves.easeInOutCubic,
                          width: _searchExpanded ? searchWidth : 48,
                          height: 52,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            child: _searchExpanded
                                ? TextField(
                                    key: const ValueKey('expanded-search'),
                                    controller: _searchController,
                                    autofocus: true,
                                    onChanged: _onSearchChanged,
                                    decoration: InputDecoration(
                                      hintText: 'Search name or program ID',
                                      prefixIcon: const Icon(Icons.search),
                                      suffixIcon: IconButton(
                                        tooltip: 'Close search',
                                        onPressed: _collapseSearch,
                                        icon: const Icon(Icons.close),
                                      ),
                                      isDense: true,
                                      filled: false,
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      disabledBorder: InputBorder.none,
                                    ),
                                  )
                                : IconButton(
                                    key: const ValueKey('utopia-search-trigger'),
                                    tooltip: 'Search name cards',
                                    onPressed: () {
                                      setState(() => _searchExpanded = true);
                                    },
                                    icon: const Icon(
                                      Icons.auto_awesome_mosaic_outlined,
                                      size: 22,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                    Divider(height: 1, color: theme.dividerColor),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: UdsMotion.normal,
                        child: _loadingCard
                            ? const Center(
                                key: ValueKey('loading'),
                                child: CircularProgressIndicator(),
                              )
                            : card == null
                                ? const _EmptyCanvas(key: ValueKey('empty'))
                                : _SelectedCardCanvas(
                                    key: ValueKey(card.programId),
                                    card: card,
                                    photoUrl: widget.repository.photoUrl(card),
                                    dateLabel: _dateLabel(card.dateOfBirth),
                                    gender: _display(card.gender),
                                    race: _display(card.race),
                                    address: _addressLabel(card.address),
                                  ),
                      ),
                    ),
                  ],
                ),
                if (_showSuggestions && _searchExpanded)
                  Positioned(
                    top: 76,
                    left: UdsSpacing.md,
                    width: searchWidth,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 240),
                      child: Material(
                        color: theme.colorScheme.surface,
                        elevation: 6,
                        borderRadius: BorderRadius.circular(UdsRadius.md),
                        clipBehavior: Clip.antiAlias,
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: theme.dividerColor),
                            borderRadius: BorderRadius.circular(UdsRadius.md),
                          ),
                          child: _searching
                              ? const Padding(
                                  padding: EdgeInsets.all(UdsSpacing.md),
                                  child: LinearProgressIndicator(),
                                )
                              : _suggestions.isEmpty
                                  ? const Padding(
                                      padding: EdgeInsets.all(UdsSpacing.md),
                                      child: Text('No matching members found.'),
                                    )
                                  : ListView.separated(
                                      shrinkWrap: true,
                                      itemCount: _suggestions.length,
                                      separatorBuilder: (_, __) => Divider(
                                        height: 1,
                                        color: theme.dividerColor,
                                      ),
                                      itemBuilder: (context, index) {
                                        final item = _suggestions[index];
                                        return ListTile(
                                          dense: true,
                                          leading: const Icon(Icons.person_outline),
                                          title: Text(item.name),
                                          subtitle: Text(item.programId),
                                          trailing: const Icon(
                                            Icons.north_west,
                                            size: 16,
                                          ),
                                          onTap: () => _select(item),
                                        );
                                      },
                                    ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _EmptyCanvas extends StatelessWidget {
  const _EmptyCanvas({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.badge_outlined,
            size: 54,
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.55),
          ),
          const SizedBox(height: UdsSpacing.md),
          Text(
            'Your name card canvas',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: UdsSpacing.xs),
          Text(
            'Open the UTOPIA mark above to search for a member.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectedCardCanvas extends StatelessWidget {
  const _SelectedCardCanvas({
    super.key,
    required this.card,
    required this.photoUrl,
    required this.dateLabel,
    required this.gender,
    required this.race,
    required this.address,
  });

  final NameCard card;
  final String? photoUrl;
  final String dateLabel;
  final String gender;
  final String race;
  final String? address;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(UdsSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NameCardDisplay(
                name: card.name,
                programId: card.programId,
                dateOfBirth: dateLabel,
                age: card.age,
                gender: gender,
                race: race,
                address: address,
                quote: card.quote,
                photoUrl: photoUrl,
                heightCm: card.heightCm,
                weightKg: card.weightKg,
              ),
              const SizedBox(height: UdsSpacing.md),
              _StateStamp(state: card.stateAt()),
            ],
          ),
        ),
      ),
    );
  }
}

class _StateStamp extends StatelessWidget {
  const _StateStamp({required this.state});

  final NameCardState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (state) {
      NameCardState.newCard => theme.colorScheme.primary,
      NameCardState.renewed => const Color(0xFF3C8A68),
      NameCardState.expired => const Color(0xFFB77935),
      NameCardState.recovery => const Color(0xFF5E83B7),
      NameCardState.deleted => theme.colorScheme.error,
    };

    return Transform.rotate(
      angle: -0.018,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: UdsSpacing.md,
          vertical: UdsSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          border: Border.all(
            color: color.withValues(alpha: 0.72),
            width: 1.4,
          ),
          borderRadius: BorderRadius.circular(UdsRadius.sm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.verified_outlined, size: 15, color: color),
            const SizedBox(width: UdsSpacing.xs),
            Text(
              state.label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
