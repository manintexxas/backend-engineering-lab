import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

import '../../features/name_cards/data/repositories/name_card_repository.dart';
import '../../features/name_cards/presentation/pages/create_name_card_page.dart';
import '../../features/name_cards/presentation/pages/list_card_page.dart';
import '../../features/name_cards/presentation/pages/name_card_page.dart';
import '../../features/name_cards/presentation/pages/overview_page.dart';
import '../../features/name_cards/presentation/pages/settings_page.dart';
import 'expandable_sidebar.dart';

class FloatingWorkspace extends StatefulWidget {
  const FloatingWorkspace({
    super.key,
    required this.repository,
    required this.apiBaseUrl,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  final NameCardRepository repository;
  final String apiBaseUrl;
  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  @override
  State<FloatingWorkspace> createState() => _FloatingWorkspaceState();
}

class _FloatingWorkspaceState extends State<FloatingWorkspace> {
  int _selectedIndex = 0;
  int _pageVersion = 0;
  String? _selectedProgramId;

  static const _pages = <String>[
    'Overview',
    'List Card',
    'Name Card',
    'Create',
    'Settings',
  ];

  static const _nameCardIndex = 2;
  static const _createIndex = 3;

  void _selectPage(int index) {
    setState(() {
      _selectedIndex = index;
      if (index != _nameCardIndex) _selectedProgramId = null;
    });
  }

  void _openCard(String programId) {
    setState(() {
      _selectedProgramId = programId;
      _selectedIndex = _nameCardIndex;
    });
  }

  void _openCreate() {
    setState(() => _selectedIndex = _createIndex);
  }

  void _refreshPages() {
    setState(() => _pageVersion++);
  }

  void _onCreated(String programId) {
    setState(() {
      _pageVersion++;
      _selectedProgramId = programId;
      _selectedIndex = _nameCardIndex;
    });
  }

  List<Widget> _buildPages({required bool isDesktopLayout}) {
    return [
      OverviewPage(
        key: ValueKey('overview-$_pageVersion'),
        repository: widget.repository,
        onDataChanged: _refreshPages,
        isDesktopLayout: isDesktopLayout,
      ),
      ListCardPage(
        key: ValueKey('list-card-$_pageVersion'),
        repository: widget.repository,
        onOpenCard: _openCard,
        onCreate: _openCreate,
      ),
      NameCardPage(
        key: ValueKey('name-card-$_pageVersion'),
        repository: widget.repository,
        initialProgramId: _selectedProgramId,
      ),
      CreateNameCardPage(
        key: ValueKey('create-$_pageVersion'),
        repository: widget.repository,
        onCreated: _onCreated,
      ),
      SettingsPage(
        key: ValueKey('settings-$_pageVersion'),
        isDarkMode: widget.isDarkMode,
        onToggleTheme: widget.onToggleTheme,
        apiBaseUrl: widget.apiBaseUrl,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, viewport) {
        final compact = viewport.maxWidth < 1024;

        return Scaffold(
          drawer: compact
              ? Drawer(
                  child: SafeArea(
                    child: ExpandableSidebar(
                      selectedIndex: _selectedIndex,
                      compact: false,
                      onSelect: (index) {
                        _selectPage(index);
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                )
              : null,
          body: LayoutBuilder(
            builder: (context, constraints) {
              final outerPadding =
                  compact ? 12.0 : UdsSpacing.xl;

              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: widget.isDarkMode
                        ? const [Color(0xFF101719), Color(0xFF202B2E)]
                        : const [Color(0xFFE8ECEE), Color(0xFFF7F7F9)],
                  ),
                ),
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(outerPadding),
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 1440),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(
                          compact ? UdsRadius.md : UdsRadius.lg,
                        ),
                        border: Border.all(
                          color: Theme.of(context).dividerColor,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 28,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Row(
                        children: [
                          if (!compact)
                            ExpandableSidebar(
                              selectedIndex: _selectedIndex,
                              compact: false,
                              onSelect: _selectPage,
                            ),
                          Expanded(
                            child: Column(
                              children: [
                                _TopBar(
                                  title: _pages[_selectedIndex],
                                  onToggleTheme: widget.onToggleTheme,
                                  isDarkMode: widget.isDarkMode,
                                  showMenu: compact,
                                ),
                                Expanded(
                                  child: IndexedStack(
                                    index: _selectedIndex,
                                    children: _buildPages(
                                      isDesktopLayout: !compact,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.onToggleTheme,
    required this.isDarkMode,
    required this.showMenu,
  });

  final String title;
  final VoidCallback onToggleTheme;
  final bool isDarkMode;
  final bool showMenu;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: UdsSpacing.lg),
      child: Row(
        children: [
          if (showMenu) ...[
            Builder(
              builder: (menuContext) => IconButton(
                tooltip: 'Open navigation',
                onPressed: () => Scaffold.of(menuContext).openDrawer(),
                icon: const Icon(Icons.menu_rounded),
              ),
            ),
            const SizedBox(width: UdsSpacing.xs),
          ],
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          IconButton(
            tooltip: isDarkMode ? 'Switch to light mode' : 'Switch to dark mode',
            onPressed: onToggleTheme,
            icon: Icon(
              isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          const SizedBox(width: UdsSpacing.sm),
          CircleAvatar(
            radius: 16,
            backgroundColor:
                theme.colorScheme.primary.withValues(alpha: 0.12),
            child: Icon(
              Icons.person_outline,
              size: 18,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
