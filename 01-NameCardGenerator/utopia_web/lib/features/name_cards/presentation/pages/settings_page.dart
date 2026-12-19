// Exposes workspace appearance controls and displays the API base URL supplied by build-time configuration.
import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

import '../widgets/workspace_section.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.apiBaseUrl,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final String apiBaseUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(UdsSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Settings',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: UdsSpacing.xs),
          Text(
            'Manage your workspace appearance and connection details.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: UdsSpacing.lg),
          WorkspaceSection(
            title: 'Appearance',
            subtitle: 'Choose the theme used by your workspace.',
            padding: EdgeInsets.zero,
            child: Material(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(UdsRadius.md),
              clipBehavior: Clip.antiAlias,
              child: SwitchListTile.adaptive(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: UdsSpacing.md,
                  vertical: UdsSpacing.xs,
                ),
                title: const Text('Dark mode'),
                subtitle: Text(
                  isDarkMode
                      ? 'Dark surfaces and softened teal accents are active.'
                      : 'Light surfaces and petrol teal accents are active.',
                ),
                value: isDarkMode,
                onChanged: (_) => onToggleTheme(),
                secondary: Icon(
                  isDarkMode
                      ? Icons.dark_mode_outlined
                      : Icons.light_mode_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: UdsSpacing.lg),
          WorkspaceSection(
            title: 'API connection',
            subtitle: 'Configured from the API_BASE_URL build setting.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Base URL', style: theme.textTheme.labelSmall),
                const SizedBox(height: UdsSpacing.xs),
                SelectableText(
                  apiBaseUrl,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: UdsSpacing.md),
                Text(
                  'The API must be reachable from this browser. For local Flutter Web development, the backend must also allow the frontend origin through its CORS policy.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: UdsSpacing.lg),
          const WorkspaceSection(
            title: 'About UTOPIA',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('UTOPIA Name Card Management'),
                SizedBox(height: UdsSpacing.xs),
                Text('A small workspace for creating and managing member cards.'),
                SizedBox(height: UdsSpacing.sm),
                Text('Design foundation: Universal Design System 1.0.0'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
