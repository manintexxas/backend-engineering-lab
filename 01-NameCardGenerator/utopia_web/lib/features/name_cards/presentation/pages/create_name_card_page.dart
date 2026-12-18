import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

import '../../data/models/create_name_card_request.dart';
import '../../data/repositories/name_card_repository.dart';
import '../widgets/name_card_preview.dart';
import '../widgets/workspace_section.dart';

class CreateNameCardPage extends StatefulWidget {
  const CreateNameCardPage({
    super.key,
    required this.repository,
    required this.onCreated,
  });

  final NameCardRepository repository;
  final ValueChanged<String> onCreated;

  @override
  State<CreateNameCardPage> createState() => _CreateNameCardPageState();
}

class _CreateNameCardPageState extends State<CreateNameCardPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _quoteController = TextEditingController();

  DateTime? _dateOfBirth;
  String? _address;
  String _gender = 'PREFER NOT TO SAY';
  String _race = 'PREFER NOT TO SAY';
  bool _submitting = false;

  static const _addresses = <String>[
    'UTOPIA CITY, CENTRAL',
    'UTOPIA CITY, NORTH',
    'UTOPIA CITY, EAST',
    'UTOPIA CITY, WEST',
    'UTOPIA CITY, SOUTH',
  ];

  static const _genders = <String>[
    'MALE',
    'FEMALE',
    'PREFER NOT TO SAY',
  ];

  static const _races = <String>[
    'HUMAN',
    'DWARF',
    'ORC',
    'DRAGON',
    'WITCH',
    'PREFER NOT TO SAY',
  ];

  @override
  void initState() {
    super.initState();
    for (final controller in [
      _nameController,
      _heightController,
      _weightController,
      _quoteController,
    ]) {
      controller.addListener(_refreshPreview);
    }
  }

  void _refreshPreview() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nameController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _quoteController.dispose();
    super.dispose();
  }

  Future<void> _chooseBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'SELECT DATE OF BIRTH',
    );

    if (picked != null) {
      setState(() => _dateOfBirth = picked);
    }
  }

  String? _numberValidator(
    String? value, {
    required int minimum,
    required int maximum,
    required String label,
  }) {
    if (value == null || value.trim().isEmpty) return null;
    final parsed = int.tryParse(value.trim());
    if (parsed == null || parsed < minimum || parsed > maximum) {
      return '$label must be between $minimum and $maximum.';
    }
    return null;
  }

  String? _weightValidator(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed < 30 || parsed > 500) {
      return 'Weight must be between 30 and 500 kg.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dateOfBirth == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a date of birth.')),
      );
      return;
    }

    final height = _heightController.text.trim().isEmpty
        ? null
        : int.tryParse(_heightController.text.trim());
    final weight = _weightController.text.trim().isEmpty
        ? null
        : double.tryParse(_weightController.text.trim());

    setState(() => _submitting = true);

    try {
      final created = await widget.repository.create(
        CreateNameCardRequest(
          name: _nameController.text.trim(),
          dateOfBirth: _dateOfBirth!,
          address: _address,
          gender: _gender,
          heightCm: height,
          weightKg: weight,
          race: _race,
          quote: _quoteController.text.trim(),
        ),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name card created successfully.')),
      );
      widget.onCreated(created.programId);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not create name card: ${error.toString()}'),
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final birth = _dateOfBirth;
    final birthLabel = birth == null
        ? 'Select date of birth'
        : '${birth.day.toString().padLeft(2, '0')}/'
            '${birth.month.toString().padLeft(2, '0')}/'
            '${birth.year}';

    int? previewAge;
    if (birth != null) {
      final now = DateTime.now();
      previewAge = now.year - birth.year;
      if (now.month < birth.month ||
          (now.month == birth.month && now.day < birth.day)) {
        previewAge--;
      }
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 980;

        final form = WorkspaceSection(
          title: 'Create a name card',
          subtitle: 'Add member details. Your card preview updates as you type.',
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  maxLength: 50,
                  decoration: const InputDecoration(
                    labelText: 'Full name *',
                    hintText: 'Enter member name',
                  ),
                  validator: (value) {
                    final name = value?.trim() ?? '';
                    if (name.length < 2 || name.length > 50) {
                      return 'Name must contain 2 to 50 characters.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: UdsSpacing.md),
                InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date of birth *',
                  ),
                  child: InkWell(
                    onTap: _chooseBirthDate,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            birthLabel,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: birth == null
                                  ? theme.colorScheme.onSurfaceVariant
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        const Icon(Icons.calendar_month_outlined, size: 20),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: UdsSpacing.md),
                DropdownButtonFormField<String>(
                  value: _address,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Address'),
                  hint: const Text('Choose a district'),
                  items: _addresses
                      .map((value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ))
                      .toList(),
                  onChanged: (value) => setState(() => _address = value),
                ),
                const SizedBox(height: UdsSpacing.md),
                DropdownButtonFormField<String>(
                  value: _gender,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Gender'),
                  items: _genders
                      .map((value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _gender = value);
                  },
                ),
                const SizedBox(height: UdsSpacing.md),
                LayoutBuilder(
                  builder: (context, rowConstraints) {
                    if (rowConstraints.maxWidth < 420) {
                      return Column(
                        children: [
                          TextFormField(
                            controller: _heightController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Height (cm)',
                            ),
                            validator: (value) => _numberValidator(
                              value,
                              minimum: 70,
                              maximum: 300,
                              label: 'Height',
                            ),
                          ),
                          const SizedBox(height: UdsSpacing.md),
                          TextFormField(
                            controller: _weightController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Weight (kg)',
                            ),
                            validator: _weightValidator,
                          ),
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _heightController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Height (cm)',
                            ),
                            validator: (value) => _numberValidator(
                              value,
                              minimum: 70,
                              maximum: 300,
                              label: 'Height',
                            ),
                          ),
                        ),
                        const SizedBox(width: UdsSpacing.md),
                        Expanded(
                          child: TextFormField(
                            controller: _weightController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Weight (kg)',
                            ),
                            validator: _weightValidator,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: UdsSpacing.md),
                DropdownButtonFormField<String>(
                  value: _race,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Race'),
                  items: _races
                      .map((value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _race = value);
                  },
                ),
                const SizedBox(height: UdsSpacing.md),
                TextFormField(
                  controller: _quoteController,
                  maxLines: 3,
                  maxLength: 240,
                  decoration: const InputDecoration(
                    labelText: 'Personal quote',
                    hintText: 'A sentence you want to remember',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: UdsSpacing.lg),
                FilledButton.icon(
                  onPressed: _submitting ? null : _submit,
                  icon: _submitting
                      ? const SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add_card_outlined),
                  label: Text(
                    _submitting ? 'Creating...' : 'Create name card',
                  ),
                ),
                const SizedBox(height: UdsSpacing.sm),
                Text(
                  '* Required fields. Photo upload is not available in the current API.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        );

        final preview = WorkspaceSection(
          title: 'Live preview',
          subtitle: 'This is how the generated card will look.',
          child: NameCardPreview(
            name: _nameController.text,
            programId: 'UTP-0000',
            dateOfBirth: birthLabel,
            age: previewAge,
            gender: _gender,
            race: _race,
            address: _address,
            quote: _quoteController.text,
            heightCm: int.tryParse(_heightController.text.trim()),
            weightKg: double.tryParse(_weightController.text.trim()),
            isDraft: true,
          ),
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.all(UdsSpacing.xl),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _PageIntro(),
                    const SizedBox(height: UdsSpacing.lg),
                    form,
                    const SizedBox(height: UdsSpacing.lg),
                    preview,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _PageIntro(),
                    const SizedBox(height: UdsSpacing.lg),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: form),
                        const SizedBox(width: UdsSpacing.lg),
                        Expanded(flex: 2, child: preview),
                      ],
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _PageIntro extends StatelessWidget {
  const _PageIntro();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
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
      ],
    );
  }
}
