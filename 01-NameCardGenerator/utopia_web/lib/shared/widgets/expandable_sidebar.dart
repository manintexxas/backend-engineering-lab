
import 'dart:math' as math;

import 'package:flutter/material.dart';

class ExpandableSidebar extends StatefulWidget {
  const ExpandableSidebar({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    required this.compact,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final bool compact;

  @override
  State<ExpandableSidebar> createState() => _ExpandableSidebarState();
}

class _ExpandableSidebarState extends State<ExpandableSidebar> {
  bool _expanded = true;

  static const _items = <_NavItem>[
    _NavItem('Overview', Icons.grid_view_rounded),
    _NavItem('Name Card', Icons.badge_outlined),
    _NavItem('Create', Icons.add_box_outlined),
    _NavItem('Settings', Icons.settings_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        // Prevent expanded content from rendering in narrow spaces.
        final canExpand = !widget.compact && constraints.maxWidth >= 200;

        final expanded = _expanded && canExpand;

        final targetWidth = expanded ? 232.0 : 76.0;

        final width = constraints.maxWidth.isFinite
            ? math.min(targetWidth, constraints.maxWidth)
            : targetWidth;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOutCubic,
          width: width,
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              right: BorderSide(color: theme.dividerColor),
            ),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 68,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: expanded ? 16 : 8,
                  ),
                  child: Row(
                    mainAxisAlignment: expanded
                        ? MainAxisAlignment.start
                        : MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.auto_awesome_mosaic_outlined,
                        color: theme.colorScheme.primary,
                        size: 25,
                      ),
                      if (expanded) ...[
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'UTOPIA',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              Divider(height: 1, color: theme.dividerColor),

              const SizedBox(height: 16),

              for (var i = 0; i < _items.length; i++)
                _SidebarButton(
                  item: _items[i],
                  selected: widget.selectedIndex == i,
                  expanded: expanded,
                  onTap: () => widget.onSelect(i),
                ),

              const Spacer(),

              if (!widget.compact && canExpand)
                IconButton(
                  tooltip: expanded
                      ? 'Collapse sidebar'
                      : 'Expand sidebar',
                  onPressed: () {
                    setState(() {
                      _expanded = !_expanded;
                    });
                  },
                  icon: Icon(
                    expanded
                        ? Icons.keyboard_double_arrow_left
                        : Icons.keyboard_double_arrow_right,
                  ),
                ),

              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}

class _SidebarButton extends StatelessWidget {
  const _SidebarButton({
    required this.item,
    required this.selected,
    required this.expanded,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final foreground = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 3,
      ),
      child: Tooltip(
        message: item.label,
        child: Material(
          color: selected
              ? theme.colorScheme.primary.withValues(alpha: 0.10)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 44,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: expanded ? 14 : 0,
                ),
                child: Row(
                  mainAxisAlignment: expanded
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.center,
                  children: [
                    Icon(
                      item.icon,
                      size: 20,
                      color: foreground,
                    ),
                    if (expanded) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: foreground,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.label, this.icon);

  final String label;
  final IconData icon;
}
