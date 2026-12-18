import 'dart:html' as html;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:universal_design_system/uds.dart';

import '../../data/models/create_name_card_request.dart';
import '../../data/models/name_card.dart';
import '../../data/repositories/name_card_repository.dart';
import 'name_card_preview.dart';
import 'workspace_section.dart';

class NameCardEditor extends StatefulWidget {
  const NameCardEditor({
    super.key,
    required this.repository,
    required this.onSaved,
    this.initialCard,
  });

  final NameCardRepository repository;
  final ValueChanged<NameCard> onSaved;
  final NameCard? initialCard;

  @override
  State<NameCardEditor> createState() => _NameCardEditorState();
}

class _NameCardEditorState extends State<NameCardEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _birth;
  late final TextEditingController _height;
  late final TextEditingController _weight;
  late final TextEditingController _quote;

  String? _address;
  String _gender = 'PREFER NOT TO SAY';
  String _race = 'PREFER NOT TO SAY';
  String _heightUnit = 'cm';
  String _weightUnit = 'kg';
  Uint8List? _photoBytes;
  String? _photoName;
  String _photoPath = '';
  bool _saving = false;

  static const _addresses = <(String, String)>[
    ('UTOPIA CITY, CENTRAL', 'Central'),
    ('UTOPIA CITY, NORTH', 'North'),
    ('UTOPIA CITY, EAST', 'East'),
    ('UTOPIA CITY, WEST', 'West'),
    ('UTOPIA CITY, SOUTH', 'South'),
  ];
  static const _genders = <(String, String)>[
    ('MALE', 'Male'),
    ('FEMALE', 'Female'),
    ('PREFER NOT TO SAY', 'Prefer not to say'),
  ];
  static const _races = <(String, String)>[
    ('HUMAN', 'Human'),
    ('DWARF', 'Dwarf'),
    ('ORC', 'Orc'),
    ('DRAGON', 'Dragon'),
    ('WITCH', 'Witch'),
    ('PREFER NOT TO SAY', 'Prefer not to say'),
  ];

  @override
  void initState() {
    super.initState();
    final card = widget.initialCard;
    _name = TextEditingController(text: card?.name ?? '');
    _birth = TextEditingController(text: _formatDate(card?.dateOfBirth));
    _height = TextEditingController(text: card?.heightCm?.toString() ?? '');
    _weight = TextEditingController(text: card?.weightKg?.toString() ?? '');
    _quote = TextEditingController(text: card?.quote ?? '');
    _address = card?.address;
    _gender = card?.gender ?? _gender;
    _race = card?.race ?? _race;
    _photoPath = card?.photoPath ?? '';
    for (final controller in [_name, _birth, _height, _weight, _quote]) {
      controller.addListener(_refresh);
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return date.year.toString().padLeft(4, '0') + '-' +
        date.month.toString().padLeft(2, '0') + '-' +
        date.day.toString().padLeft(2, '0');
  }

  DateTime? get _parsedBirth {
    final value = _birth.text.trim();
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) return null;
    final date = DateTime.tryParse(value);
    if (date == null || _formatDate(date) != value) return null;
    return date;
  }

  int? get _age {
    final birth = _parsedBirth;
    if (birth == null) return null;
    final now = DateTime.now();
    if (birth.isAfter(DateTime(now.year, now.month, now.day))) return null;
    var result = now.year - birth.year;
    if (now.month < birth.month ||
        (now.month == birth.month && now.day < birth.day)) {
      result--;
    }
    return result;
  }

  int? get _heightCm {
    final value = double.tryParse(_height.text.trim());
    if (value == null) return null;
    return (_heightUnit == 'in' ? value * 2.54 : value).round();
  }

  double? get _weightKg {
    final value = double.tryParse(_weight.text.trim());
    if (value == null) return null;
    return _weightUnit == 'lb' ? value * 0.45359237 : value;
  }

  void _changeHeightUnit(String next) {
    final current = double.tryParse(_height.text.trim());
    if (current != null && next != _heightUnit) {
      final centimeters = _heightUnit == 'cm' ? current : current * 2.54;
      final converted = next == 'cm' ? centimeters : centimeters / 2.54;
      _height.text = converted.toStringAsFixed(1);
    }
    setState(() => _heightUnit = next);
  }

  void _changeWeightUnit(String next) {
    final current = double.tryParse(_weight.text.trim());
    if (current != null && next != _weightUnit) {
      final kilograms = _weightUnit == 'kg'
          ? current
          : current * 0.45359237;
      final converted = next == 'kg' ? kilograms : kilograms / 0.45359237;
      _weight.text = converted.toStringAsFixed(1);
    }
    setState(() => _weightUnit = next);
  }

  String _label(String value) {
    if (value == 'PREFER NOT TO SAY') return 'Prefer not to say';
    return value.toLowerCase().split(RegExp(r'[\s,]+'))
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }

  String? get _addressLabel {
    for (final entry in _addresses) {
      if (entry.$1 == _address) return 'Utopia City, ' + entry.$2;
    }
    return null;
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _name.dispose();
    _birth.dispose();
    _height.dispose();
    _weight.dispose();
    _quote.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final input = html.FileUploadInputElement()
      ..accept = 'image/jpeg,image/png,image/webp';
    input.click();
    await input.onChange.first;
    if (input.files == null || input.files!.isEmpty) return;
    final file = input.files!.first;
    if (file.size > 5 * 1024 * 1024) {
      _message('Image must be 5 MB or smaller.');
      return;
    }
    final reader = html.FileReader();
    reader.readAsArrayBuffer(file);
    await reader.onLoad.first;
    final result = reader.result;
    if (result is ByteBuffer) {
      setState(() {
        _photoBytes = Uint8List.view(result);
        _photoName = file.name;
      });
    } else {
      _message('Could not read the selected image.');
    }
  }

  void _removePhoto() {
    setState(() {
      _photoBytes = null;
      _photoName = null;
      _photoPath = '';
    });
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  String? _validateDate(String? value) {
    final date = _parsedBirth;
    if (date == null) return 'Enter a valid date in YYYY-MM-DD format.';
    final now = DateTime.now();
    if (date.isAfter(DateTime(now.year, now.month, now.day))) {
      return 'Date of birth cannot be after today.';
    }
    if (date.year < 1900) return 'Enter a date from 1900 onwards.';
    return null;
  }

  String? _validateHeight(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final number = double.tryParse(value.trim());
    if (number == null || number <= 0) return 'Enter a valid height.';
    final cm = _heightUnit == 'in' ? number * 2.54 : number;
    if (cm < 70 || cm > 300) return 'Height must be 70 to 300 cm.';
    return null;
  }

  String? _validateWeight(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final number = double.tryParse(value.trim());
    if (number == null || number <= 0) return 'Enter a valid weight.';
    final kg = _weightUnit == 'lb' ? number * 0.45359237 : number;
    if (kg < 30 || kg > 500) return 'Weight must be 30 to 500 kg.';
    return null;
  }

  Future<void> _chooseBirthDate() async {
    final today = DateTime.now();
    final current = _parsedBirth;
    final picked = await showDatePicker(
      context: context,
      initialDate: current != null && !current.isAfter(today)
          ? current
          : DateTime(today.year - 18, today.month, today.day),
      firstDate: DateTime(1900),
      lastDate: today,
      helpText: 'SELECT DATE OF BIRTH',
    );
    if (picked != null) _birth.text = _formatDate(picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      var photoPath = _photoPath;
      if (_photoBytes != null) {
        photoPath = await widget.repository.uploadPhoto(
          _photoBytes!,
          _photoName ?? 'member-photo',
        );
      }
      final request = CreateNameCardRequest(
        name: _name.text.trim(),
        dateOfBirth: _parsedBirth!,
        address: _address,
        gender: _gender,
        heightCm: _heightCm,
        weightKg: _weightKg,
        race: _race,
        quote: _quote.text.trim(),
        photoPath: photoPath,
      );
      final saved = widget.initialCard == null
          ? await widget.repository.create(request)
          : await widget.repository.update(widget.initialCard!.programId, request);
      if (mounted) widget.onSaved(saved);
    } catch (error) {
      if (mounted) _message('Could not save name card: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final draft = widget.initialCard == null;
    final birthDate = _parsedBirth;
    final birthLabel = birthDate == null ? 'Not set' : _formatDate(birthDate);
    final originalPhotoUrl = widget.initialCard == null
        ? null
        : widget.repository.photoUrl(widget.initialCard!);

    final form = Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PhotoField(
            bytes: _photoBytes,
            photoUrl: _photoBytes == null ? originalPhotoUrl : null,
            filename: _photoName,
            onPick: _pickPhoto,
            onRemove: _removePhoto,
          ),
          const SizedBox(height: UdsSpacing.lg),
          TextFormField(
            controller: _name,
            maxLength: 50,
            decoration: const InputDecoration(
              labelText: 'Full name *',
              hintText: 'e.g. Jane Doe',
              prefixIcon: Icon(Icons.badge_outlined),
            ),
            validator: (value) {
              final text = value?.trim() ?? '';
              return text.length < 2 || text.length > 50
                  ? 'Name must contain 2 to 50 characters.'
                  : null;
            },
          ),
          const SizedBox(height: UdsSpacing.md),
          TextFormField(
            controller: _birth,
            keyboardType: TextInputType.datetime,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9-]')),
              LengthLimitingTextInputFormatter(10),
            ],
            decoration: InputDecoration(
              labelText: 'Date of birth *',
              hintText: 'YYYY-MM-DD',
              prefixIcon: const Icon(Icons.calendar_month_outlined),
              suffixIcon: IconButton(
                tooltip: 'Choose date',
                onPressed: _chooseBirthDate,
                icon: const Icon(Icons.date_range_outlined),
              ),
            ),
            validator: _validateDate,
          ),
          const SizedBox(height: UdsSpacing.md),
          DropdownButtonFormField<String>(
            value: _address,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'District',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
            hint: const Text('Choose a district'),
            items: _addresses.map((entry) => DropdownMenuItem(
              value: entry.$1, child: Text(entry.$2),
            )).toList(),
            onChanged: (value) => setState(() => _address = value),
          ),
          const SizedBox(height: UdsSpacing.lg),
          Text('Gender', style: theme.textTheme.titleSmall),
          const SizedBox(height: UdsSpacing.xs),
          Wrap(
            spacing: UdsSpacing.xs,
            runSpacing: UdsSpacing.xs,
            children: _genders.map((entry) => _GenderOption(
              label: entry.$2,
              value: entry.$1,
              groupValue: _gender,
              onChanged: (value) => setState(() => _gender = value),
            )).toList(),
          ),
          const SizedBox(height: UdsSpacing.lg),
          LayoutBuilder(
            builder: (context, constraints) {
              final heightInput = _NumberWithUnit(
                controller: _height,
                label: 'Height',
                value: _heightUnit,
                units: const ['cm', 'in'],
                validator: _validateHeight,
                onUnitChanged: _changeHeightUnit,
              );
              final weightInput = _NumberWithUnit(
                controller: _weight,
                label: 'Weight',
                value: _weightUnit,
                units: const ['kg', 'lb'],
                validator: _validateWeight,
                onUnitChanged: _changeWeightUnit,
              );
              if (constraints.maxWidth < 420) {
                return Column(children: [
                  heightInput,
                  const SizedBox(height: UdsSpacing.md),
                  weightInput,
                ]);
              }
              return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: heightInput),
                const SizedBox(width: UdsSpacing.md),
                Expanded(child: weightInput),
              ]);
            },
          ),
          const SizedBox(height: UdsSpacing.md),
          DropdownButtonFormField<String>(
            value: _race,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Race',
              prefixIcon: Icon(Icons.category_outlined),
            ),
            items: _races.map((entry) => DropdownMenuItem(
              value: entry.$1, child: Text(entry.$2),
            )).toList(),
            onChanged: (value) {
              if (value != null) setState(() => _race = value);
            },
          ),
          const SizedBox(height: UdsSpacing.md),
          TextFormField(
            controller: _quote,
            minLines: 3,
            maxLines: 4,
            maxLength: 240,
            decoration: const InputDecoration(
              labelText: 'Personal quote',
              hintText: 'e.g. “Small steps still move you forward.”',
              helperText: 'Choose a belief, goal, or reminder that represents this member.',
              alignLabelWithHint: true,
              prefixIcon: Icon(Icons.format_quote_rounded),
            ),
          ),
          if (widget.initialCard != null) ...[
            const SizedBox(height: UdsSpacing.sm),
            Text(
              'Program ID: ' + widget.initialCard!.programId,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: UdsSpacing.lg),
          FilledButton.icon(
            onPressed: _saving ? null : _submit,
            icon: _saving
                ? const SizedBox(width: 17, height: 17,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : Icon(draft ? Icons.add_card_outlined : Icons.save_outlined),
            label: Text(_saving
                ? 'Saving...'
                : draft ? 'Create name card' : 'Save changes'),
          ),
          const SizedBox(height: UdsSpacing.xs),
          Text('Photo: JPG, PNG, or WebP, maximum 5 MB.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );

    final preview = NameCardPreview(
      name: _name.text,
      programId: widget.initialCard?.programId ?? 'UTP-0000',
      dateOfBirth: birthLabel,
      age: _age,
      gender: _label(_gender),
      race: _label(_race),
      address: _addressLabel,
      quote: _quote.text,
      heightCm: _heightCm,
      weightKg: _weightKg,
      photoUrl: _photoBytes == null ? originalPhotoUrl : null,
      photoBytes: _photoBytes,
      isDraft: draft,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final formSection = WorkspaceSection(
          title: draft ? 'Create a name card' : 'Change name card details',
          subtitle: 'The member card updates as you fill in the details.',
          child: form,
        );
        final previewSection = WorkspaceSection(
          title: 'Live card preview',
          subtitle: 'Move over the card to tilt it. Select it to flip.',
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: UdsSpacing.sm),
            child: preview,
          ),
        );
        if (constraints.maxWidth < 1040) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              formSection,
              const SizedBox(height: UdsSpacing.lg),
              previewSection,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 3, child: formSection),
            const SizedBox(width: UdsSpacing.lg),
            Expanded(flex: 2, child: previewSection),
          ],
        );
      },
    );
  }
}

class _PhotoField extends StatelessWidget {
  const _PhotoField({
    required this.bytes,
    required this.photoUrl,
    required this.filename,
    required this.onPick,
    required this.onRemove,
  });

  final Uint8List? bytes;
  final String? photoUrl;
  final String? filename;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(UdsRadius.md),
          child: Container(
            width: 92,
            height: 92,
            color: theme.colorScheme.surfaceContainerHighest,
            child: bytes != null
                ? Image.memory(bytes!, fit: BoxFit.cover)
                : photoUrl != null
                    ? Image.network(photoUrl!, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const _PhotoFallback())
                    : const _PhotoFallback(),
          ),
        ),
        const SizedBox(width: UdsSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Profile photo', style: theme.textTheme.titleSmall),
              const SizedBox(height: UdsSpacing.xs),
              Text(filename ?? 'Add a clear, square portrait of the member.',
                maxLines: 2, overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: UdsSpacing.sm),
              Wrap(spacing: UdsSpacing.xs, children: [
                OutlinedButton.icon(
                  onPressed: onPick,
                  icon: const Icon(Icons.upload_outlined, size: 17),
                  label: Text(bytes == null && photoUrl == null
                      ? 'Upload photo' : 'Change photo'),
                ),
                if (bytes != null || photoUrl != null)
                  IconButton(
                    tooltip: 'Remove photo',
                    onPressed: onRemove,
                    icon: const Icon(Icons.delete_outline),
                  ),
              ]),
            ],
          ),
        ),
      ],
    );
  }
}

class _PhotoFallback extends StatelessWidget {
  const _PhotoFallback();
  @override
  Widget build(BuildContext context) => Center(
    child: Icon(Icons.person_outline_rounded, size: 38,
      color: Theme.of(context).colorScheme.onSurfaceVariant),
  );
}

class _GenderOption extends StatelessWidget {
  const _GenderOption({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });
  final String label;
  final String value;
  final String groupValue;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(UdsRadius.sm),
      onTap: () => onChanged(value),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: UdsSpacing.sm, vertical: UdsSpacing.xs),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(UdsRadius.sm),
          border: Border.all(color: selected
              ? theme.colorScheme.primary : theme.dividerColor),
          color: selected
              ? theme.colorScheme.primary.withValues(alpha: 0.07)
              : Colors.transparent,
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Radio<String>(
            value: value,
            groupValue: groupValue,
            onChanged: (_) => onChanged(value),
            visualDensity: VisualDensity.compact,
          ),
          Text(label, style: theme.textTheme.bodySmall),
        ]),
      ),
    );
  }
}

class _NumberWithUnit extends StatelessWidget {
  const _NumberWithUnit({
    required this.controller,
    required this.label,
    required this.value,
    required this.units,
    required this.validator,
    required this.onUnitChanged,
  });
  final TextEditingController controller;
  final String label;
  final String value;
  final List<String> units;
  final FormFieldValidator<String> validator;
  final ValueChanged<String> onUnitChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
      ],
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: 'Enter number',
        suffixIcon: Padding(
          padding: const EdgeInsets.only(right: UdsSpacing.xs),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              items: units.map((unit) => DropdownMenuItem(
                value: unit, child: Text(unit),
              )).toList(),
              onChanged: (next) {
                if (next != null) onUnitChanged(next);
              },
            ),
          ),
        ),
      ),
    );
  }
}
