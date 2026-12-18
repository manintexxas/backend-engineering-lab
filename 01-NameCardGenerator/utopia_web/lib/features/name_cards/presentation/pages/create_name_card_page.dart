import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

import '../../data/models/name_card.dart';
import '../../data/repositories/name_card_repository.dart';
import '../widgets/name_card_editor.dart';

class CreateNameCardPage extends StatelessWidget {
  const CreateNameCardPage({
    super.key,
    required this.repository,
    required this.onCreated,
  });

  final NameCardRepository repository;
  final ValueChanged<String> onCreated;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(UdsSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: UdsSpacing.xs),
          Text(
            'Create a new identity card for a UTOPIA member.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: UdsSpacing.lg),
          NameCardEditor(
            repository: repository,
            onSaved: (NameCard card) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Name card created successfully.'),
                ),
              );
              onCreated(card.programId);
            },
          ),
        ],
      ),
    );
  }
}
