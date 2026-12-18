import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

class NameCardPreview extends StatefulWidget {
  const NameCardPreview({
    super.key,
    required this.name,
    required this.programId,
    required this.dateOfBirth,
    required this.age,
    required this.gender,
    required this.race,
    required this.address,
    required this.quote,
    this.heightCm,
    this.weightKg,
    this.photoUrl,
    this.photoBytes,
    this.isDraft = false,
  });

  final String name;
  final String programId;
  final String dateOfBirth;
  final int? age;
  final String gender;
  final String race;
  final String? address;
  final String quote;
  final int? heightCm;
  final double? weightKg;
  final String? photoUrl;
  final Uint8List? photoBytes;
  final bool isDraft;

  @override
  State<NameCardPreview> createState() => _NameCardPreviewState();
}

class _NameCardPreviewState extends State<NameCardPreview> {
  double _tiltX = 0;
  double _tiltY = 0;
  bool _flipped = false;

  String _readable(String value) {
    if (value.trim().isEmpty) return 'Not set';
    if (value == 'PREFER NOT TO SAY') return 'Prefer not to say';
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth.clamp(280.0, 560.0).toDouble()
            : 520.0;
        return Center(
          child: MouseRegion(
            onHover: (event) {
              final box = context.findRenderObject() as RenderBox?;
              if (box == null || !box.hasSize) return;
              final local = box.globalToLocal(event.position);
              final size = box.size;
              setState(() {
                _tiltY = ((local.dx / size.width) - 0.5) * 0.10;
                _tiltX = -((local.dy / size.height) - 0.5) * 0.08;
              });
            },
            onExit: (_) => setState(() {
              _tiltX = 0;
              _tiltY = 0;
            }),
            child: GestureDetector(
              onTap: () => setState(() => _flipped = !_flipped),
              child: AnimatedContainer(
                duration: UdsMotion.normal,
                curve: UdsMotion.normalCurve,
                width: width,
                height: 420,
                transformAlignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateX(_tiltX)
                  ..rotateY(_tiltY),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(
                    begin: 0,
                    end: _flipped ? 3.141592653589793 : 0,
                  ),
                  duration: const Duration(milliseconds: 520),
                  curve: Curves.easeInOutCubic,
                  builder: (context, angle, child) {
                    final showBack = angle >= 1.5707963267948966;
                    final faceAngle = showBack ? angle - 3.141592653589793 : angle;
                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateY(faceAngle),
                      child: showBack
                          ? Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.rotationY(3.141592653589793),
                              child: _CardBack(
                                name: widget.name,
                                programId: widget.programId,
                                dateOfBirth: widget.dateOfBirth,
                                age: widget.age,
                                gender: _readable(widget.gender),
                                race: _readable(widget.race),
                                address: _readable(widget.address ?? ''),
                                quote: widget.quote,
                                heightCm: widget.heightCm,
                                weightKg: widget.weightKg,
                                draft: widget.isDraft,
                              ),
                            )
                          : _CardFront(
                              name: widget.name,
                              programId: widget.programId,
                              gender: _readable(widget.gender),
                              race: _readable(widget.race),
                              photoUrl: widget.photoUrl,
                              photoBytes: widget.photoBytes,
                              draft: widget.isDraft,
                            ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CardSurface extends StatelessWidget {
  const _CardSurface({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      height: 420,
      padding: const EdgeInsets.all(UdsSpacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xFF263B3E), Color(0xFF172326)]
              : const [Color(0xFFFFFFFF), Color(0xFFF1F3F1)],
        ),
        borderRadius: BorderRadius.circular(UdsRadius.lg),
        border: Border.all(
          color: dark ? const Color(0xFF526468) : const Color(0xFFD6DDDA),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.28 : 0.10),
            blurRadius: 28,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _CardFront extends StatelessWidget {
  const _CardFront({
    required this.name,
    required this.programId,
    required this.gender,
    required this.race,
    required this.photoUrl,
    required this.photoBytes,
    required this.draft,
  });

  final String name;
  final String programId;
  final String gender;
  final String race;
  final String? photoUrl;
  final Uint8List? photoBytes;
  final bool draft;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _CardSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(UdsRadius.sm),
                ),
                child: Icon(Icons.auto_awesome_mosaic_rounded,
                    color: theme.colorScheme.primary),
              ),
              const SizedBox(width: UdsSpacing.sm),
              Text('UTOPIA', style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800, letterSpacing: 2,
              )),
              const Spacer(),
              Text(draft ? 'PREVIEW' : 'MEMBER CARD',
                style: theme.textTheme.labelSmall?.copyWith(
                  letterSpacing: 1.2,
                  color: theme.colorScheme.onSurfaceVariant,
                )),
            ],
          ),
          const SizedBox(height: UdsSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(UdsRadius.md),
                child: Container(
                  width: 116,
                  height: 116,
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: photoBytes != null
                      ? Image.memory(photoBytes!, fit: BoxFit.cover)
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
                    Text(name.trim().isEmpty ? 'Member Name' : name,
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800, height: 1.15,
                      )),
                    const SizedBox(height: UdsSpacing.sm),
                    Text(programId, style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700, letterSpacing: 1,
                    )),
                    const SizedBox(height: UdsSpacing.md),
                    _Tag(label: gender),
                    const SizedBox(height: UdsSpacing.xs),
                    _Tag(label: race),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          Divider(color: theme.dividerColor),
          Row(
            children: [
              Icon(Icons.verified_user_outlined, size: 15,
                color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: UdsSpacing.xs),
              Expanded(child: Text('UTOPIA MEMBER IDENTIFICATION',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant, letterSpacing: 0.8,
                ))),
              Text('FRONT  ·  TAP TO FLIP',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant, fontSize: 9,
                )),
            ],
          ),
        ],
      ),
    );
  }
}

class _CardBack extends StatelessWidget {
  const _CardBack({
    required this.name,
    required this.programId,
    required this.dateOfBirth,
    required this.age,
    required this.gender,
    required this.race,
    required this.address,
    required this.quote,
    required this.heightCm,
    required this.weightKg,
    required this.draft,
  });

  final String name;
  final String programId;
  final String dateOfBirth;
  final int? age;
  final String gender;
  final String race;
  final String address;
  final String quote;
  final int? heightCm;
  final double? weightKg;
  final bool draft;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = <(String, String)>[
      ('DATE OF BIRTH', dateOfBirth),
      ('AGE', age == null ? 'Not set' : '${age} years'),
      ('GENDER', gender),
      ('RACE', race),
      ('ADDRESS', address),
      ('HEIGHT', heightCm == null ? 'Not set' : '${heightCm} cm'),
      ('WEIGHT', weightKg == null ? 'Not set' : '${weightKg!.toStringAsFixed(1)} kg'),
    ];
    return _CardSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('MEMBER PROFILE', style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800, letterSpacing: 1.4,
              )),
              const Spacer(),
              Text(draft ? 'PREVIEW' : 'BACK',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                )),
            ],
          ),
          const SizedBox(height: UdsSpacing.xs),
          Text('${name}  ·  ${programId}', maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            )),
          const SizedBox(height: UdsSpacing.md),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: UdsSpacing.xs,
              crossAxisSpacing: UdsSpacing.md,
              mainAxisExtent: 40,
              children: items.map((item) => _Datum(
                label: item.$1, value: item.$2,
              )).toList(),
            ),
          ),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 80),
            padding: const EdgeInsets.all(UdsSpacing.md),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(UdsRadius.md),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('PERSONAL QUOTE', style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w800, letterSpacing: 1,
                )),
                const SizedBox(height: UdsSpacing.xs),
                Text(quote.trim().isEmpty
                    ? 'A line that represents this member.'
                    : quote,
                  maxLines: 3, overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontStyle: FontStyle.italic, height: 1.4,
                  )),
              ],
            ),
          ),
          const SizedBox(height: UdsSpacing.sm),
          Align(alignment: Alignment.centerRight,
            child: Text('BACK  ·  TAP TO RETURN',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant, fontSize: 9,
              ))),
        ],
      ),
    );
  }
}

class _PhotoFallback extends StatelessWidget {
  const _PhotoFallback();

  @override
  Widget build(BuildContext context) => Center(
    child: Icon(Icons.person_outline_rounded, size: 42,
      color: Theme.of(context).colorScheme.onSurfaceVariant),
  );
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: UdsSpacing.sm, vertical: UdsSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(UdsRadius.sm),
      ),
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.primary, fontWeight: FontWeight.w700,
        )),
    );
  }
}

class _Datum extends StatelessWidget {
  const _Datum({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label, style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant, fontSize: 9,
          letterSpacing: 0.7,
        )),
        const SizedBox(height: 2),
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
