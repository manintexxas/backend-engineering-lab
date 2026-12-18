import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

import '../../data/models/create_name_card_request.dart';
import '../../data/models/name_card.dart';
import '../../data/repositories/name_card_repository.dart';

class EditNameCardDialog extends StatefulWidget {
  const EditNameCardDialog({
    super.key,
    required this.card,
    required this.repository,
  });

  final NameCard card;
  final NameCardRepository repository;

  @override
  State<EditNameCardDialog> createState() => _EditNameCardDialogState();
}

class _EditNameCardDialogState extends State<EditNameCardDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _height;
  late final TextEditingController _weight;
  late final TextEditingController _quote;

  late DateTime _birth;
  late String? _address;
  late String _gender;
  late String _race;
  bool _saving = false;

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
    final card = widget.card;
    _name = TextEditingController(text: card.name);
    _height = TextEditingController(text: card.heightCm?.toString() ?? '');
    _weight = TextEditingController(text: card.weightKg?.toString() ?? '');
    _quote = TextEditingController(text: card.quote);
    _birth = card.dateOfBirth ?? DateTime(2000);
    _address = card.address;
    _gender = card.gender;
    _race = card.race;
  }

  @override
  void dispose() {
    _name.dispose();
    _height.dispose();
    _weight.dispose();
    _quote.dispose();
    super.dispose();
  }

  Future<void> _chooseBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birth,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: 'SELECT DATE OF BIRTH',
    );
    if (picked != null) setState(() => _birth = picked);
  }

  String? _validateHeight(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final number = int.tryParse(value.trim());
    if (number == null || number < 70 || number > 300) {
      return 'Use a value between 70 and 300 cm.';
    }
    return null;
  }

  String? _validateWeight(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final number = double.tryParse(value.trim());
    if (number == null || number < 30 || number > 500) {
      return 'Use a value between 30 and 500 kg.';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final heightText = _height.text.trim();
    final weightText = _weight.text.trim();

    setState(() => _saving = true);
    try {
      final updated = await widget.repository.update(
        widget.card.programId,
        CreateNameCardRequest(
          name: _name.text.trim(),
          dateOfBirth: _birth,
          address: _address,
          gender: _gender,
          heightCm: heightText.isEmpty ? null : int.parse(heightText),
          weightKg: weightText.isEmpty ? null : double.parse(weightText),
          race: _race,
          quote: _quote.text.trim(),
          photoPath: widget.card.photoPath,
        ),
      );

      if (mounted) Navigator.of(context).pop(updated);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update name card: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final birthLabel =
        '${_birth.day.toString().padLeft(2, '0')}/'
        '${_birth.month.toString().padLeft(2, '0')}/'
        '${_birth.year}';

    return AlertDialog(
      title: const Text('Change name card'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _name,
                  maxLength: 50,
                  decoration: const InputDecoration(labelText: 'Full name *'),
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
                  decoration: const InputDecoration(labelText: 'Date of birth'),
                  child: InkWell(
                    onTap: _chooseBirthDate,
                    child: Row(
                      children: [
                        Expanded(child: Text(birthLabel)),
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
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _height,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Height cm'),
                        validator: _validateHeight,
                      ),
                    ),
                    const SizedBox(width: UdsSpacing.md),
                    Expanded(
                      child: TextFormField(
                        controller: _weight,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(labelText: 'Weight kg'),
                        validator: _validateWeight,
                      ),
                    ),
                  ],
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
                  controller: _quote,
                  maxLines: 3,
                  maxLength: 240,
                  decoration: const InputDecoration(
                    labelText: 'Personal quote',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: UdsSpacing.sm),
                Text(
                  'Program ID: ${widget.card.programId}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save changes'),
        ),
      ],
    );
  }
}
