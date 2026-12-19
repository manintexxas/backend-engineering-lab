// Hosts the create-card form and reports successful creation so the workspace can open the new card.
import 'package:flutter/material.dart';

import '../../data/models/name_card.dart';
import '../../data/repositories/name_card_repository.dart';
import '../widgets/create_name_card_form.dart';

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
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Create',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Create a new identity card for a UTOPIA member.',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              CreateNameCardForm(
                repository: repository,
                onCreated: (NameCard card) {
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
        ),
      ),
    );
  }
}
